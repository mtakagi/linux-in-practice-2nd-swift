// swift-tools-version: 6.4
import PackageDescription

func experiment(
    _ chapter: String,
    _ name: String,
    dependencies: [Target.Dependency] = [],
    exclude: [String] = [],
    swiftSettings: [SwiftSetting] = [],
    linkerSettings: [LinkerSetting] = []
) -> Target {
    .executableTarget(
        name: "ch\(chapter.prefix(2))-\(name)",
        dependencies: dependencies,
        path: "\(chapter)/\(name)",
        exclude: exclude,
        swiftSettings: swiftSettings,
        linkerSettings: linkerSettings
    )
}

let package = Package(
    name: "linux-in-practice-2nd-swift",
    targets: [
        .target(
            name: "CLinux",
            path: "CLinux"
        ),
        // Chapter 01
        experiment(
            "01-operating-system-overview",
            "hello",
            exclude: ["hello.log"]
        ),
        experiment("01-operating-system-overview", "inf-loop"),
        experiment("01-operating-system-overview", "pause"),
        experiment("01-operating-system-overview", "syscall-inf-loop"),
        // Chapter 02
        experiment("02-process-management-1", "fork"),
        experiment("02-process-management-1", "fork-and-exec"),
        experiment("02-process-management-1", "intignore"),
        experiment(
            "02-process-management-1",
            "pause",
            linkerSettings: [.unsafeFlags(["-Xlinker", "-no-pie"])]
        ),
        experiment("02-process-management-1", "spawn"),
        experiment("02-process-management-1", "spawn-by-fork-and-exec"),
        // Chapter 03
        experiment(
            "03-process-scheduler",
            "load",
            // Keep the empty busy loop: with -O it is removed entirely.
            swiftSettings: [.unsafeFlags(["-Onone"])]
        ),
        experiment(
            "03-process-scheduler",
            "sched",
            dependencies: ["CLinux"],
            // Keep the empty busy loop: with -O it is removed entirely.
            swiftSettings: [.unsafeFlags(["-Onone"])]
        ),
        experiment(
            "03-process-scheduler",
            "sched-nice",
            dependencies: ["CLinux"],
            // Keep the empty busy loop: with -O it is removed entirely.
            swiftSettings: [.unsafeFlags(["-Onone"])]
        ),
    ]
)
