// The Swift Programming Language
// https://docs.swift.org/swift-book

import Glibc

let ret = fork()

if ret == 0 {
    let arg = ["echo", "fork()とexecve()によって生成されました"]
    var carg = arg.map { strdup($0) }

    carg.append(nil)

    _ = "/bin/echo".withCString { cPath in
        execve(cPath, &carg, nil)
    }

    for p in carg where p != nil {
        free(p)
    }
} else if ret > 0 {
    print("echoコマンドを生成しました")
}
