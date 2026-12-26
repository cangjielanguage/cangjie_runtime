/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

#include <stdint.h>
#include <stdbool.h>
#include <stdlib.h>

#if defined(__linux__) || defined(__APPLE__)
#define MAX_READ_LENGTH 4096
#include <pwd.h>
#include <sys/types.h>
#include <unistd.h>
#if defined(__APPLE__)
#include <sys/sysctl.h>
#define SYSCTL_ARG_NUM_HW_CPU 2
#endif
extern char** environ;

extern int64_t CJ_OS_ProcessorCount(void)
{
#if defined(__linux__)
    return (int64_t)sysconf(_SC_NPROCESSORS_ONLN);
#else
    int numCPU = 0;
    size_t len = sizeof(numCPU);

    int mib[SYSCTL_ARG_NUM_HW_CPU];
    mib[0] = CTL_HW;
    mib[1] = HW_AVAILCPU; // alternatively, try HW_NCPU;

    sysctl(mib, SYSCTL_ARG_NUM_HW_CPU, &numCPU, &len, NULL, 0);
    if (numCPU < 1) {
        mib[1] = HW_NCPU;
        sysctl(mib, SYSCTL_ARG_NUM_HW_CPU, &numCPU, &len, NULL, 0);
        if (numCPU < 1) {
            numCPU = 1;
        }
    }
    return (int64_t)numCPU;
#endif
}

#else

#include <windows.h>
#include <io.h>
#include <fcntl.h>
#include <sys/stat.h>
#include <sddl.h>

extern int64_t CJ_OS_ProcessorCount(void)
{
    SYSTEM_INFO sysInfo;
    GetSystemInfo(&sysInfo);
    return (int64_t)sysInfo.dwNumberOfProcessors;
}

static int32_t OpenFileWithOwnerOnlyDacl(const wchar_t* wPath, bool truncate, bool ownerOnly)
{
    PSECURITY_DESCRIPTOR sd = NULL;
    ULONG sdSize = 0;
    int32_t fd = -1;
    SECURITY_ATTRIBUTES sa;
    SECURITY_ATTRIBUTES* psa = NULL;

    if (ownerOnly) {
        // "D:P" makes the DACL protected (no inheritance from the parent directory);
        // "(A;;FA;;;OW)" grants full access only to the file owner (the current user).
        if (!ConvertStringSecurityDescriptorToSecurityDescriptorW(
                L"D:P(A;;FA;;;OW)", SDDL_REVISION_1, &sd, &sdSize)) {
            return -1;
        }
        ZeroMemory(&sa, sizeof(sa));
        sa.nLength = sizeof(sa);
        sa.lpSecurityDescriptor = sd;
        sa.bInheritHandle = FALSE;
        psa = &sa;
    }

    HANDLE h = CreateFileW(wPath, GENERIC_READ | GENERIC_WRITE,
                           FILE_SHARE_READ | FILE_SHARE_WRITE, psa,
                           truncate ? CREATE_ALWAYS : OPEN_ALWAYS,
                           FILE_ATTRIBUTE_NORMAL, NULL);
    if (h != INVALID_HANDLE_VALUE) {
        fd = _open_osfhandle((intptr_t)h, _O_RDWR | _O_BINARY);
        if (fd == -1) {
            CloseHandle(h);
        }
    }

    if (sd != NULL) {
        LocalFree(sd);
    }
    return fd;
}

extern int32_t CJ_Runtime_OpenFileForFd(const char* path, bool truncate, bool ownerOnly)
{
    if (path == NULL) {
        return -1;
    }

    int pathLen = MultiByteToWideChar(CP_UTF8, 0, path, -1, NULL, 0);
    if (pathLen == 0) {
        return -1;
    }

    wchar_t* wPath = (wchar_t*)malloc(pathLen * sizeof(wchar_t));
    if (wPath == NULL) {
        return -1;
    }

    if (MultiByteToWideChar(CP_UTF8, 0, path, -1, wPath, pathLen) == 0) {
        free(wPath);
        return -1;
    }

    int32_t fd = OpenFileWithOwnerOnlyDacl(wPath, truncate, ownerOnly);
    free(wPath);

    return fd;
}

extern int32_t CJ_Runtime_CloseFd(int32_t fd)
{
    return _close(fd);
}

#endif
