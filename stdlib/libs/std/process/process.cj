/*
 * Copyright (c) Huawei Technologies Co., Ltd. 2025. All rights reserved.
 * This source file is part of the Cangjie project, licensed under Apache-2.0
 * with Runtime Library Exception.
 *
 * See https://cangjie-lang.cn/pages/LICENSE for license information.
 */

package std.process

import std.fs.*
import std.collection.*
import std.io.*
import std.time.*

const MAX_TIMEOUT_NS: Int64 = 0x7FFF_FFFF_FFFF_FFFF
const PROCESS_STATUS_ALIVE: Int8 = 0
const PROCESS_STATUS_NOT_EXIST: Int8 = -1
const PROCESS_STATUS_PID_REUSED: Int8 = -2
const TIME_SECOND_TO_MILLISECOND: Int64 = 1000
const TIME_MILLISECOND_TO_NANOSECOND: Int64 = 1_000_000
let MAX_TIMEOUT_DURATION: Duration = Duration.nanosecond * MAX_TIMEOUT_NS

@When[os == "Windows"]
func closeProcessHandleIfNeeded(handle: IntNative): Unit {
    if (handle != INVALID_HANDLE) {
        unsafe { CJ_OS_CloseProcessHandle(handle) }
    }
}

public open class Process {
    var _pid: Int64 = -1
    var _handle: IntNative = INVALID_HANDLE
    var _name: ?String = ""
    var _command: ?String = ""
    var _arguments: ?Array<String> = Array<String>()
    var _commandLine: ?Array<String> = Array<String>()
    var _workingDirectory: ?Path = Path("")
    var _environment: ?Map<String, String> = HashMap<String, String>()
    // StartTime deal with the scene, old process instance be killed and a new process instance reused the same pid.
    var _startTimeSinceUnixEpoch: Int64 = 0
    var _startTime: Int64 = 0
    /**
     * Constructors
     *
     * @param pid - process instance id
     * @param name - process name, always equals commandLine
     * @param command - process command
     * @param arguments - process command arguments
     * @param commandLine - vm backend: commandLine = command + [programName] + arguments
     *                      non-vm backend: commandLine = command + arguments
     * @param workingDirectory - process working directory
     * @param environment - process working environments
     *
     */
    init(pid: Int64, name: ?String, command: ?String, arguments: ?Array<String>, commandLine: ?Array<String>,
        workingDirectory: ?Path, environment: ?Map<String, String>) {
        this._pid = pid
        this._name = name
        this._command = command
        this._arguments = arguments
        this._commandLine = commandLine
        this._workingDirectory = workingDirectory
        this._environment = environment
        this._startTimeSinceUnixEpoch = unsafe { CJ_OS_GetStartTimeFromUnixEpoch(Int32(pid)) }
        this._startTime = getProcessStartTime(Int32(pid))
    }

    /**
     * return a process instance for current process.The process instance can used to find processInfo and terminate
     * current process. Also the process instance provide stdio, which can be used to read or write message.
     */
    @Deprecated[message: "CurrentProcess has been marked as deprecated, use related global functions in the std.env instead."]
    public static prop current: CurrentProcess {
        get() {
            return buildCurrentProcess()
        }
    }

    public prop pid: Int64 {
        get() {
            this._pid
        }
    }

    public prop name: String {
        get() {
            this._name ?? throw ProcessException("Process name is unavailable.")
        }
    }

    public prop command: String {
        get() {
            this._command ?? throw ProcessException("Process command is unavailable.")
        }
    }

    // Process start time
    public prop startTime: DateTime {
        get() {
            return if (this._startTimeSinceUnixEpoch == -1) {
                DateTime.UnixEpoch
            } else {
                let second = this._startTimeSinceUnixEpoch / TIME_SECOND_TO_MILLISECOND
                let nanosecond = (this._startTimeSinceUnixEpoch - (second * TIME_SECOND_TO_MILLISECOND)) *
                    TIME_MILLISECOND_TO_NANOSECOND
                DateTime.ofEpoch(second: second, nanosecond: nanosecond)
            }
        }
    }

    // Time spent on system calls executed directly or indirectly by the program
    public prop systemTime: Duration {
        get() {
            return unsafe { CJ_OS_GetSystemTime(Int32(this._pid)) } * Duration.millisecond
        }
    }

    // Time spent by the program itself and the subprocesses in the libraries it calls
    public prop userTime: Duration {
        get() {
            return unsafe { CJ_OS_GetUserTime(Int32(this._pid)) } * Duration.millisecond
        }
    }

    @Deprecated
    public open prop arguments: Array<String> {
        get() {
            this._arguments ?? throw ProcessException("Process arguments are unavailable.")
        }
    }

    @Deprecated[message: "Use global function `public func getCommandLine(): Array<String>` in std.env instead."]
    public prop commandLine: Array<String> {
        get() {
            this._commandLine ?? throw ProcessException("Process command line is unavailable.")
        }
    }

    @Deprecated[message: "Use global function `public func getHomeDirectory(): Path` in std.env instead."]
    public prop workingDirectory: Path {
        get() {
            this._workingDirectory ?? throw ProcessException("Process working directory is unavailable.")
        }
    }

    @Deprecated[message: "Use global function `public func getVariables(): Array<(String, String)>` in std.env instead."]
    public prop environment: Map<String, String> {
        get() {
            this.getEnvironments() ?? throw ProcessException("Process environment is unavailable.")
        }
    }

    /**
     * return a process instance for an existing process which pid is giving by user.
     * The process instance can used to find processInfo and terminate the process.
     * We can not get stdio for any pid process, so that do not provide the stream attribute to operate stdio.
     */
    @Deprecated[message: "Use global function `public func findProcess(pid: Int64): Process` instead."]
    public static func of(pid: Int64): Process {
        if (pid > Int64(Int32.Max) || pid < 0) {
            throw IllegalArgumentException("Invalid pid '${pid}'.")
        }

        return buildProcess(Int32(pid))
    }

    /**
     * start a new subProcess using command and arguments which provide by user.
     *
     * @param command - vaild system command, should not be empty string and can not include Null character.
     * @param arguments - command arguments, each of the arguments should not be empty string and can not include Null character.
     * @param workingDirectory - command working directory, if None, means inherit current process working directory.
     * @param environment - command working environment, if None, means inherit current process environment.
     * @param stdIn - stdIn redirect mode.
     * @param stdOut - stdOut redirect mode.
     * @param stdErr - stdErr redirect mode.
     *
     * @return SubProcess - a new subProcess instance.
     */
    @Deprecated[message: "Use global function `public func launch(command: String, arguments: Array<String>, workingDirectory!: ?Path = None, environment!: ?Map<String, String> = None, stdIn!: ProcessRedirect = Inherit, stdOut!: ProcessRedirect = Inherit, stdErr!: ProcessRedirect = Inherit): SubProcess` instead."]
    public static func start(
        command: String,
        arguments: Array<String>,
        workingDirectory!: ?Path = None,
        environment!: ?Map<String, String> = None,
        stdIn!: ProcessRedirect = Inherit,
        stdOut!: ProcessRedirect = Inherit,
        stdErr!: ProcessRedirect = Inherit
    ): SubProcess {
        launchImpl(command, arguments, workingDirectory, environment, stdIn, stdOut, stdErr)
    }

    /**
     * func run is combine the start and wait.
     * provide a convenient way for user, which want start a subprocess and wait the command exec return code.
     */
    @Deprecated[message: "Use global function `public func execute(command: String, arguments: Array<String>, workingDirectory!: ?Path = None, environment!: ?Map<String, String> = None, stdIn!: ProcessRedirect = Inherit, stdOut!: ProcessRedirect = Inherit, stdErr!: ProcessRedirect = Inherit, timeout!: ?Duration = None): Int64` instead."]
    public static func run(
        command: String,
        arguments: Array<String>,
        workingDirectory!: ?Path = None,
        environment!: ?Map<String, String> = None,
        stdIn!: ProcessRedirect = Inherit,
        stdOut!: ProcessRedirect = Inherit,
        stdErr!: ProcessRedirect = Inherit,
        timeout!: ?Duration = None
    ): Int64 {
        let subProcess: SubProcess = start(command, arguments, workingDirectory: workingDirectory,
            environment: environment, stdIn: stdIn, stdOut: stdOut, stdErr: stdErr)
        try {
            return subProcess.wait(timeout: timeout)
        } catch (e: TimeoutException) {
            // Only a local reference is held here, so after the timeout the
            // child would otherwise never be reaped on Unix.
            reapSubProcessAfterTimeout(subProcess)
            throw e
        }
    }

    /**
     * func runOutput is combine the start and waitOutput.
     * provide a convenient way for user, which want start a subprocess and wait the command exec output and err result.
     */
    @Deprecated[message: "Use global function `public func executeWithOutput(command: String, arguments: Array<String>, workingDirectory!: ?Path = None, environment!: ?Map<String, String> = None, stdIn!: ProcessRedirect = Inherit, stdOut!: ProcessRedirect = Pipe, stdErr!: ProcessRedirect = Pipe): (Int64, Array<Byte>, Array<Byte>)` instead."]
    public static func runOutput(
        command: String,
        arguments: Array<String>,
        workingDirectory!: ?Path = None,
        environment!: ?Map<String, String> = None,
        stdIn!: ProcessRedirect = Inherit,
        stdOut!: ProcessRedirect = Pipe,
        stdErr!: ProcessRedirect = Pipe
    ): (Int64, Array<Byte>, Array<Byte>) {
        let subProcess: SubProcess = start(command, arguments, workingDirectory: workingDirectory,
            environment: environment, stdIn: stdIn, stdOut: stdOut, stdErr: stdErr)
        return subProcess.waitOutput()
    }

    /**
     * buildCurrentProcess
     *
     * @return CurrentProcess
     */
    static func buildCurrentProcess(): CurrentProcess {
        let current_pid: Int32 = unsafe { CJ_OS_GetCurrentPid() }
        let processInfo_cp: CPointer<ProcessInfo> = unsafe { CJ_OS_GetProcessInfoByPid(current_pid) }
        if (processInfo_cp.isNull()) {
            throw ProcessException("Failed to initialize current process.")
        }

        let processInfo: ProcessInfo = unsafe { processInfo_cp.read() }
        try {
            let (command, name, workDirPath, arguments, commandLine, environments) = getProcessInfo(processInfo)
            let process = CurrentProcess(Int64(current_pid), name, command, arguments, commandLine, workDirPath,
                environments)
            process._handle = unsafe { CJ_OS_GetProcessHandle(current_pid) }
            return process
        } finally {
            unsafe { CJ_OS_FreeProcessInfo(processInfo_cp) }
        }
    }

    /**
     * return a process instance for an existing process which pid is giving by user.
     *
     * @param pid - process instance id
     *
     * @return Process
     */
    static func buildProcess(pid: Int32): Process {
        let processInfo_cp: CPointer<ProcessInfo> = unsafe { CJ_OS_GetProcessInfoByPid(pid) }
        if (processInfo_cp.isNull()) {
            throw ProcessException("Process '${pid}' is not alive.")
        }
        let processInfo: ProcessInfo = unsafe { processInfo_cp.read() }
        try {
            let (command, name, workDirPath, arguments, commandLine, environments) = getProcessInfo(processInfo)
            let process = PidProcess(Int64(pid), name, command, arguments, commandLine, workDirPath, environments)
            process._handle = unsafe { CJ_OS_GetProcessHandle(pid) }
            return process
        } finally {
            unsafe { CJ_OS_FreeProcessInfo(processInfo_cp) }
        }
    }

    func getEnvironments(): ?Map<String, String> {
        let processInfoC: CPointer<ProcessInfo> = unsafe { CJ_OS_GetProcessInfoByPid(Int32(this._pid)) }
        if (processInfoC.isNull()) {
            return None
        }

        try {
            let processInfo: ProcessInfo = unsafe { processInfoC.read() }
            return getEnvirments(processInfo.environment)
        } finally {
            unsafe { CJ_OS_FreeProcessInfo(processInfoC) }
        }
    }

    public func isAlive(): Bool {
        return unsafe { CJ_OS_GetProcessAliveStatus(Int32(this._pid), this._startTime) == PROCESS_STATUS_ALIVE }
    }

    /**
     * terminate process
     * when terminate the subprocess, the spawn which open to wait subprocess
     * will modify status and change stdio stream to ByteBuffer let user can read
     * stdOut & stdErr unread data after subprocess be killed.
     *
     * @param force - true terminated forcibly
     *                false terminated normally
     *
     * @throws ProcessException - if the pid invaild
     * @return Unit
     */
    public func terminate(force!: Bool = false): Unit {
        if (this._pid > Int64(Int32.Max) || this._pid < 0) {
            throw IllegalArgumentException("Invalid pid '${this._pid}'.")
        }

        terminateAliveProcess(Int32(this._pid), force)
    }

    /**
     * terminate alive process
     *
     * @param pid - process id, need to terminate
     * @param force - true terminated forcibly
     *                false terminated normally
     *
     * @throws ProcessException - if the pid invaild
     * @return Unit
     */
    protected open func terminateAliveProcess(pid: Int32, force: Bool): Unit {
        let processStatus: Int8 = unsafe { CJ_OS_GetProcessAliveStatus(pid, this._startTime) }
        // check the process still running, make sure not kill the wrong process.
        if (processStatus == PROCESS_STATUS_ALIVE) {
            unsafe { CJ_OS_Terminate(Int32(pid), force) }
            return
        }

        if (processStatus == PROCESS_STATUS_PID_REUSED) {
            throw ProcessException("Process '${pid}' has been reused: cannot kill the new process.")
        }

        throw ProcessException("Process '${pid}' does not exist.")
    }

    static func hasDiscardMode(std_redirects: Array<ProcessRedirect>): Bool {
        for (stdio in std_redirects) {
            if (let ProcessRedirect.Discard <- stdio) {
                return true
            }
        }
        return false
    }
}

class PidProcess <: Process {
    init(pid: Int64, name: ?String, command: ?String, arguments: ?Array<String>, commandLine: ?Array<String>,
        workingDirectory: ?Path, environment: ?Map<String, String>) {
        super(pid, name, command, arguments, commandLine, workingDirectory, environment)
    }

    @When[os == "Windows"]
    ~init() {
        closeProcessHandleIfNeeded(this._handle)
    }
}

/**
 * Supported process redirect mode.
 * Pipe: create a pipe between parent current and child process, which can provide a way to exchange info.
 * Inherit: use the same stdio with the current process.
 * FromFile: redirect stdio to a specified file which define by user.
 * Discard: discard the stdio, redirect to system specific "null file".
 */
public enum ProcessRedirect {
    | Inherit
    | Pipe
    | FromFile(File)
    | Discard
}

enum StdIO {
    | StdIn
    | StdOut
    | StdErr
}

@When[os == "Windows" || os == "macOS" || os == "iOS"]
func getProcessStartTime(pid: Int32): Int64 {
    return unsafe { CJ_OS_GetStartTimeFromUnixEpoch(pid) }
}

@When[os != "Windows" && os != "macOS" && os != "iOS"]
func getProcessStartTime(pid: Int32): Int64 {
    return unsafe { CJ_OS_GetStartTimeFromBoot(pid) }
}

@When[os != "iOS"]
func getProcessInfo(processInfo: ProcessInfo): (Option<String>, Option<String>, Option<Path>, Option<Array<String>>, 
    Option<Array<String>>, Option<Map<String, String>>) {
    // Build subProcess instance use processInfo which return from System.
    let command: ?String = cStringToOption(processInfo.command)
    let name: ?String = getNameFromCommand(command)
    let workDir: ?String = cStringToOption(processInfo.workingDirectory)
    let workDirPath: ?Path = match (workDir) {
        case Some(dir) => Path(dir)
        case _ => None
    }
    let arguments: ?Array<String> = cpointerToArray(processInfo.arguments)
    let commandLine: ?Array<String> = cpointerToArray(processInfo.commandLine)
    let environments: ?Map<String, String> = getEnvirments(processInfo.environment)
    return (command, name, workDirPath, arguments, commandLine, environments)
}

@When[os == "iOS"]
func getProcessInfo(processInfo: ProcessInfo): (Option<String>, Option<String>, Option<Path>, Option<Array<String>>, 
    Option<Array<String>>, Option<Map<String, String>>) {
    let workDir: ?String = cStringToOption(processInfo.workingDirectory)
    let name: ?String = processInfo.command.toString()
    let command: ?String = cStringToOption(processInfo.command)
    let commandLine: ?Array<String> = cpointerToArray(processInfo.commandLine)
    let workDirPath: ?Path = match (workDir) {
        case Some(dir) => Path(dir)
        case _ => None
    }
    let environments: ?Map<String, String> = getEnvirments(processInfo.environment)
    let arguments: ?Array<String> = cpointerToArray(processInfo.arguments)
    return (command, name, workDirPath, arguments, commandLine, environments)
}

@When[os == "Windows"]
func getExecutablePath(cmdPath: String): ?Path {
    return try {
        let info: FileInfo = FileInfo(cmdPath)
        if (info.canExecute()) {
            info.path
        } else {
            None
        }
    } catch (_: FSException) { // Any exception except FSException will be throw
        None
    }
}

@When[os == "Windows"]
func searchExecutableInPaths(command: String, paths: String): ?Path {
    for (path in paths.split(";")) {
        if (let Some(cmd) <- getExecutablePath("${path}\\${command}")) {
            return cmd
        }
    }
    return None
}

@When[os == "Windows"]
func searchExecutableInSystemDirectory(command: String): ?Path {
    try (dir = unsafe { CJ_OS_GetSystemDirectory().asResource() }) {
        if (dir.value.isNull()) {
            return None
        } else {
            return getExecutablePath("${dir.value}\\${command}")
        }
    }
    return None
}

@When[os == "Windows"]
func searchExecutableInWindowsDirectory(command: String): ?Path {
    try (dir = unsafe { CJ_OS_GetWindowsDirectory().asResource() }) {
        return if (dir.value.isNull()) {
            None
        } else {
            getExecutablePath("${dir.value}\\${command}")
        }
    }
    return None
}
// Matches the caller-read path value (read exactly once by the caller) against
// validated snapshot entries: the value only steers executable resolution when
// some entry carries the identical value under a case-insensitive "path" key,
// so repeated or inconsistent Map reads cannot smuggle unvalidated data in.
func findValidatedPathEntry(snap: Array<(String, String)>, path: String): ?String {
    for (entry in snap) {
        if (entry[0].toAsciiLower() == "path" && entry[1] == path) {
            return Some(path)
        }
    }
    return None
}

// Reads the "path" search directories from the caller Map. This read is a
// second consultation of the caller Map, so the value must match a validated
// snapshot entry (key spelling case-insensitively "path", value identical)
// before it can steer executable resolution; a Map whose repeated reads
// disagree cannot point resolution at unvalidated data, and the mismatch
// returns None so the standard search chain applies.
func lookupCallerPath(environment: ?Map<String, String>, snapshot: ?Array<(String, String)>): ?String {
    let envs = environment ?? return None
    if (!envs.contains("Path")) {
        return None
    }
    let snap = snapshot ?? return None
    return findValidatedPathEntry(snap, envs["Path"])
}

@When[os == "Windows"]
/**
 * @brief Searches for an executable file in the following directories, according to the default behavior of the CreateProcessW function:
 *
 * 1. The directory from which the application is loaded.
 * 2. The current directory of the parent process.
 * 3. The 32-bit Windows system directory.
 * 4. The 16-bit Windows system directory.
 * 5. The Windows directory.
 * 6. The directories listed in the PATH environment variable.
 *
 * NOTE: For safe reason, we don't search current directory and 16-bit windows system directory.
 */
func resolveExecutable(command: String, environment: ?Map<String, String>, snapshot: ?Array<(String, String)>,
    workingDir: CString): ?Path {
    if (command.size == 0) {
        throw ProcessException("Failed to create process: the parameter is incorrect.")
    }

    let has_exe_extention = command.toAsciiLower().endsWith(".exe")

    // If command is an path not filename, like C:\system32\xxx[.exe] or ./xxx[.exe]
    // We will only search this path.
    if (command.contains(":") || command.contains("\\") || command.contains("/")) {
        return if (has_exe_extention) {
            getExecutablePath(command)
        } else {
            getExecutablePath("${command}.exe")
        }
    }

    // Command is a filename, search it by order.
    var newCommand = command
    if (!has_exe_extention) {
        newCommand += ".exe"
    }

    // The lookup consults the caller-provided Map with its own key semantics,
    // matching the pre-fix behavior: the result only decides where to search
    // for the executable and never enters the child environment (which is built
    // from the validated snapshot), so no unvalidated data reaches the child.
    // A Map whose repeated reads disagree cannot steer resolution to
    // unvalidated data: the looked-up value must match a validated snapshot
    // entry, otherwise the standard search chain applies.
    let callerPath = lookupCallerPath(environment, snapshot)
    if (let Some(p) <- callerPath) {
        if (let Some(result) <- searchExecutableInPaths(newCommand, p)) {
            return result
        }
    }

    if (let Some(path) <- getExecutablePath("${workingDir}\\${newCommand}")) {
        return path
    }

    if (let Some(path) <- searchExecutableInSystemDirectory(newCommand)) {
        return path
    }

    if (let Some(path) <- searchExecutableInWindowsDirectory(newCommand)) {
        return path
    }

    try (cStr = unsafe { LibC.mallocCString("Path").asResource() }) {
        let envs: String = nativeGetEnv(cStr.value) ?? ""
        if (let Some(path) <- searchExecutableInPaths(newCommand, envs)) {
            return path
        }
    }

    return None
}

@When[os == "Windows"]
// CreateProcessW caps the command line at 32767 UTF-16 code units including
// the terminating NUL.
let CMD_LINE_MAX_UNITS: Int64 = Int64(Int16.Max)

@When[os == "Windows"]
// Counts the UTF-16 code units of text: characters outside the BMP count as
// 2 units like the OS does, a raw UTF-8 byte count would overcount CJK text.
func utf16UnitLength(text: String): Int64 {
    var length: Int64 = 0
    for (r in text.runes()) {
        length += if (r >= r'\u{10000}') {
            2
        } else {
            1
        }
    }
    return length
}

@When[os == "Windows"]
func checkCommandLineLengthLowerBound(command: String, arguments: Array<String>) {
    // Cheap lower-bound precheck before executable resolution and any large
    // allocation: sums the UTF-16 code units of the raw command and each
    // argument (no inter-argument spaces, no escaping expansion). The escaped
    // command line can only be longer, so reaching the limit here means the
    // process cannot start anyway. Kept before resolveExecutable to preserve
    // the legacy error priority: an overlong command reports "filename or
    // extension is too long" even when it is also unresolvable, as existing
    // testcases expect.
    var length: Int64 = utf16UnitLength(command)
    if (length >= CMD_LINE_MAX_UNITS) {
        throw ProcessException("Failed to create process: filename or extension is too long.")
    }
    for (arg in arguments) {
        length += utf16UnitLength(arg)
        if (length >= CMD_LINE_MAX_UNITS) {
            throw ProcessException("Failed to create process: filename or extension is too long.")
        }
    }
}

@When[os == "Windows"]
func checkCommandLineLength(commandLine: String) {
    // CreateProcessW limits the command line to 32767 UTF-16 code units
    // (including the null terminator). Checked on the escaped command line so
    // that quoting/backslash expansion and the inter-argument spaces are
    // counted. Measured per UTF-16 code units via a rune stream (no
    // intermediate array), bailing out at the first overrun instead of using
    // utf16UnitLength to avoid walking an overlong command line to the end.
    var length: Int64 = 0
    for (r in commandLine.runes()) {
        length += if (r >= r'\u{10000}') {
            2
        } else {
            1
        }
        if (length >= CMD_LINE_MAX_UNITS) {
            throw ProcessException("Failed to create process: filename or extension is too long.")
        }
    }
}

@When[os == "Windows"]
func buildSubProcess(command: String, arguments: Array<String>, workingDir_c: CString,
    envPair: (?Map<String, String>, ?Array<(String, String)>), std_redirects: Array<ProcessRedirect>): SubProcess {
    // Cheap lower-bound length precheck must run before resolveExecutable to
    // keep the legacy error priority (overlong beats "file not found") and to
    // reject oversized arguments before any large allocation.
    checkCommandLineLengthLowerBound(command, arguments)
    let (environment, environmentSnapshot) = envPair
    // If no valid path is found, preemptively throw an exception with the error message
    // that would be returned by CreateProcessW when it fails to find the specified file.
    let program = match (resolveExecutable(command, environment, environmentSnapshot, workingDir_c)) {
        case Some(programe) => programe.toString()
        case _ => throw ProcessException("Failed to create process: the system cannot find the file specified.")
    }

    // convert attribute from String to CString
    let subProcess: SubProcess
    var processRtnData_cp: CPointer<ProcessRtnData> = CPointer<ProcessRtnData>()
    var processInfo_cp: CPointer<ProcessInfo> = CPointer<ProcessInfo>()
    var processStartInfo_cp: CPointer<ProcessStartInfo> = CPointer<ProcessStartInfo>()
    // build commandLine and convert to CString
    // build envBlock and convert to CString
    var commandLine_c: CStringResource = CString(CPointer()).asResource()
    var envBlock_c: CStringResource = CString(CPointer()).asResource()
    var program_c: CStringResource = CString(CPointer()).asResource()

    try {
        program_c = unsafe { LibC.mallocCString(program).asResource() }
        commandLine_c = buildCommandLine(command, arguments)
        envBlock_c = createEnvironmentBlock(environmentSnapshot)
        let stdIn_fd = matchRedirectFileHandle(std_redirects[0], StdIO.StdIn)
        let stdOut_fd = matchRedirectFileHandle(std_redirects[1], StdIO.StdOut)
        let stdErr_fd = matchRedirectFileHandle(std_redirects[2], StdIO.StdErr)
        let processStartInfo: ProcessStartInfo = ProcessStartInfo(program_c.value, commandLine_c.value, workingDir_c,
            envBlock_c.value, stdIn_fd, stdOut_fd, stdErr_fd)
        processStartInfo_cp = allocProcessStartInfo()
        unsafe { processStartInfo_cp.write(processStartInfo) }
        processRtnData_cp = unsafe { CJ_OS_StartProcess(processStartInfo_cp) }
        // processRtnData errcode not 0 means not success, and it's should not go on.
        // should deal with the errcode give detail message.
        if (processRtnData_cp.isNull()) {
            throw ProcessException("Failed to create process.")
        }

        let processRtnData = unsafe { processRtnData_cp.read() }
        if (processRtnData.errCode != 0) {
            throw ProcessException("Failed to create process: ${processRtnData.errMessage}.")
        }

        processInfo_cp = unsafe { CJ_OS_GetProcessInfoByPid(processRtnData.pid) }
        if (processInfo_cp.isNull()) {
            throw ProcessException("Failed to create process.")
        }
        let processInfo = unsafe { processInfo_cp.read() }
        let pid: Int32 = processRtnData.pid
        let (commandInfo, name, workDirPath, argumentsInfo, commandLine, environments) = getProcessInfo(processInfo)
        let (stdInStream, stdOutStream, stdErrStream) = initStdStream(processRtnData)
        subProcess = SubProcess(Int64(pid), name, commandInfo, argumentsInfo, commandLine, workDirPath, environments,
            stdInStream, stdOutStream, stdErrStream)
        subProcess._handle = processRtnData.handle
    } finally {
        if (!program_c.isClosed()) {
            program_c.close()
        }
        if (!commandLine_c.isClosed()) {
            commandLine_c.close()
        }
        if (!envBlock_c.isClosed()) {
            envBlock_c.close()
        }
        unsafe {
            CJ_OS_FreeProcessInfo(processInfo_cp)
            CJ_OS_FreeProcessRtnData(processRtnData_cp)
            CJ_OS_FreeProcessStartInfo(processStartInfo_cp)
        }
    }

    return subProcess
}

// check and concat command，arguments to commandLine
@When[os == "Windows"]
func buildCommandLine(command: String, arguments: Array<String>): CStringResource {
    let cmdLineBuilder: StringBuilder = StringBuilder()
    // concatenate command
    let escapeCommand = escapeArgument(command)
    cmdLineBuilder.append(escapeCommand)
    // concatenate arguments
    for (arg in arguments) {
        cmdLineBuilder.append(r' ')
        cmdLineBuilder.append(escapeArgument(arg))
    }

    let cmdLine = cmdLineBuilder.toString()
    checkCommandLineLength(cmdLine)
    return unsafe { LibC.mallocCString(cmdLine).asResource() }
}

@When[os == "Windows"]
func escapeArgument(arg: String): String {
    if (arg.size == 0) {
        return "\"\""
    }

    var needEscape: Bool = false
    var needQuote: Bool = false
    let argRuneArr: Array<Rune> = arg.toRuneArray()
    for (argRune in argRuneArr) {
        if (argRune == r'"' || argRune == r'\\') {
            needEscape = true
        }

        // Whitespace characters beyond ' ' and '\t' also require quoting:
        // cmd-style parsers split on \r/\n/\v/\f even without plain spaces.
        // A quote always requires quoting too: a bare quote would toggle the
        // child's quoting mode at parse time.
        if (argRune == r'"' || argRune == r' ' || argRune == r'\t' || argRune == r'\r'
            || argRune == r'\n' || argRune == r'\v' || argRune == r'\f') {
            needQuote = true
        }
    }

    // Quote only when whitespace/control-whitespace or a quote is present.
    // Backslashes without quotes or whitespace pass through unchanged: the
    // MSVCRT parser keeps them literal, and cmd does not treat them as quote
    // escapes either, so quoting plain path arguments would only alter their
    // visible form for parsers that echo the raw command line.
    if (!needQuote) {
        return arg
    }

    var escapeArgBuilder: StringBuilder = StringBuilder()
    var slashCount = 0
    for (argRune in argRuneArr) {
        match (argRune) {
            case r'\\' => slashCount++
            case r'"' =>
                // Emit 2n backslashes (doubling the run) plus one escaping the
                // quote: the MSVCRT parser then yields n literal backslashes
                // and a literal quote for any run length n.
                var i = 0
                while (i < 2 * slashCount) {
                    escapeArgBuilder.append(r'\\')
                    i++
                }
                escapeArgBuilder.append(r'\\')
                escapeArgBuilder.append(r'"')
                slashCount = 0
            case _ =>
                // Backslashes not followed by a quote pass through unchanged.
                var i = 0
                while (i < slashCount) {
                    escapeArgBuilder.append(r'\\')
                    i++
                }
                escapeArgBuilder.append(argRune)
                slashCount = 0
        }
    }

    // Trailing backslashes must be doubled inside quotes (2n, an even run), or
    // they would swallow the closing quote at parse time.
    var i = 0
    while (i < 2 * slashCount) {
        escapeArgBuilder.append(r'\\')
        i++
    }
    let sb = StringBuilder(r'"')
    sb.append(escapeArgBuilder)
    sb.append(r'"')
    return sb.toString()
}

@When[os == "Windows"]
func createEnvironmentBlock(environments: ?Array<(String, String)>): CStringResource {
    let environmentArr: Array<(String, String)> = environments ?? return CString(CPointer()).asResource()

    if (environmentArr.size == 0) {
        return unsafe { LibC.mallocCString(String.fromUtf8Unchecked([0u8, 0u8])).asResource() }
    }

    let environment_arr: Array<String> = environmentArr |> map<(String, String), String> {
        envEntry: (String, String) =>
            let sb = StringBuilder(envEntry[0])
            sb.append(r'=')
            sb.append(envEntry[1])
            sb.append(r'\0')
            sb.toString()
    } |> collectArray
    let envBlockBuilder: StringBuilder = StringBuilder()
    environment_arr |> forEach<String> {
        envElement => envBlockBuilder.append(envElement)
    }
    envBlockBuilder.append(r'\0')
    return unsafe { LibC.mallocCString(envBlockBuilder.toString()).asResource() }
}

func initStdStream(processRtnData: ProcessRtnData): (OutputStream, InputStream, InputStream) {
    let stdInStream: OutputStream
    if (processRtnData.stdInHandle == INVALID_HANDLE) {
        stdInStream = NullProcessStream()
    } else {
        stdInStream = ProcessOutputStream(FileDescriptor(processRtnData.stdInHandle))
    }

    let stdOutStream: InputStream
    if (processRtnData.stdOutHandle == INVALID_HANDLE) {
        stdOutStream = NullProcessStream()
    } else {
        stdOutStream = ProcessInputStream(FileDescriptor(processRtnData.stdOutHandle))
    }

    let stdErrStream: InputStream
    if (processRtnData.stdErrHandle == INVALID_HANDLE) {
        stdErrStream = NullProcessStream()
    } else {
        stdErrStream = ProcessInputStream(FileDescriptor(processRtnData.stdErrHandle))
    }

    return (stdInStream, stdOutStream, stdErrStream)
}

// C-side resources owned by one Unix launch attempt. Every field starts in a
// safe empty state and freeLaunchCStrings releases whatever has been allocated
// and resets it, so phases can assign incrementally and any failure path cleans
// up exactly once without wide-scope local variables.
@When[os != "Windows"]
class UnixLaunchResources {
    var cmdArg_cArr: Array<CString> = Array<CString>()
    var environment_cArr: Array<CString> = Array<CString>()
    var cmdArg_cpHandle: ?CPointerHandle<CString> = None
    var environment_cpHandle: ?CPointerHandle<CString> = None
    var command_c: CString = CString(CPointer<UInt8>())
    var processStartInfo_cp: CPointer<ProcessStartInfo> = CPointer<ProcessStartInfo>()
    var processRtnData_cp: CPointer<ProcessRtnData> = CPointer<ProcessRtnData>()
    var processInfo_cp: CPointer<ProcessInfo> = CPointer<ProcessInfo>()
    var built: Bool = false
    var cStringsBuilt: Bool = false
    var hasEnvironment: Bool = false
    var cStringsFreed: Bool = false

    // Releases the command/args/env C strings, their raw-data handles and the
    // native start info. The guard makes any repeated call a no-op and the body
    // performs no allocation, so the cleanup itself cannot fail or mask the
    // error being propagated; the freed fields are never read again afterwards.
    // processRtnData_cp and processInfo_cp are freed by the caller separately.
    func freeLaunchCStrings(): Unit {
        if (cStringsFreed) {
            return
        }
        cStringsFreed = true
        unsafe {
            if (!command_c.isNull()) {
                LibC.free(command_c)
            }
            for (arg_cStr in cmdArg_cArr) {
                LibC.free(arg_cStr)
            }
            if (let Some(h) <- cmdArg_cpHandle) {
                releaseArrayRawData<CString>(h)
            }
            for (env_cStr in environment_cArr) {
                LibC.free(env_cStr)
            }
            if (let Some(h) <- environment_cpHandle) {
                releaseArrayRawData<CString>(h)
            }
            CJ_OS_FreeProcessStartInfo(processStartInfo_cp)
        }
    }

    /**
     * Builds the argument and environment C strings. On any failure (Exception
     * or Error) the finally block frees every CString allocated so far; the
     * holding lists always contain all CStrings allocated at that point and the
     * arrays join this object only after both conversions succeeded.
     *
     * @param command - the command to start.
     * @param arguments - the command arguments.
     * @param environment - the validated environment snapshot, None for
     * inheriting the current process environment.
     *
     * @throws ProcessException never thrown directly; allocation failures
     * propagate to the caller.
     */
    func buildCStrings(command: String, arguments: Array<String>, environment: ?Array<(String, String)>): Unit {
        // Some(snapshot with zero entries) means an EMPTY child environment and
        // must stay distinguishable from None (inherit the current environment).
        hasEnvironment = environment.isSome()
        let cmdArgCombinList: ArrayList<String> = ArrayList<String>.of(command)
        cmdArgCombinList.add(all: arguments)
        // Preallocate exact capacity so add() never grows: an OOM inside add()
        // would otherwise strand the just-allocated CString outside the list.
        let cmdArgList: ArrayList<CString> = ArrayList<CString>(cmdArgCombinList.size)
        let envCount: Int64 = match (environment) { case Some(env) => env.size; case None => 0 }
        let envList: ArrayList<CString> = ArrayList<CString>(envCount)
        try {
            for (arg in cmdArgCombinList) {
                cmdArgList.add(unsafe { LibC.mallocCString(arg) })
            }
            if (let Some(env) <- environment) {
                for (envEntry in env) {
                    let sb: StringBuilder = StringBuilder(envEntry[0])
                    sb.append(r'=')
                    sb.append(envEntry[1])
                    envList.add(unsafe { LibC.mallocCString(sb.toString()) })
                }
            }
            let cmdArgArr: Array<CString> = cmdArgList.toArray()
            let envArr: Array<CString> = envList.toArray()
            cmdArg_cArr = cmdArgArr
            environment_cArr = envArr
            cStringsBuilt = true
        } finally {
            if (!cStringsBuilt) {
                for (c in cmdArgList) {
                    unsafe { LibC.free(c) }
                }
                for (c in envList) {
                    unsafe { LibC.free(c) }
                }
            }
        }
    }

    /**
     * Acquires the raw pointers, starts the child process and releases every
     * launch resource right after CJ_OS_StartProcess returned (the native side
     * no longer reads them at that point). The runtime data and process info
     * pointers stay in this object for the caller to free.
     *
     * @param workingDir_c - working directory C string, empty when unset.
     * @param std_redirects - the three stdio redirect modes.
     * @param command - the command to start.
     *
     * @return the started child process.
     *
     * @throws ProcessException when the launch attempt fails, including memory
     * allocation failure or the child reporting a startup error.
     */
    func start(workingDir_c: CString, std_redirects: Array<ProcessRedirect>, command: String): SubProcess {
        try {
            cmdArg_cpHandle = Some(unsafe { acquireArrayRawData<CString>(cmdArg_cArr) })
            // Only map the env pointer when a snapshot was provided: a NULL envp
            // means "inherit the current environment" for the native side, while
            // a non-NULL pointer with a zero size means an empty environment.
            if (hasEnvironment) {
                environment_cpHandle = Some(unsafe { acquireArrayRawData<CString>(environment_cArr) })
            }
            let cmdArg_ptr: CPointer<CString> = match (cmdArg_cpHandle) {
                case Some(h) => h.pointer
                case None => CPointer<CString>()
            }
            let environment_pt: CPointer<CString> = match (environment_cpHandle) {
                case Some(h) => h.pointer
                case None => CPointer<CString>()
            }
            let stdIn_fd = matchRedirectFileHandle(std_redirects[0], StdIO.StdIn)
            let stdOut_fd = matchRedirectFileHandle(std_redirects[1], StdIO.StdOut)
            let stdErr_fd = matchRedirectFileHandle(std_redirects[2], StdIO.StdErr)
            command_c = unsafe { LibC.mallocCString(command) }
            let processStartInfo: ProcessStartInfo = ProcessStartInfo(command_c, cmdArg_ptr,
                UIntNative(cmdArg_cArr.size), workingDir_c, environment_pt, UIntNative(environment_cArr.size),
                stdIn_fd, stdOut_fd, stdErr_fd)
            processStartInfo_cp = allocProcessStartInfo()
            unsafe { processStartInfo_cp.write(processStartInfo) }
            processRtnData_cp = unsafe { CJ_OS_StartProcess(processStartInfo_cp) }
            if (processRtnData_cp.isNull()) { throw ProcessException("Failed to create process.") }
            let processRtnData: ProcessRtnData = unsafe { processRtnData_cp.read() }
            // Exec completed inside CJ_OS_StartProcess; the child reads these
            // strings only through the fork's COW snapshot, so freeing is safe.
            freeLaunchCStrings()
            if (processRtnData.errCode != 0) {
                throw ProcessException("Failed to create process: ${processRtnData.errMessage}.")
            }
            processInfo_cp = unsafe { CJ_OS_GetProcessInfoByPid(processRtnData.pid) }
            if (processInfo_cp.isNull()) { throw ProcessException("Failed to create process.") }
            let subProcess = finishChildSetup(this)
            built = true
            return subProcess
        } finally {
            // On any failure after the child started (Exception or Error),
            // close its pipes and reap it, or a zombie and pipe fds leak.
            if (!built && !processRtnData_cp.isNull()) { reapFailedChild(processRtnData_cp) }
            freeLaunchCStrings()
            unsafe {
                CJ_OS_FreeProcessInfo(processInfo_cp)
                CJ_OS_FreeProcessRtnData(processRtnData_cp)
            }
        }
    }
}

// Builds the process metadata and stdio wrappers for a started child and
// constructs the SubProcess wrapper around them. Unix-only: the holder class
// is gated out of Windows targets.
@When[os != "Windows"]
func finishChildSetup(res: UnixLaunchResources): SubProcess {
    let processRtnData: ProcessRtnData = unsafe { res.processRtnData_cp.read() }
    let processInfo: ProcessInfo = unsafe { res.processInfo_cp.read() }
    let pid: Int32 = processRtnData.pid
    let (commandInfo, name, workDirPath, argumentsInfo, commandLine, environments) = getProcessInfo(processInfo)
    let (stdInStream, stdOutStream, stdErrStream) = initStdStream(processRtnData)
    let subProcess = SubProcess(Int64(pid), name, commandInfo, argumentsInfo, commandLine, workDirPath,
        environments, stdInStream, stdOutStream, stdErrStream)
    return subProcess
}

@When[os != "Windows"]
func buildSubProcess(command: String, arguments: Array<String>, workingDir_c: CString,
    envPair: (?Map<String, String>, ?Array<(String, String)>), std_redirects: Array<ProcessRedirect>): SubProcess {
    let res = UnixLaunchResources()
    let (_, environmentSnapshot) = envPair
    res.buildCStrings(command, arguments, environmentSnapshot)
    return res.start(workingDir_c, std_redirects, command)
}

/**
 * Allocates the native start-info struct.
 *
 * @return the allocated pointer, owned by the caller and to be freed with
 * CJ_OS_FreeProcessStartInfo.
 *
 * @throws ProcessException when the allocation fails.
 */
func allocProcessStartInfo(): CPointer<ProcessStartInfo> {
    let processStartInfo_cp: CPointer<ProcessStartInfo> = unsafe { CJ_OS_CreateProcessStartInfo() }
    if (processStartInfo_cp.isNull()) {
        throw ProcessException("Failed to create process.")
    }
    return processStartInfo_cp
}

// Closes the child-side pipe handles and reaps a started child after a failed
// setup. Runs for Exception and Error alike. Unix-only: the Windows branch has
// no started child to reap (CJ_OS_WaitSubProcessExit differs per platform).
@When[os != "Windows"]
func reapFailedChild(processRtnData_cp: CPointer<ProcessRtnData>): Unit {
    let processRtnData: ProcessRtnData = unsafe { processRtnData_cp.read() }
    unsafe {
        if (processRtnData.stdInHandle >= 0) {
            CJ_OS_CloseFile(processRtnData.stdInHandle)
        }
        if (processRtnData.stdOutHandle >= 0) {
            CJ_OS_CloseFile(processRtnData.stdOutHandle)
        }
        if (processRtnData.stdErrHandle >= 0) {
            CJ_OS_CloseFile(processRtnData.stdErrHandle)
        }
    }
    // Only a positive pid identifies the child created by this call. The
    // native layer keeps INVALID_PID (-1) until fork succeeds, and passing
    // it to waitpid would wait for and reap an arbitrary sibling child.
    if (processRtnData.pid > 0) {
        unsafe { CJ_OS_WaitSubProcessExit(processRtnData.pid) }
    }
}

/**
 * matchRedirectFileHandle
 *
 * @param redirect - process redirect mode, include pipe, inherit, discard and fromfile
 * @param stdio    - stdio type, include stdin, stdout and stderr
 *
 * @return IntNative
 */
func matchRedirectFileHandle(redirect: ProcessRedirect, stdio: StdIO): IntNative {
    return match (redirect) {
        case ProcessRedirect.Pipe => INVALID_HANDLE
        case ProcessRedirect.Inherit => match (stdio) {
            case StdIO.StdIn => getStdInHandle()
            case StdIO.StdOut => getStdOutHandle()
            case StdIO.StdErr => getStdErrHandle()
        }
        case ProcessRedirect.Discard =>
            if (let Some(fileHandle) <- getNulFileHandle()) {
                fileHandle
            } else {
                throw ProcessException("Failed to open null file: cannot redirect stdio to discard mode.")
            }
        case ProcessRedirect.FromFile(file: File) =>
            let fileUnavailable: Bool = if (exists(file.info.path)) {
                file.isClosed()
            } else {
                true
            }
            if (fileUnavailable) {
                throw ProcessException("Redirect file is closed or does not exist.")
            }
            file.fileDescriptor.fileHandle
    }
}

public func findProcess(pid: Int64): Process {
    if (pid > Int64(Int32.Max) || pid < 0) {
        throw IllegalArgumentException("Invalid pid '${pid}'.")
    }
    return Process.buildProcess(Int32(pid))
}

/**
 * Validates environment entries in a single pass and freezes the validated
 * entries into an array. Validation and envp construction must observe exactly
 * the same entries even when the caller passes a custom Map whose iteration
 * differs between passes, so buildSubProcess only ever receives this snapshot.
 *
 * @param environment - the caller-provided environment map.
 *
 * @return the validated snapshot, None when environment is None.
 *
 * @throws IllegalArgumentException when any key contains '=' or a null
 * character, or any value contains a null character.
 */
func snapshotValidatedEnvironment(environment: ?Map<String, String>): ?Array<(String, String)> {
    let envMap = environment ?? return None
    let snapshot: ArrayList<(String, String)> = ArrayList<(String, String)>()
    for (envEntry in envMap) {
        if (envEntry[0].contains("\0") || envEntry[0].contains("=") || envEntry[1].contains("\0")) {
            throw IllegalArgumentException("Environment entry '${envEntry[0]}' contains invalid character.")
        }
        snapshot.add(envEntry)
    }
    return Some(snapshot.toArray())
}

private func launchImpl(
    command: String,
    arguments: Array<String>,
    workingDirectory: ?Path,
    environment: ?Map<String, String>,
    stdIn: ProcessRedirect,
    stdOut: ProcessRedirect,
    stdErr: ProcessRedirect
): SubProcess {
    var std_redirects: Array<ProcessRedirect> = [stdIn, stdOut, stdErr]
    // check command, arguments and environment, can not be empty or Null.
    // workingDirectory must be directory.
    if (command.contains("\0")) {
        throw IllegalArgumentException("Command '${command}' contains null character.")
    }

    for (arg in arguments) {
        if (arg.contains("\0")) {
            throw IllegalArgumentException("Argument '${arg}' contains null character.")
        }
    }

    let environmentSnapshot = snapshotValidatedEnvironment(environment)

    if (let Some(dir) <- workingDirectory) {
        try {
            if (!FileInfo(dir).isDirectory()) {
                throw IllegalArgumentException("Working directory '${dir}' must be a directory.")
            }
        } catch (_: FSException) {
            throw IllegalArgumentException("Working directory '${dir}' does not exist.")
        }
    }

    if (getNulFileHandle().isNone() && Process.hasDiscardMode(std_redirects)) {
        throw IllegalArgumentException("Failed to open null file: cannot redirect stdio to discard mode.")
    }

    // convert attribute from String to CString
    // if workingDir is None, it means exec the command in current dir.
    let workingDir_c: CString = match (workingDirectory) {
        case Some(dir) => unsafe { LibC.mallocCString(dir.toString()) }
        case _ => CString(CPointer())
    }

    try {
        return buildSubProcess(command, arguments, workingDir_c, (environment, environmentSnapshot), std_redirects)
    } finally {
        // release malloc space
        unsafe {
            workingDir_c.asResource().close()
        }
    }
}

/**
 * start a new subProcess using command and arguments which provide by user.
 *
 * @param command - vaild system command, should not be empty string and can not include Null character.
 * @param arguments - command arguments, each of the arguments should not be empty string and can not include Null character.
 * @param workingDirectory - command working directory, if None, means inherit current process working directory.
 * @param environment - command working environment, if None, means inherit current process environment.
 * @param stdIn - stdIn redirect mode.
 * @param stdOut - stdOut redirect mode.
 * @param stdErr - stdErr redirect mode.
 *
 * @return SubProcess - a new subProcess instance.
 */
@When[os != "iOS"]
public func launch(
    command: String,
    arguments: Array<String>,
    workingDirectory!: ?Path = None,
    environment!: ?Map<String, String> = None,
    stdIn!: ProcessRedirect = Inherit,
    stdOut!: ProcessRedirect = Inherit,
    stdErr!: ProcessRedirect = Inherit
): SubProcess {
    launchImpl(command, arguments, workingDirectory, environment, stdIn, stdOut, stdErr)
}

@When[os == "iOS"]
@Deprecated
public func launch(
    command: String,
    arguments: Array<String>,
    workingDirectory!: ?Path = None,
    environment!: ?Map<String, String> = None,
    stdIn!: ProcessRedirect = Inherit,
    stdOut!: ProcessRedirect = Inherit,
    stdErr!: ProcessRedirect = Inherit
): SubProcess {
    launchImpl(command, arguments, workingDirectory, environment, stdIn, stdOut, stdErr)
}

/**
 * func execute is combine the launch and wait.
 * provide a convenient way for user, which want start a subprocess and wait the command exec return code.
 */
@When[os != "iOS"]
public func execute(
    command: String,
    arguments: Array<String>,
    workingDirectory!: ?Path = None,
    environment!: ?Map<String, String> = None,
    stdIn!: ProcessRedirect = Inherit,
    stdOut!: ProcessRedirect = Inherit,
    stdErr!: ProcessRedirect = Inherit,
    timeout!: ?Duration = None
): Int64 {
    let exitCode = executeImpl(command, arguments, workingDirectory, environment, stdIn, stdOut, stdErr, timeout)
    exitCode
}

@When[os == "iOS"]
@Deprecated
public func execute(
    command: String,
    arguments: Array<String>,
    workingDirectory!: ?Path = None,
    environment!: ?Map<String, String> = None,
    stdIn!: ProcessRedirect = Inherit,
    stdOut!: ProcessRedirect = Inherit,
    stdErr!: ProcessRedirect = Inherit,
    timeout!: ?Duration = None
): Int64 {
    executeImpl(command, arguments, workingDirectory, environment, stdIn, stdOut, stdErr, timeout)
}

private func executeImpl(
    command: String,
    arguments: Array<String>,
    workingDirectory: ?Path,
    environment: ?Map<String, String>,
    stdIn: ProcessRedirect,
    stdOut: ProcessRedirect,
    stdErr: ProcessRedirect,
    timeout: ?Duration
): Int64 {
    let subProcess = launch(command, arguments, workingDirectory: workingDirectory, environment: environment,
        stdIn: stdIn, stdOut: stdOut, stdErr: stdErr)
    try {
        return subProcess.wait(timeout: timeout)
    } catch (e: TimeoutException) {
        // Only a local reference is held here, so after the timeout the child
        // would otherwise never be reaped on Unix.
        reapSubProcessAfterTimeout(subProcess)
        throw e
    }
}

/**
 * func executeWithOutput is combine the start and waitOutput.
 * provide a convenient way for user, which want start a subprocess and wait the command exec output and err result.
 */
@When[os != "iOS"]
public func executeWithOutput(
    command: String,
    arguments: Array<String>,
    workingDirectory!: ?Path = None,
    environment!: ?Map<String, String> = None,
    stdIn!: ProcessRedirect = Inherit,
    stdOut!: ProcessRedirect = Pipe,
    stdErr!: ProcessRedirect = Pipe
): (Int64, Array<Byte>, Array<Byte>) {
    let output = executeWithOutputImpl(command, arguments, workingDirectory, environment, stdIn, stdOut, stdErr)
    output
}

@When[os == "iOS"]
@Deprecated
public func executeWithOutput(
    command: String,
    arguments: Array<String>,
    workingDirectory!: ?Path = None,
    environment!: ?Map<String, String> = None,
    stdIn!: ProcessRedirect = Inherit,
    stdOut!: ProcessRedirect = Pipe,
    stdErr!: ProcessRedirect = Pipe
): (Int64, Array<Byte>, Array<Byte>) {
    executeWithOutputImpl(command, arguments, workingDirectory, environment, stdIn, stdOut, stdErr)
}

private func executeWithOutputImpl(
    command: String,
    arguments: Array<String>,
    workingDirectory: ?Path,
    environment: ?Map<String, String>,
    stdIn: ProcessRedirect,
    stdOut: ProcessRedirect,
    stdErr: ProcessRedirect
): (Int64, Array<Byte>, Array<Byte>) {
    let subProcess = launch(command, arguments, workingDirectory: workingDirectory, environment: environment,
        stdIn: stdIn, stdOut: stdOut, stdErr: stdErr)
    subProcess.waitOutput()
}
