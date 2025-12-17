// The Swift Programming Language
// https://docs.swift.org/swift-book

import Glibc

@main
struct fork {
    static func main() {
        let ret = Glibc.fork()

        if ret == 0 {
            let arg = ["echo", "pid=\(getpid()) からこんにちは"]
            var carg = arg.map { strdup($0) }

            carg.append(nil)
            
            print("子プロセス: pid=\(getpid()), 親プロセスのpid=\(getppid())")
            _ = "/bin/echo".withCString() { cPath in
                execve(cPath, &carg, nil)
            }

            for p in carg where p != nil {
                free(p)
            }
            
            _exit(1)
        } else if ret > 0 {
            print("親プロセス: pid=\(getpid()), 子プロセスのpid=\(ret)")
            _exit(0)
        }

        _exit(1)
    }
}
