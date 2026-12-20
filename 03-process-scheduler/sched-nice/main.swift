import CLinux
import Glibc

let nloopForEstimation = 1_000_000_000
var nloopPerMsec: Int = 0
let progname = CommandLine.arguments[0]

func usage() -> Never {
    print(
        """
        使い方: \(progname) <nice値>
        * 論理CPU0上で100ミリ秒程度CPUリソースを消費する負荷処理を2つ起動した後に、両方のプロセスの終了を待つ。
        * 負荷処理0,1のnice値はそれぞれ0（デフォルト）、<nice値>とする。
        * "sched-2.png"というファイルに実行結果を示したグラフを書き出す。
        * グラフのx軸はプロセス開始からの経過時間[ミリ秒]、y軸は進捗[%]
        """)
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

guard let niceValue = Int32(CommandLine.arguments[1]) else {
    usage()
}

let concurrency = 2

set_cpu_affinity(0)

nloopPerMsec = estimateLoopsPerMsec()
let start = perfCounter()

for i in 0..<concurrency {
    let pid = fork()

    if pid < 0 {
        exit(1)
    } else if pid == 0 {
        if i == concurrency - 1 {
            nice(niceValue)
        }
        childFn(i)
    }
}

for _ in 0..<concurrency {
    wait(nil)
}

system("gnuplot -e 'n=\(concurrency)' 03-process-scheduler/plot-sched.gp")
