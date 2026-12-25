/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

#ifndef _GNU_SOURCE
#define _GNU_SOURCE 1 /* pipe2: glibc feature-test macro; the __APPLE__ branch of CreatePipeCloexec never references pipe2 */
#endif
#include <dirent.h>
#include <errno.h>
#include <fcntl.h>
#include <limits.h>
#include <pwd.h>
#include <signal.h>
#include <stdbool.h>
#include <stdio.h>
#include <stdlib.h>
#include <string.h>
#include <sys/resource.h>
#include <sys/syscall.h>
#include <sys/types.h>
#include <sys/wait.h>
#include <unistd.h>
#include <stddef.h>
#include <stdint.h>
#if defined(__APPLE__) && !defined(__ios__) /* libproc.h: iOS SDK does not ship it (see process_impl_macos.c) */
#include <libproc.h>
#endif
#include "securec.h"
#include "process_ffi_unix.h"

// posix envrionment variables: https://pubs.opengroup.org/onlinepubs/9699919799/basedefs/V1_chap08.html
extern char** environ;

#define INVALID_PID (-1)
#define INVALID_FD (-1)
#define ERRMSG_LEN (200)

typedef struct ProcessStartInfo {
    char* command;
    char** arguments;
    size_t argSize;
    char* workingDirectory;
    char** environment;
    size_t envSize;
    intptr_t stdIn;
    intptr_t stdOut;
    intptr_t stdErr;
} ProcessStartInfo;

typedef struct ProcessRtnData {
    int32_t pid;
    intptr_t stdIn;
    intptr_t stdOut;
    intptr_t stdErr;
    int32_t errCode;
    char* errMessage; // returns the error information string.
} ProcessRtnData;

extern ProcessStartInfo* CJ_OS_CreateProcessStartInfo(void)
{
    return (ProcessStartInfo*)malloc(sizeof(ProcessStartInfo));
}

extern void CJ_OS_FreeProcessStartInfo(ProcessStartInfo* startInfo)
{
    free(startInfo);
}

static char* GetErrMessage(int32_t errCode)
{
    char* buffer = strerror(errCode); // no need to free
    if (buffer == NULL) {
        return NULL;
    }

    char* errMsg = (char*)calloc(ERRMSG_LEN, sizeof(char));
    if (errMsg == NULL) {
        return NULL;
    }

    if (strcpy_s(errMsg, ERRMSG_LEN, buffer) != EOK) {
        free(errMsg);
        return NULL;
    }
    return errMsg;
}

extern int64_t CJ_OS_FileRead(int32_t fd, char* buffer, size_t maxLen)
{
    return (int64_t)read(fd, (char*)buffer, maxLen);
}

extern bool CJ_OS_FileWrite(int32_t fd, const char* buffer, size_t maxLen)
{
    const char* ptr = buffer;
    size_t remainingLen = maxLen;
    while (remainingLen > 0) {
        ssize_t writeSize = write(fd, (char*)ptr, remainingLen);
        if (writeSize <= 0) {
            break;
        }
        remainingLen -= (size_t)writeSize;
        ptr += writeSize;
    }
    return (int64_t)remainingLen == 0;
}

extern int64_t CJ_OS_CloseFile(int32_t fd)
{
    return (int64_t)close(fd);
}

void FreeTwoDimensionalArray(char** strArray)
{
    if (!strArray) {
        return;
    }

    for (char** p = strArray; *p; ++p) {
        free(*p);
    }
    free(strArray);
}

static char** CopyTwoDimensionalArray(char** strArray, size_t arrSize)
{
    char** result = (char**)calloc(arrSize + 1, sizeof(char*));
    if (result == NULL) {
        return NULL;
    }

    for (size_t i = 0; i < arrSize + 1; i++) {
        if (i == arrSize) {
            result[i] = NULL;
            break;
        }

        char* temp = (char*)calloc(1, strlen(strArray[i]) + 1);
        if (temp == NULL) {
            FreeTwoDimensionalArray(result);
            return NULL;
        }

        if (strcpy_s(temp, strlen(strArray[i]) + 1, strArray[i]) != EOK) {
            FreeTwoDimensionalArray(result);
            free(temp);
            return NULL;
        }

        result[i] = temp;
    }

    return result;
}

static void ReadError(int32_t fd, uint8_t* errCode, size_t maxLen)
{
    for (;;) {
        ssize_t readSize = read(fd, (char*)errCode, sizeof(char));
        if (!(readSize < 0 && errno == EINTR)) {
            return;
        }
    }
}

static void WriteError(int32_t fd, const int32_t* errNum)
{
    char errCode = (char)(*errNum);
    for (;;) {
        ssize_t writeSize = write(fd, &errCode, sizeof(char));
        if (!(writeSize < 0 && errno == EINTR)) {
            return;
        }
    }
}

/* Executing a new process with information in info. */
static void Execvpe(char* command, char** arguments, char** environment)
{
    char** tmp = environ;
    if (environment != NULL) {
        environ = (char**)environment;
    }
    (void)execvp(command, arguments);
    environ = tmp;
}

/* Modifying the Working Directory. */
static int32_t ChangeDir(ProcessStartInfo* info)
{
    if (info->workingDirectory != NULL) {
        if (chdir(info->workingDirectory) < 0) {
            return -1;
        }
    }
    return 0;
}

/* Set FD_CLOEXEC on fd, retrying EINTR; returns -1 with errno on failure. */
static int SetFdCloexec(int fd)
{
    int flags;
    do {
        flags = fcntl(fd, F_GETFD);
    } while (flags < 0 && errno == EINTR);
    if (flags < 0) {
        return -1;
    }
    if (flags & FD_CLOEXEC) {
        return 0;
    }
    do {
        flags = fcntl(fd, F_SETFD, flags | FD_CLOEXEC);
    } while (flags < 0 && errno == EINTR);
    return flags;
}

/*
 * Create a pipe whose both ends carry FD_CLOEXEC from birth, so the ends
 * held by the parent never leak through a concurrent raw fork/exec that
 * bypasses std.process (issue 1310), and the exec error pipe write end
 * self-closes at exec success. Linux and the BSDs expose atomic
 * pipe2(O_CLOEXEC); Darwin's libc has no pipe2 symbol at all (a runtime
 * errno check cannot recover from a missing symbol, so the __APPLE__ build
 * must not reference it) and uses pipe() + fcntl() only. The fcntl path is
 * fail-closed: if the flag cannot be set, both ends are closed and the
 * error surfaces to the caller instead of silently degrading.
 */
static int CreatePipeCloexec(int pipefd[2])
{
    int savedErrno;
#if defined(__APPLE__)
    if (pipe(pipefd) < 0) {
        return -1;
    }
#else
    if (pipe2(pipefd, O_CLOEXEC) == 0) {
        return 0;
    }
    /* Fall back only when the syscall or the flag is unsupported; other
     * failures (EMFILE, ...) are real and must surface. */
    if (errno != ENOSYS && errno != EINVAL) {
        return -1;
    }
    if (pipe(pipefd) < 0) {
        return -1;
    }
#endif
    if (SetFdCloexec(pipefd[0]) < 0 || SetFdCloexec(pipefd[1]) < 0) {
        savedErrno = errno;
        (void)close(pipefd[0]);
        (void)close(pipefd[1]);
        errno = savedErrno;
        return -1;
    }
    return 0;
}

/* Put the information in info into filedes. */
static int32_t HandleFileDescriptor(int32_t infoFd, int32_t* filedes)
{
    if (infoFd == -1) { // Pipe mode
        /* Both ends are close-on-exec from birth (issue 1310): the parent's
         * end never leaks through a concurrent raw fork/exec, and the
         * child's end keeps the flag until Redirect installs it on a stdio
         * slot and clears the flag there (child-side only). */
        if (CreatePipeCloexec(filedes) < 0) {
            return -1;
        }
    } else { // File mode: Inherit (0/1/2), Discard (/dev/null) or FromFile.
        /* Never touch the flag here: the descriptor belongs to the parent
         * and may be user-owned (FromFile) or cached (Discard); clearing it
         * before fork would permanently leak it through the parent's later
         * raw fork/exec and undo the O_CLOEXEC discipline of std.fs.
         * Redirect clears the flag on the child's stdio slots only. */
        filedes[0] = infoFd;
        filedes[1] = infoFd;
    }
    return 0;
}

/*
 * Keep the exec error pipe above the standard numbers when the parent runs
 * with closed stdio (daemons): pipe() could hand out 0/1/2, which the
 * Redirect dup2 calls would then clobber. Best effort on failure (no fd
 * slot left above STDERR): keep the low number and spawn exactly like the
 * legacy implementation did, including its degraded error reporting in
 * this corner (the error pipe stays on a low number; Redirect dup2 or the
 * FD_CLOEXEC mark may clobber it, mirroring pre-fix behavior). This is a
 * deliberate compatibility trade: a slot-exhausted parent keeps the spawn
 * it could always perform instead of gaining an EMFILE failure. Verified
 * by the three-variant native harness: exec-success children run
 * identically (exit code and streams) and exec failures still report
 * errno through the pipe on the observed layouts.
 * The relocated copies keep FD_CLOEXEC through F_DUPFD_CLOEXEC; the legacy
 * F_DUPFD fallback restores it best-effort (see below).
 */
static void MoveFdAboveStderr(int32_t* fd)
{
    if (*fd > STDERR) {
        return;
    }
    /* Prefer F_DUPFD_CLOEXEC: the duplicate carries FD_CLOEXEC atomically,
     * so concurrently spawned children (bypassing this module) never
     * inherit the relocated descriptor. F_DUPFD drops the flag and needs a
     * separate, non-atomic restore. */
    int32_t newFd = fcntl(*fd, F_DUPFD_CLOEXEC, STDERR + 1);
    if (newFd < 0 && (errno == EINVAL || errno == ENOSYS)) {
        newFd = fcntl(*fd, F_DUPFD, STDERR + 1);
        if (newFd >= 0) {
            (void)fcntl(newFd, F_SETFD, FD_CLOEXEC); /* best-effort restore */
        }
    }
    if (newFd < 0) {
        return; /* keep the low number; the child-side close logic copes */
    }
    (void)close(*fd);
    *fd = newFd;
}

/*
 * A standard stream must survive exec, so its slot must not carry
 * FD_CLOEXEC. dup2(src, slot) already clears the flag on the destination
 * when src differs; this covers the no-op case src == slot (dup2(fd, fd)
 * preserves flags), which now happens by design: pipe ends, FromFile
 * handles and inherited descriptors are close-on-exec from birth and may
 * already sit on the target number. Runs in the forked child only, so the
 * parent's own descriptors keep their flags (issue 1310).
 */
static int32_t ClearStdioCloexec(int32_t slot)
{
    int flags;
    do {
        flags = fcntl(slot, F_GETFD);
    } while (flags < 0 && errno == EINTR);
    if (flags < 0) {
        return -1;
    }
    if (flags & FD_CLOEXEC) {
        do {
            flags = fcntl(slot, F_SETFD, flags & ~FD_CLOEXEC);
        } while (flags < 0 && errno == EINTR);
        if (flags < 0) {
            return -1;
        }
    }
    return 0;
}

static int32_t Redirect(const ProcessStartInfo* info, int32_t filedes[STD_COUNT][WR_COUNT], int32_t error[WR_COUNT])
{
    // Close redundant file descriptors in pipe mode.
    if (info->stdIn == -1) {
        if (close(filedes[STDIN][WRITE]) < 0) {
            WriteError(error[WRITE], &errno);
            return -1;
        }
    }
#if defined(__ANDROID__) || defined(__OHOS__)
    if (filedes[STDIN][READ] != STDIN) {
        (void)fclose(stdin);
    }
#endif
    if (dup2(filedes[STDIN][READ], STDIN) < 0) { // Redirect stdIn.
        WriteError(error[WRITE], &errno);
        return -1;
    }
    if (ClearStdioCloexec(STDIN) < 0) {
        WriteError(error[WRITE], &errno);
        return -1;
    }

    if (info->stdOut == -1) {
        if (close(filedes[STDOUT][READ]) < 0) {
            WriteError(error[WRITE], &errno);
            return -1;
        }
    }
#if defined(__ANDROID__) || defined(__OHOS__)
    if (filedes[STDOUT][WRITE] != STDOUT) {
        (void)fclose(stdout);
    }
#endif
    if (dup2(filedes[STDOUT][WRITE], STDOUT) < 0) { // Redirect stdOut.
        WriteError(error[WRITE], &errno);
        return -1;
    }
    if (ClearStdioCloexec(STDOUT) < 0) {
        WriteError(error[WRITE], &errno);
        return -1;
    }

    if (info->stdErr == -1) {
        if (close(filedes[STDERR][READ]) < 0) {
            WriteError(error[WRITE], &errno);
            return -1;
        }
    }
#if defined(__ANDROID__) || defined(__OHOS__)
    if (filedes[STDERR][WRITE] != STDERR) {
        (void)fclose(stderr);
    }
#endif
    if (dup2(filedes[STDERR][WRITE], STDERR) < 0) { // Redirect stdErr.
        WriteError(error[WRITE], &errno);
        return -1;
    }
    if (ClearStdioCloexec(STDERR) < 0) {
        WriteError(error[WRITE], &errno);
        return -1;
    }
    return 0;
}

static int32_t UnBlockSignals(void)
{
    sigset_t emptySet;
    if (sigemptyset(&emptySet) < 0) {
        return -1;
    }
    if (sigprocmask(SIG_SETMASK, &emptySet, NULL) < 0) {
        return -1;
    }
    return 0;
}

/*
 * close_fds semantics for the child: after the three standard streams are
 * redirected, close every descriptor inherited from the parent except
 * keepFd (the exec error pipe), which must survive a failed exec to report
 * errno and self-closes on success through FD_CLOEXEC. keepFd is kept
 * above STDERR on a best-effort basis (see MoveFdAboveStderr, which
 * relocates the error pipe when the parent runs with closed stdio, e.g.
 * daemons); when relocation cannot get a free slot this function still
 * copes with keepFd <= STDERR: the close_range lower bound is clamped and
 * the sweeps skip the standard descriptors. The error pipe is created
 * close-on-exec on both ends (CreatePipeCloexec: pipe2 on Linux/BSD, pipe +
 * checked fcntl on Darwin), so its write end closes at exec success
 * automatically and its parent-held read end never leaks.
 *
 * This matches the default of other managed runtimes (Python close_fds=True
 * since 3.2, Java childproc closeDescriptors, Go/Rust close-on-exec
 * discipline) and keeps untrusted child processes away from parent files,
 * sockets and sibling pipes (issue 1310). Explicit hand-off of a file is
 * still available by redirecting it to a standard stream (FromFile).
 *
 * Strategy chain, most preferred first:
 *   1) close_range(2) syscall (Linux >= 5.9): race-free and signal-safe;
 *   2) the exact fd list enumerated by the parent before fork(), the shape
 *      CPython uses on /proc-less systems, plus a bounded sweep up to the
 *      fd ceiling for concurrently opened descriptors.
 *
 * opendir/readdir/strtol/getrlimit/sysconf are not async-signal-safe, so
 * the enumeration and the ceiling are resolved in the parent before fork().
 */
/* Only trust the fallback number on architectures whose syscall numbering
 * follows the asm-generic table, where close_range is 436. */
#if defined(__linux__) && !defined(SYS_close_range)
#if defined(__x86_64__) || defined(__aarch64__) || defined(__arm__) || defined(__riscv) || \
    defined(__powerpc__) || defined(__powerpc64__) || defined(__s390x__) || defined(__loongarch__)
#define SYS_close_range 436
#endif
#endif

#if defined(__linux__)
#define CJ_FD_DIR_NAME "/proc/self/fd"
#endif

/* Cap the parent-side fd list; overflow falls back to ceiling-only sweeping. */
#define CJ_FD_LIST_CAP 256

/*
 * Fallback plan, resolved in the parent: the exact descriptor list (empty
 * if enumeration failed or overflowed, see collectExact) and a conservative
 * ceiling that covers every descriptor the kernel could have handed out,
 * including ones inherited above a later-lowered soft limit.
 */
typedef struct FdCleanupPlan {
    int32_t fds[CJ_FD_LIST_CAP];
    size_t fdCount;      /* 0 with hasExactList=false when enumeration failed */
    bool hasExactList;
    int32_t ceiling;     /* INT32_MAX guarded, see ResolveFdCeiling */
} FdCleanupPlan;

/* Largest fd number covered by the fallback sweep. rlim_max covers
 * descriptors opened before a soft-limit drop; sysconf/_SC_OPEN_MAX only
 * reflects the (lowered) soft limit, so it is a lower bound, not the truth.
 * An unlimited or absurdly large (>= INT32_MAX) rlim_max is capped the same
 * way: sweeping to INT32_MAX would hang the spawn behind ~2^31 close()
 * calls, trading a rare high-fd fail-open for a guaranteed denial of
 * service. The cap only narrows the rare enumeration-failed fallback path;
 * the exact list and close_range paths are unaffected. */
#define CJ_SWEEP_CAP 1048576

static int32_t ResolveFdCeiling(void)
{
    long ceiling = -1;
    struct rlimit lim;
    if (getrlimit(RLIMIT_NOFILE, &lim) == 0) {
        if (lim.rlim_max != RLIM_INFINITY) {
            ceiling = (long)lim.rlim_max;
        }
    }
    if (ceiling < 0) {
        ceiling = sysconf(_SC_OPEN_MAX);
    }
    if (ceiling <= 0) {
        ceiling = CJ_SWEEP_CAP;
    }
    if (ceiling > CJ_SWEEP_CAP) { /* uniform bound for every source, see above */
        ceiling = CJ_SWEEP_CAP;
    }
    return (int32_t)ceiling;
}

/* Parent side, before fork(): enumerate the descriptors actually open
 * above STDERR, skipping keepFd (the error pipe write end). Only the parent
 * collects the list; the child just closes numbers.
 *
 * Linux reads /proc/self/fd, an ordinary procfs directory, safe under
 * concurrency. Darwin and the BSDs must not enumerate /dev/fd here: that
 * directory is generated by the kernel on demand from the live descriptor
 * table (devfs fdesc), and concurrently forking while readdir walks it has
 * crashed the macOS kernel with a PAC panic (nine cjpm HLT failures on the
 * 2026-12-23/24 mac gates after !2408). Probe fcntl(F_GETFD) per number
 * instead: a plain descriptor-table lookup that never enters the devfs
 * code path, the same approach CPython uses on Darwin.
 *
 * Residual race, both platforms alike: a descriptor opened by another
 * thread after the list (or snapshot) is taken but before fork() is not in
 * the exact list, and CloseInheritedFds does not sweep when it has one.
 * Such descriptors are close to never without FD_CLOEXEC (this module and
 * std.fs now set it on everything they open), which closes them at exec
 * anyway; a raw open on a racing thread is the only escape, same window
 * CPython documents for its /proc-less fallback. */
static void CollectInheritedFds(FdCleanupPlan* plan, int32_t keepFd)
{
    plan->fdCount = 0;
    plan->hasExactList = false;
    plan->ceiling = ResolveFdCeiling();

#if defined(__linux__)
    DIR* dir = opendir(CJ_FD_DIR_NAME);
    if (dir == NULL) {
        return; /* hasExactList stays false: ceiling-only sweep in the child */
    }
    bool complete = true;
    struct dirent* entry;
    errno = 0;
    entry = readdir(dir);
    while (entry != NULL) {
        if (entry->d_name[0] >= '0' && entry->d_name[0] <= '9') {
            long fd = strtol(entry->d_name, NULL, 10);
            if (fd > STDERR && fd != keepFd) {
                if (plan->fdCount == CJ_FD_LIST_CAP) {
                    complete = false; /* too many fds: drop the list, sweep instead */
                    break;
                }
                plan->fds[plan->fdCount] = (int32_t)fd;
                plan->fdCount++;
            }
        }
        errno = 0;
        entry = readdir(dir);
    }
    if (errno != 0) { /* readdir failed mid-way: the list is incomplete */
        complete = false;
    }
    (void)closedir(dir);
    /* hasExactList stays false on an incomplete listing: the child must
     * sweep to the ceiling (fail-closed) instead of missing descriptors. */
    plan->hasExactList = complete;
#else
    /* Descriptor-table probe for Darwin/BSD. Never bound the probe by the
     * rlimit: macOS reports rlim_max == RLIM_INFINITY and
     * sysconf(_SC_OPEN_MAX) == 1048576 == CJ_SWEEP_CAP, so an
     * "enumeration covers only what the sweep could" guard silently skips
     * probing and the child pays a bare million-close sweep with no list.
     * On Darwin, libproc's proc_pidinfo(PROC_PIDLISTFDS) enumerates the
     * process's descriptors in one call — the public equivalent of reading
     * /proc/self/fd — and is safe to use concurrently: it reports the
     * table state without walking devfs (no /dev/fd readdir, which
     * triggered the macOS kernel PAC panics behind this rework). When the
     * list does not fit the buffer we keep the rlimit-bound loop below as
     * the fallback: slow but correct, and the child still gets the list
     * as its fast path. Non-Darwin BSDs (no libproc.h) go there directly. */
    bool probeOk = false;
    int32_t probeLimit = plan->ceiling;
#if defined(__APPLE__) && !defined(__ios__) /* proc_pidinfo: macOS only, iOS has no libproc.h */
    int listed = proc_pidinfo(getpid(), PROC_PIDLISTFDS, 0, NULL, 0);
    if (listed > 0) {
        size_t want = (size_t)listed + 32 * sizeof(struct proc_fdinfo); /* re-run headroom */
        struct proc_fdinfo* info = (struct proc_fdinfo*)malloc(want);
        if (info != NULL) {
            int got = proc_pidinfo(getpid(), PROC_PIDLISTFDS, 0, info, (int)want);
            if (got > 0 && ((size_t)got % sizeof(struct proc_fdinfo)) == 0) {
                size_t n = (size_t)got / sizeof(struct proc_fdinfo);
                probeOk = true;
                for (size_t i = 0; i < n; i++) {
                    int32_t fd = (int32_t)info[i].proc_fd;
                    if (fd <= STDERR || fd == keepFd) {
                        continue;
                    }
                    if (plan->fdCount == CJ_FD_LIST_CAP) {
                        probeOk = false; /* too many descriptors: sweep instead */
                        break;
                    }
                    plan->fds[plan->fdCount] = fd;
                    plan->fdCount++;
                }
                if (!probeOk) {
                    plan->fdCount = 0; /* drop the partial list before the fallback probe */
                }
            }
            free(info);
        }
    }
    if (probeOk) {
        /* One libc call produced the full exact list; nothing left to probe. */
        plan->hasExactList = true;
        return;
    }
    /* Fall through: an O(rlimit) probe loop, the last-resort path for
     * Darwin (proc_pidinfo refused), iOS, and the non-Darwin BSDs. */
#endif
    /* The fallback probe starts from a clean, trusted state: probeOk was
     * only reset to false above, so re-arm it here — a loop that runs to
     * completion without overflow or a non-EBADF error has produced a
     * complete list, and the child must take the exact-list fast path. */
    probeOk = true;
    plan->fdCount = 0;
    for (int32_t fd = STDERR + 1; fd <= probeLimit; fd++) {
        if (fd == keepFd) {
            continue;
        }
        int flags;
        do {
            flags = fcntl(fd, F_GETFD);
        } while (flags < 0 && errno == EINTR);
        if (flags >= 0) {
            if (plan->fdCount == CJ_FD_LIST_CAP) {
                /* more than the list cap: stop trusting the list */
                probeOk = false;
                break;
            }
            plan->fds[plan->fdCount] = fd;
            plan->fdCount++;
        } else if (errno != EBADF) {
            /* not "descriptor closed": treat the table as unreadable */
            probeOk = false;
            break;
        }
    }
    /* A probed empty table is a valid complete list (the child closes
     * nothing); only a failed probe falls back to the sweep. */
    plan->hasExactList = probeOk;
#endif
}

/* Child side, after fork(): only async-signal-safe calls (close, syscall).
 * The exact list is a pre-fork snapshot: on M:N multithreaded parents a
 * descriptor opened by another thread between the enumeration and fork()
 * is missed. Mitigations: the race-free close_range primary path on
 * Linux 5.9+ (kernel-atomic, no window), and the full O_CLOEXEC rollout
 * tracked by MR !2138, which makes concurrently opened library fds
 * non-inheritable by default; user fds opened concurrently keep the same
 * exposure the pre-fix implementation had for every descriptor. The
 * ceiling sweep (enumeration unavailable) has no snapshot, hence no
 * window of this kind. */
static void CloseInheritedFds(const FdCleanupPlan* plan, int32_t keepFd)
{
#if defined(SYS_close_range)
    /* Raw syscall: works on musl/OHOS and glibc without a close_range
     * wrapper. An inverted range fails with EINVAL, hence the emptiness
     * guard; the second lower bound is clamped defensively so a keepFd
     * below the standard descriptors can never close the child's stdio. */
    bool rangeOk = true;
    if (keepFd > STDERR + 1) { /* non-empty range [STDERR + 1, keepFd - 1] */
        rangeOk = syscall(SYS_close_range, (unsigned int)(STDERR + 1), (unsigned int)(keepFd - 1), 0U) == 0;
    }
    if (rangeOk) {
        unsigned int upperFrom = (keepFd > STDERR) ? (unsigned int)(keepFd + 1) : (unsigned int)(STDERR + 1);
        rangeOk = syscall(SYS_close_range, upperFrom, UINT_MAX, 0U) == 0;
    }
    if (rangeOk) {
        return;
    }
#endif
    if (plan->hasExactList) {
        for (size_t i = 0; i < plan->fdCount; i++) {
            (void)close(plan->fds[i]); /* fd 0/1/2 are never in the list */
        }
        return;
    }
    /* Fallback: sweep to the parent-resolved ceiling. The forked child is
     * single-threaded, so the loop itself has no race window. */
    for (int32_t fd = STDERR + 1; fd <= plan->ceiling; fd++) {
        if (fd != keepFd) {
            (void)close(fd);
        }
    }
}

static void ChildProcess(
    ProcessStartInfo* info, char** arguments, char** environment,
    int32_t filedes[STD_COUNT][WR_COUNT], int32_t* error, int32_t errorSize,
    const FdCleanupPlan* fdPlan)
{
    if (errorSize < WR_COUNT) {
        return;
    }

    if (UnBlockSignals() < 0) {
        WriteError(error[WRITE], &errno);
        return;
    }

    if (close(error[READ]) < 0) {
        WriteError(error[WRITE], &errno);
        return;
    }

    if (Redirect(info, filedes, error) < 0) {
        return;
    }

    if (ChangeDir(info) < 0) {
        WriteError(error[WRITE], &errno);
        return;
    }

    CloseInheritedFds(fdPlan, error[WRITE]);

    Execvpe(info->command, arguments, environment);
    WriteError(error[WRITE], &errno);
}

static int32_t InitFiledes(ProcessStartInfo* info, int32_t filedes[STD_COUNT][WR_COUNT])
{
    if (HandleFileDescriptor((int32_t)info->stdIn, filedes[STDIN]) < 0) {
        return -1;
    }
    if (HandleFileDescriptor((int32_t)info->stdOut, filedes[STDOUT]) < 0) {
        return -1;
    }
    if (HandleFileDescriptor((int32_t)info->stdErr, filedes[STDERR]) < 0) {
        return -1;
    }
    return 0;
}

static void CloseFiledes(int32_t filedes[STD_COUNT][WR_COUNT])
{
    for (int32_t i = STDIN; i <= STDERR; i++) {
        if (filedes[i][READ] != filedes[i][WRITE]) {
            (void)close(filedes[i][READ]);
            (void)close(filedes[i][WRITE]);
        }
    }
}

static void InitProcessRtnData(ProcessRtnData* processData)
{
    processData->pid = INVALID_PID;
    processData->stdIn = INVALID_FD;
    processData->stdOut = INVALID_FD;
    processData->stdErr = INVALID_FD;
    processData->errCode = 0;
    processData->errMessage = NULL;
}

static int32_t HandleFd(const ProcessStartInfo* info, int32_t filedes[STD_COUNT][WR_COUNT], ProcessRtnData* processData)
{
    if (info->stdIn == -1) {
        processData->stdIn = (intptr_t)filedes[STDIN][WRITE];
        if (close(filedes[STDIN][READ]) < 0) {
            return -1;
        }
    }
    if (info->stdOut == -1) {
        processData->stdOut = (intptr_t)filedes[STDOUT][READ];
        if (close(filedes[STDOUT][WRITE]) < 0) {
            return -1;
        }
    }
    if (info->stdErr == -1) {
        processData->stdErr = (intptr_t)filedes[STDERR][READ];
        if (close(filedes[STDERR][WRITE]) < 0) {
            return -1;
        }
    }
    return 0;
}

/* Create and execute a child process. */
extern ProcessRtnData* CJ_OS_StartProcess(ProcessStartInfo* info)
{
    ProcessRtnData* processData = (ProcessRtnData*)calloc(1, sizeof(ProcessRtnData));
    if (processData == NULL) {
        return NULL;
    }

    InitProcessRtnData(processData);
    // filedes: Descriptors for storing process redirection standard input, output and errors.
    int32_t filedes[STD_COUNT][WR_COUNT] = {
        {INVALID_FD, INVALID_FD}, {INVALID_FD, INVALID_FD}, {INVALID_FD, INVALID_FD}};
    if (InitFiledes(info, filedes) < 0) {
        CloseFiledes(filedes);
        processData->errMessage = GetErrMessage(errno);
        processData->errCode = errno;
        return processData;
    }

    int32_t error[WR_COUNT] = {INVALID_FD, INVALID_FD};
    /* Both ends close-on-exec: the write end must self-close at exec
     * success (the parent's ReadError then sees EOF instead of waiting for
     * the child to exit), and the parent-held read end must not leak
     * through a concurrent raw fork/exec. */
    if (CreatePipeCloexec(error) < 0) {
        CloseFiledes(filedes);
        processData->errMessage = GetErrMessage(errno);
        processData->errCode = errno;
        return processData;
    }
    MoveFdAboveStderr(&error[READ]);
    MoveFdAboveStderr(&error[WRITE]);

    (void)fflush(stdout);
    (void)fflush(stderr);

    // Allocate memory before fork() to avoid calling non-async-signal-safe functions in child process
    char** arguments = CopyTwoDimensionalArray(info->arguments, info->argSize);
    if (arguments == NULL) {
        CloseFiledes(filedes);
        (void)close(error[READ]);
        (void)close(error[WRITE]);
        processData->errMessage = GetErrMessage(errno);
        processData->errCode = errno;
        return processData;
    }

    char** environment = NULL;
    if (info->environment != NULL) {
        environment = CopyTwoDimensionalArray(info->environment, info->envSize);
        if (environment == NULL) {
            FreeTwoDimensionalArray(arguments);
            CloseFiledes(filedes);
            (void)close(error[READ]);
            (void)close(error[WRITE]);
            processData->errMessage = GetErrMessage(errno);
            processData->errCode = errno;
            return processData;
        }
    }

    /* Collect the exact fd list and the fallback ceiling before fork():
     * opendir/readdir/strtol/getrlimit are not async-signal-safe in the
     * forked child. */
    FdCleanupPlan fdPlan;
    CollectInheritedFds(&fdPlan, error[WRITE]);

    // Create a child process.
    pid_t pid = fork();
    if (pid < 0) {
        FreeTwoDimensionalArray(arguments);
        FreeTwoDimensionalArray(environment);
        CloseFiledes(filedes);
        (void)close(error[READ]);
        (void)close(error[WRITE]);
        processData->errMessage = GetErrMessage(errno);
        processData->errCode = errno;
        return processData;
    }

    if (pid == 0) { // Child process.
        ChildProcess(info, arguments, environment, filedes, error, WR_COUNT, &fdPlan);
        (void)close(error[WRITE]);
        _exit(-1); // Child process should not return to Cangjie.
    } else {       // Parents process.
        // Record the child's pid immediately after fork succeeds, so that a
        // later parent-side failure still reports the real pid and the Cangjie
        // cleanup only ever waits for the child created by this call.
        processData->pid = pid;
        FreeTwoDimensionalArray(arguments);
        FreeTwoDimensionalArray(environment);
        // Close redundant file descriptors in pipe mode.
        if (HandleFd(info, filedes, processData) < 0) {
            processData->errMessage = GetErrMessage(errno);
            processData->errCode = errno;
            return processData;
        }
        (void)close(error[WRITE]);
        uint8_t errCode = 0;
        ReadError(error[READ], &errCode, sizeof(errCode));
        (void)close(error[READ]);
        processData->errMessage = GetErrMessage((int32_t)errCode);
        processData->errCode = errCode;
    }

    return processData;
}

/* Waiting for the process to end. */
extern int64_t CJ_OS_WaitSubProcessExit(int32_t pid)
{
    errno = 0;
    int status;
    while (waitpid(pid, &status, 0) < 0) {
        switch (errno) {
            case ECHILD:
                return -1; // No child process
            case EINTR:
                break;
            default:
                return -1; // Unknown error
        }
    }

    if (WIFEXITED(status)) {
        return WEXITSTATUS(status);
    }

    if (WIFSIGNALED(status)) {
        return WTERMSIG(status);
    }

    return status;
}

/*
 * Non-blocking wait for process exit (Linux/macOS).
 *
 * Polls the child once with waitpid(pid, &status, WNOHANG) and parses the raw
 * status, so the caller never needs to spawn a background reaper thread. This is
 * the building block for a timeout-correct `SubProcess.wait(timeout:)`:
 * a timed-out poll leaves NO residual waiter behind, and a subsequent wait()
 * can still reap the (possibly already-zombie) child and read its real exit code.
 *
 * Return values:
 *    1  - child has been reaped; *exitCode is set to the exit code (normal exit)
 *         or the terminating signal number (killed by signal), matching the
 *         documented semantics of SubProcess.wait().
 *    0  - child is still running (or the wait was interrupted by a signal;
 *         caller should poll again later).
 *   -1  - error (e.g. ECHILD, meaning the child was already reaped elsewhere);
 *         *exitCode is untouched.
 */
extern int32_t CJ_OS_WaitSubProcessExitNonBlocking(int32_t pid, int64_t* exitCode)
{
    errno = 0;
    int status;
    pid_t ret = waitpid(pid, &status, WNOHANG);
    if (ret == pid) {
        if (WIFEXITED(status)) {
            *exitCode = WEXITSTATUS(status);
        } else if (WIFSIGNALED(status)) {
            *exitCode = WTERMSIG(status);
        } else {
            *exitCode = (int64_t)status;
        }
        return 1;
    }
    if (ret == 0 || errno == EINTR) {
        return 0;
    }
    return -1;
}

/* Terminate a process. */
extern int32_t CJ_OS_Terminate(int32_t pid, bool force)
{
    int32_t signal = force ? SIGKILL : SIGTERM;
    return kill(pid, signal);
}

extern int32_t CJ_OS_GetCurrentPid(void)
{
    return getpid(); // This function will never fail.
}

extern void CJ_OS_FreeProcessRtnData(ProcessRtnData* data)
{
    if (data != NULL) {
        free(data->errMessage);
        data->errMessage = NULL;
        free(data);
    }
}

extern char* CJ_OS_HomeDir(void)
{
#ifdef __ios__
    return getenv("HOME");
#else
    struct passwd* pw = getpwuid(getuid());
    if (pw == NULL) {
        return NULL;
    }
    return pw->pw_dir;
#endif
}

char** GetCurrentProcessEnvironment(int32_t pid)
{
    if (pid != getpid() || environ == NULL) {
        return NULL;
    }

    size_t envCount = 0;
    char** envPtr = environ;
    while (*envPtr++) {
        envCount++;
    }

    char** environment = calloc(envCount + 1, sizeof(char*));
    if (!environment) {
        return NULL;
    }

    for (size_t i = 0; i < envCount; i++) {
        environment[i] = strdup(environ[i]);
    }

    return environment;
}
