# AGENTS.md

## 概要

『［試して理解］Linuxのしくみ 増補改訂版』を参考に、Swiftを用いてLinuxの内部動作を学習・検証する。

参考：

- https://direct.gihyo.jp/view/item/000000002836?category_page_id=network02
- https://github.com/satoru-takeuchi/linux-in-practice-2nd

## 開発環境

- Ubuntu（x86_64）
- Swift 6 / SwiftPM
- Nix Flakesによる開発環境管理

## 実装方針

- Swiftらしい簡潔な実装を優先する。
- 必要に応じて `Glibc` やLinux固有のAPIを使用する。
- 実験対象の低水準APIを高水準APIで隠蔽しない。
- 不必要な抽象化や外部ライブラリの導入を避ける。
- 原著にない実験や検証も積極的に行う。
- 静的ビルドしたい場合は libc を `#if canImport(Glibc) / #elseif canImport(Musl)` で import する（静的ビルドは musl を使うため）。

## リポジトリ構成

- 章のディレクトリ構成は原著に合わせる。
- 実験ごとにExecutable Targetを定義する。
- `Package.swift` はルートで一元管理する。

## コマンド

- `nix develop -c swift build`: すべてのターゲットを動的ビルド
- `nix develop -c swift-build-static --product <ターゲット名>`: 指定したターゲットを静的ビルド（例: `--product ch01-pause`）
- `nix develop -c swift format lint --strict -r Package.swift 0*/`: フォーマットチェック（CIと同じ）
- `nix develop -c clang-format --dry-run --Werror CLinux/*.c CLinux/include/*.h`: Cコードのフォーマットチェック（CIと同じ）
- `nix develop -c clang-tidy CLinux/*.c`: Cコードの静的解析（CIと同じ）
- コミット時に pre-commit フック（`.githooks/pre-commit`）が Swift と C のファイルを自動整形する。
- 出力先は動的ビルドが `.build/`、静的ビルドが `.build-static/`。
- どちらのビルドにも `-c release` を指定できる。性能を測る実験はreleaseビルドを使う。

## 作業上の注意

- 実験コード（`main.swift`）はユーザー自身が書く。エージェントは指摘・提案にとどめ、直接編集しない。
- 無関係な変更を行わない。
- 無限ループや大量のリソースを消費する実験の実行に注意する。
- Gitのグローバル設定はHome Managerで管理されているため変更しない。
- 未検証の事項は明示する。
- 説明および作業報告は日本語で行う。