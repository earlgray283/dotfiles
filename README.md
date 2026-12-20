# dotfiles

nix-darwin・Home Manager・miseで管理するmacOS環境（Apple Silicon）。

| 担当 | 対象 | 場所 |
|---|---|---|
| nix-darwin | macOS設定、Homebrew、ホスト全体 | `nix-darwin/` |
| Home Manager | シェル、エディタ、git、AI CLI（Claude Code・OpenCode・Muse Code）の設定 | `home-manager/` |
| mise | 開発用CLIとランタイム | `mise/mise.toml`、`mise/mise.lock` |
| 公式installer | AI CLI（Claude Code・OpenCode・Muse Code・Antigravity）、rustup、mise本体 | `justfile` |

変換・生成ロジックは`lib/`に置く。設計の判断基準、Nixが管理しないもの、AI設定の配布経路は[ARCHITECTURE.md](ARCHITECTURE.md)にまとめている。

## セットアップ

新しいMacでは、次の順に実行する。詳細は[ARCHITECTURE.md](ARCHITECTURE.md#新しいマシンへの導入)。

```sh
xcode-select --install
curl -sSfL https://artifacts.nixos.org/nix-installer | sh -s -- install
sudo nix run nix-darwin/master#darwin-rebuild -- switch --flake .
just switch-home-manager
just bootstrap-mise && just install-mise
just bootstrap-rustup
just install-ai
```

## 日常の操作

```sh
just switch-home-manager     # Home Managerの変更を反映
just switch-darwin-rebuild   # nix-darwinの変更を反映（sudo必須）
just install-mise            # mise.lockのtoolを導入
just upgrade                 # flake input・AI CLI・miseを更新してswitch
just check                   # CIと同じ検証
```

recipeの一覧は`just --list`で見られる。CIも同じrecipeを`nix run .#just`で呼ぶ。

## 編集場所

| 変えたいもの | 編集するファイル |
|---|---|
| macOS設定、Homebrew | `nix-darwin/configuration.nix` |
| シェル、git、エディタなどのユーザー設定 | `home-manager/` |
| AI CLIのmodel・permissions・hooks・plugins・skills・MCP | `home-manager/ai/` |
| 開発用CLIの追加・version | `mise/mise.toml` |

## 注意

- `~/.claude/settings.json`、`~/.config/opencode/opencode.json`は編集可能な実ファイルとして配置される。直接変更した内容は、次のswitchで退避されてNixの宣言へ戻る。残したい変更は`home-manager/ai/`へ書く。
- flakeはgit追跡ファイルだけを評価する。新しいファイルは`git add`してからビルドする。
- Home Manager switchはtoolを導入・更新しない。`just install-*`と`just update-*`を実行する。
