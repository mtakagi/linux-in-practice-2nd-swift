// The Swift Programming Language
// https://docs.swift.org/swift-book

import Glibc

let ret = fork()

if ret == 0 {
    let arg = ["echo", "pid=\(getpid()) からこんにちは"]
    var carg = arg.map { strdup($0) }  // Swift の文字列を C 文字列に変換

    carg.append(nil)  // 配列の最後に NULL を追加

    print("子プロセス: pid=\(getpid()), 親プロセスのpid=\(getppid())")
    // execve は stdio のバッファを書き出さずにプログラムを置き換えるため、
    // パイプやファイルに出力するときは print の内容が失われる
    fflush(nil)
    _ = "/bin/echo".withCString { cPath in
        execve(cPath, &carg, nil)
    }

    // execve が失敗した場合にメモリを解放
    for p in carg where p != nil {
        free(p)
    }

    _exit(1)
} else if ret > 0 {
    print("親プロセス: pid=\(getpid()), 子プロセスのpid=\(ret)")
    exit(0)  // _exit だとバッファが書き出されないので exit を使う
}

_exit(1)
