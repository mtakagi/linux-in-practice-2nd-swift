// The Swift Programming Language
// https://docs.swift.org/swift-book

import Glibc

@main
struct intignore {
    static func main() {
        signal(SIGINT, SIG_IGN)
        while true {

        }
    }
}
