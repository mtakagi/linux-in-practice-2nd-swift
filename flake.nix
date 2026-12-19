{
  description = "Linux internals experiments in Swift";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };

      # Swift Static Linux SDK (musl) for fully static executables.
      # It must match the Swift compiler version exactly.
      swiftVersion = "6.4.2";
      staticSdkVersion = "0.1.0";
      staticSdkName = "swift-${swiftVersion}-RELEASE_static-linux-${staticSdkVersion}";

      swiftStaticSdk =
        assert pkgs.lib.assertMsg (pkgs.swift.version == swiftVersion)
          "Static Linux SDK is for Swift ${swiftVersion}, but nixpkgs provides ${pkgs.swift.version}. Update swiftVersion and the SDK hash.";
        pkgs.stdenvNoCC.mkDerivation {
          pname = "swift-static-linux-sdk";
          version = "${swiftVersion}-${staticSdkVersion}";
          src = pkgs.fetchurl {
            url = "https://download.swift.org/swift-${swiftVersion}-release/static-sdk/swift-${swiftVersion}-RELEASE/${staticSdkName}.artifactbundle.tar.gz";
            # Checksum published at https://www.swift.org/api/v1/install/releases.json
            sha256 = "3786b179936d9cc9e266dd506bd1654176358d7b25288e243359f4d17cc4dc5a";
          };
          dontConfigure = true;
          dontBuild = true;
          # Keep the SDK's static libraries untouched (no strip / patchelf).
          dontFixup = true;
          installPhase = ''
            # SwiftPM looks for (and cannot create) this directory in the read-only store.
            mkdir -p $out/swift-sdks/configuration
            cp -r . $out/swift-sdks/${staticSdkName}.artifactbundle
          '';
        };

      # `swift build` for a fully static executable using the SDK above.
      # libc++abi / libunwind are added because the GNU linker used here
      # does not pull them in automatically.
      swiftBuildStatic = pkgs.writeShellScriptBin "swift-build-static" ''
        exec swift build \
          --swift-sdks-path ${swiftStaticSdk}/swift-sdks \
          --swift-sdk x86_64-swift-linux-musl \
          --scratch-path .build-static \
          -Xlinker -lc++abi -Xlinker -lunwind \
          "$@"
      '';
    in
    {
      devShells.${system}.default = pkgs.mkShell {
        packages = with pkgs; [
          # Swift toolchain
          swift
          swiftpm
          sourcekit-lsp
          swift-format
          lldb
          swiftBuildStatic

          # Development tools
          git
          clang
          clang-tools # clang-format / clang-tidy / clangd for CLinux
          pkg-config

          # Linux internals
          strace
          ltrace
          procps
          sysstat
          util-linux
          time
          gnuplot
        ];

        # Enable the repository's git hooks (swift-format on pre-commit).
        shellHook = ''
          git config --local core.hooksPath .githooks 2>/dev/null || true
          # The Swift toolchain puts an unwrapped clang (which looks in /usr/include)
          # first on PATH; prefer the Nix-wrapped clang-tools.
          export PATH=${pkgs.clang-tools}/bin:$PATH
        '';
      };
    };
}