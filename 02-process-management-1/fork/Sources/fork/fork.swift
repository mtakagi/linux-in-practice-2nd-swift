// The Swift Programming Language
// https://docs.swift.org/swift-book

import Glibc

@main
struct fork {
    static func main() {
        let ret = Glibc.fork()

        if ret == 0 {
            print("子プロセス: pid=\(getpid()), 親プロセスのpid=\(getppid())")
	        exit(0)
        } else if ret > 0 {
            print("親プロセス: pid=\(getpid()), 子プロセスのpid=\(ret)")
            exit(0)
        }

        exit(1)
    }
}
