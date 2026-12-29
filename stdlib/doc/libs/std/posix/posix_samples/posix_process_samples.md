# 进程相关操作

下面是进程相关操作示例，以下示例不支持 Windows 平台。

示例：

<!-- run -->
```cangjie
import std.posix.*

main(): Int64 {
    // 调整当前线程的优先级，参数超过上限时取上限 19
    var niceResult = nice(200)
    println("nice(200): ${niceResult}")

    // 向当前进程组发送 SIGCHLD 信号
    var killResult = kill(0, SIGCHLD)
    println("kill(0, SIGCHLD): ${killResult}")

    // 向当前进程组发送 SIGURG 信号
    var killpgResult = killpg(0, SIGURG)
    println("killpg(0, SIGURG): ${killpgResult}")

    // 判断文件描述符是否关联终端
    var isattyResult1 = isatty(0) && isatty(1) && isatty(2)
    println("isatty(0/1/2): ${isattyResult1}")
    var isattyResult2 = isatty(-23) || isatty(4) || isatty(455) || isatty(43332)
    println("isatty(-23/4/455/43332): ${isattyResult2}")

    return 0
}
```

运行结果如下（根据系统环境不同返回结果可能不同）：

```text
nice(200): 19
kill(0, SIGCHLD): 0
killpg(0, SIGURG): 0
isatty(0/1/2): true
isatty(-23/4/455/43332): false
```
