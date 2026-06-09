# macOS dotfiles

Apple Silicon Mac向けのdotfilesです。環境の責務を次のように分けています。

- **nix-darwin / Home Manager**: CLI、シェル、設定ファイル、macOS defaults、Dock
- **Homebrew**: GUIアプリ
- **mise**: プロジェクトごとの言語・開発ツール
- **`mac/local.nix`**: 公開しないユーザー名、ホスト名、Git個人情報

## 初回セットアップ

1. このリポジトリをMacへcloneします。
2. bootstrapを実行します。

```sh
cd dotfiles/mac
/bin/sh ./bootstrap.sh
```

初回実行では `local.example.nix` から `local.nix` が作成され、処理が停止します。
プレースホルダーを自分の情報へ変更して、もう一度 `/bin/sh ./bootstrap.sh` を実行してください。

bootstrapは次を順番に実行します。

1. macOSとApple Siliconであることを確認
2. Xcode Command Line Toolsを確認
3. Homebrewをインストール
4. `Brewfile` のGUIアプリをインストール
5. Determinate Nix InstallerでNixをインストール
6. 既存の設定ファイルをタイムスタンプ付きでバックアップ
7. nix-darwinとHome Managerを適用

## 更新

```sh
cd mac
nix flake update --flake path:.
/bin/sh ./bootstrap.sh
```

`bootstrap.sh`、`brew bundle`、Nixの宣言的設定は繰り返し実行できます。既存設定の
バックアップは、Nix管理のシンボリックリンクではないファイルが存在する場合だけ作成します。
`local.nix` はGit管理外なので、手動でFlakeを操作するときも `path:.` を指定してください。
初回セットアップ後に `nix flake update --flake path:.` を一般ユーザーとして実行し、
生成された `flake.lock` をコミットすると依存バージョンを固定できます。

## 構成

```text
mac/
├── Brewfile
├── bootstrap.sh
├── flake.nix
├── local.example.nix
├── dotfiles/
│   ├── gitconfig
│   ├── ghostty/config
│   ├── vimrc
│   ├── vscode/settings.json
│   └── zshrc
└── modules/
    ├── darwin.nix
    └── home.nix
```

## 公開リポジトリと個人情報

公開する `gitconfig` には汎用設定だけを置き、氏名とメールアドレスは
Git管理外の `local.nix` からHome Manager経由で `~/.gitconfig.local` に生成します。
`local.nix` をFlake評価へ含めるため、bootstrapはリポジトリではなく `path:` Flakeとして
`mac/` ディレクトリを参照します。bootstrapは `local.nix` のパーミッションを `600` に
設定します。ただし、Nix評価で生成される値はローカルのNix storeに保存される可能性があるため、
APIトークンや秘密鍵などの本当の秘密情報は記載しないでください。

HomebrewとNixの初回インストーラーは公式HTTPS URLから一時ファイルへ取得して実行します。
厳密な供給網対策が必要な場合は、実行前にインストーラー内容と上流の署名・ハッシュを確認してください。

`local.nix` の代替には、環境変数、ホスト別の公開設定、非公開Flake、
`sops-nix` / `agenix` による暗号化があります。APIトークン、SSH秘密鍵、署名鍵などの
秘密情報は `local.nix` に保存せず、将来的に `sops-nix` 等で管理してください。

## 主な設定

- zsh、Starship、mise、Vim
- Ghostty設定
- VS Code設定と `indent-rainbow` / `material-icon-theme`
- Finderの隠しファイルと拡張子表示
- キーリピート高速化
- Dockの自動非表示、最近使ったアプリ非表示、アプリ順序
- スクリーンショット保存先: `~/Pictures/Screenshots`
