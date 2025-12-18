// The Swift Programming Language
// https://docs.swift.org/swift-book

import Glibc

@main
struct spawn {
    static func main() {
        let arg = ["echo", "echo", "posix_spawn()によって生成されました"]
        var carg = arg.map { strdup($0) }
        var pid : pid_t = 0

        carg.append(nil)

        _ = "/bin/echo".withCString() { cPath in 
            posix_spawn(&pid, cPath, nil, nil, &carg, nil)
        }
        print("echoコマンドを生成しました")
    }
}
