import CLinux
import Glibc

let nloopForEstimation = 1_000_000_000
var nloopPerMsec: Int = 0
let progname = CommandLine.arguments[0]

func usage() -> Never {
    print("使い方: \(progname) <プロセス数>")
    exit(1)
}

func perfCounter() -> Double {
    var ts = timespec()

    if clock_gettime(CLOCK_MONOTONIC, &ts) == 0 {
        return Double(ts.tv_sec) + Double(ts.tv_nsec) / 1e9
    }

    return 0
}

func estimateLoopsPerMsec() -> Int {
    let before = perfCounter()

    for _ in 0..<nloopForEstimation {

    }

    let after = perfCounter()

    return Int(Double(nloopForEstimation) / (after - before) / 1000)
}

@MainActor
func childFn(_ n: Int) {
    var progress = [Double](repeating: 0.0, count: 100)

    for i in 0..<100 {
        for _ in 0..<nloopPerMsec {

        }

        progress[i] = perfCounter()
    }

    guard let f = fopen("\(n).data", "w") else {
        perror("fopen")
        exit(EXIT_FAILURE)
    }

    for i in 0..<100 {
        fputs("\((progress[i] - start) * 1000)\t\(i)\n", f)
    }

    fclose(f)

    exit(0)
}

if CommandLine.arguments.count < 2 {
    usage()
}

guard let concurrency = Int(CommandLine.arguments[1]), concurrency >= 1 else {
    print("<並列度>は1以上の整数にしてください： \(CommandLine.arguments[1])")
    usage()
}

set_cpu_affinity(0)

nloopPerMsec = estimateLoopsPerMsec()
let start = perfCounter()

for i in 0..<concurrency {
    let pid = fork()

    if pid < 0 {
        exit(1)
    } else if pid == 0 {
        childFn(i)
    }
}

for _ in 0..<concurrency {
    wait(nil)
}
