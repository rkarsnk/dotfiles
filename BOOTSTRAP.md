# 新規Mac初期化後のブートストラップ

macOS を初期化（またはクリーンインストール）した Mac に、この dotfiles を初めて適用するまでの手順です。
例として `MacMiniM4` を使います。別のホストに適用するときは、ホスト名を `hosts/<machine>` のディレクトリ名に置き換えてください。

> [!IMPORTANT]
> [Makefile](Makefile) は `scutil --get LocalHostName` の結果を使ってビルド対象（`.#<ホスト名>` / `.#rkarsnk@<ホスト名>`）を決めます。
> そのため、**最初に LocalHostName を `hosts/` 配下のディレクトリ名と完全に一致させてください**。

## 0. macOS の初期セットアップ

- 初期設定アシスタントでユーザー `rkarsnk` を作成します。[lib/default.nix](lib/default.nix) の `username` / `homeDirectory` と一致させる必要があります。
- 移行アシスタントでの全データ移行は行いません（`.ssh` などは後の手順で Time Machine から個別に戻します）。

## 1. ホスト名を設定する

```bash
sudo scutil --set LocalHostName MacMiniM4
# 任意: ここで揃えておくと分かりやすい（nix-darwin の networking.hostName でも後から設定される）
sudo scutil --set ComputerName MacMiniM4
sudo scutil --set HostName MacMiniM4

scutil --get LocalHostName   # => MacMiniM4 になっていることを確認
```

## 2. Xcode Command Line Tools をインストールする

`git` や Homebrew のビルドに必要です。

```bash
xcode-select --install
```

GUI のダイアログに従ってインストールし、完了後に `xcode-select -p` でパスが表示されることを確認します。

## 3. Nix（公式インストーラ）をインストールする

Determinate Nix ではなく、nixos.org の公式インストーラでマルチユーザー（daemon）インストールします。

```bash
sh <(curl --proto '=https' --tlsv1.2 -L https://nixos.org/nix/install) --daemon
```

インストール後、**新しいターミナルを開いて**確認します（既存のシェルには PATH が反映されません）。

```bash
nix --version
```

### flakes を有効化する

公式インストーラは `nix-command` / `flakes` を有効にしません。
[modules/darwin/system-shared.nix](modules/darwin/system-shared.nix) には `nix.settings.experimental-features = "nix-command flakes";` がありますが、同ファイルで `nix.enable = false;` にしているため nix-darwin は `/etc/nix/nix.conf` を管理せず、この設定は反映されません。
そのため、`/etc/nix/nix.conf` に手動で追記します（手順 8 の `nix run` と以降の `nix` / `darwin-rebuild` で必要）。

```bash
echo 'experimental-features = nix-command flakes' | sudo tee -a /etc/nix/nix.conf
sudo launchctl kickstart -k system/org.nixos.nix-daemon   # daemon に設定を読み直させる
nix flake --help >/dev/null && echo "flakes OK"
```

## 4. Homebrew をインストールする

nix-darwin の `homebrew` モジュール（[modules/darwin/homebrew.nix](modules/darwin/homebrew.nix)）は Homebrew 本体をインストールしないため、先に手動でインストールします。

```bash
/bin/bash -c "$(curl -fsSL https://raw.githubusercontent.com/Homebrew/install/HEAD/install.sh)"
```

`/opt/homebrew/bin/brew --version` で確認します（PATH は nix-darwin 適用後に `environment.systemPath` で通ります）。

## 5. 1Password を先に入れてサインインする

次の手順で App Store のパスワードを 1Password から入力できるよう、`1password` cask だけを先に Homebrew で入れてサインインしておきます。
（`1password` は [modules/darwin/homebrew.nix](modules/darwin/homebrew.nix) の casks にも含まれているため、初回 switch ではインストール済みとして扱われます。）

```bash
/opt/homebrew/bin/brew install --cask 1password
```

インストールした 1Password を起動してサインインします。

## 6. App Store にサインインする（masApps の前提）

[modules/darwin/homebrew.nix](modules/darwin/homebrew.nix) の `masApps` は `mas` 経由で Mac App Store からインストールするため、**初回の darwin switch より前に** App Store.app を開いて Apple アカウントでサインインしておきます。
サインインしていないと、switch 中の masApps のインストールで失敗します。
（万一サインインせずに switch して masApps が失敗した場合は、App Store にサインインしてから switch を再実行してください。）

> [!NOTE]
> `masApps` に Xcode を含めているため、初回 switch は Xcode のダウンロード分だけ時間がかかります。

## 7. dotfiles を `~/.dotfiles` に clone する

この時点では `~/.ssh` を復元していないため、HTTPS で clone します。

```bash
git clone https://github.com/rkarsnk/dotfiles.git ~/.dotfiles
cd ~/.dotfiles
```

（`~/.ssh` を手順 10 で復元した後、必要なら `git remote set-url origin git@github.com:rkarsnk/dotfiles.git` で SSH に戻します。）

## 8. 初回の darwin switch

初回は `darwin-rebuild` コマンドがまだ存在しないため、`make darwin-switch` は使えません（`darwin-build` ターゲットが `darwin-rebuild build` を呼ぶため）。
`nix run` で nix-darwin を直接実行します。flake の `nix-darwin` input（`nix-darwin-26.05`）と同じブランチを指定します。

```bash
cd ~/.dotfiles
sudo nix run nix-darwin/nix-darwin-26.05#darwin-rebuild -- switch --flake .#MacMiniM4
```

この switch で次が適用されます。

- [modules/darwin/system-shared.nix](modules/darwin/system-shared.nix) のシステム設定（Finder / Dock / フォント / `home-manager` コマンドなどの systemPackages）
- [modules/darwin/homebrew.nix](modules/darwin/homebrew.nix) の taps / brews / casks / masApps

完了後、新しいターミナルを開き、`darwin-rebuild` と `home-manager` が使えることを確認します。2回目以降は Makefile 経由で適用できます。

```bash
make darwin-switch    # darwin-build → sudo darwin-rebuild switch --flake .#$(LocalHostName)
```

## 9. home-manager を適用する

```bash
cd ~/.dotfiles
make home-switch      # home-manager switch -b bak --flake .#rkarsnk@$(LocalHostName)
```

既存のファイルと衝突した場合は `-b bak` により `*.bak` としてバックアップされます。

## 10. `~/.ssh` を Time Machine から復元する

Finder でホームディレクトリを開き、`Cmd + Shift + .` で隠しファイルを表示した状態で Time Machine に入り、`~/.ssh` を復元します。

復元後にパーミッションを整えます。

```bash
chmod 700 ~/.ssh
chmod 600 ~/.ssh/*
chmod 644 ~/.ssh/*.pub 2>/dev/null || true
ssh -T git@github.com   # GitHub への接続確認
```

## 11. 仕上げ

- Safari を開き、masApps でインストールされた「1Password for Safari」拡張を有効化する
- 必要なら dotfiles の remote を SSH に切り替える（手順 7 の注記を参照）
- Karabiner-Elements / macSKK など、権限（アクセシビリティ・入力監視など）の許可を求めるアプリはシステム設定で許可する
- Xcode を初回起動するか `sudo xcodebuild -license accept` でライセンスに同意する
