{
  description = "Linux internals experiments in Swift";

  inputs = {
    nixpkgs.url = "github:NixOS/nixpkgs/nixos-unstable";
  };

  outputs = { self, nixpkgs }:
    let
      system = "x86_64-linux";
      pkgs = import nixpkgs { inherit system; };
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

          # Development tools
          git
          clang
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
        '';
      };
    };
}