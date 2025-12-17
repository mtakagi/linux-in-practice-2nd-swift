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
            execve("/bin/echo", &carg, nil)
            exit(0)
        } else if ret > 0 {
            print("親プロセス: pid=\(getpid()), 子プロセスのpid=\(ret)")
            exit(0)
        }

        exit(1)
    }

    static func makeCString(from str: String) -> UnsafeMutablePointer<CChar> {
      let utf8 = str.utf8CString
      let count = utf8.count 

    let result = UnsafeMutableBufferPointer<CChar>.allocate(capacity: count)
    _ = utf8.withUnsafeBufferPointer { baseAddress in
        result.initialize(from: baseAddress)
    }
    return result.baseAddress!
    }
}
