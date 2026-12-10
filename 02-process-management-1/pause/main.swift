// The Swift Programming Language
// https://docs.swift.org/swift-book

#if canImport(Glibc)
import Glibc
#elseif canImport(Musl)
import Musl
#endif

@main
struct pause {
    static func main() {
#if canImport(Glibc)
    Glibc.pause()
#elseif canImport(Musl)
    Musl.pause()
#endif
    }
}
