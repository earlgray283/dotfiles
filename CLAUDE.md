# dotfiles

nix-darwin + Home Manager + mise。構成と所有者表は`ARCHITECTURE.md`を参照。

## Commands

- 検証: `just fmt` → `just lint` → `just build-home-manager`
- 単体テストは`tests/<name>-test.sh`。`just test <name>`で実行。`just check`は`home-manager-boundaries`と`mise-config`（miseのinstallが必要）を走らせる。
- 全体: `just check`（CI相当。CIはrecipeを個別に呼ぶ）。`build-darwin`も含む。
- CIの`just`は`nix run .#just`（flake固定のnixpkgs）で動くため、`justfile`の編集はCIに効く。recipe前のコメントは1行にする（`just --list`が最終行だけ表示する）。
- 反映: `just switch-home-manager` / `just switch-all`、macOS側は`just switch-darwin-rebuild`（sudo必須）。更新: `just update` / `just upgrade`（Homebrewはtapを`flake.lock`で固定している。版は`just update-nix`→`just update-brew`で上がり、`switch-darwin-rebuild`は上げない）。AI CLI本体は`just install-ai` / `just update-ai`。
- mise: 編集は`mise/mise.toml`、反映は`just install-mise` / `just update-mise`

## Gotchas

- flakeはgit追跡ファイルしか評価しない。新規ファイルは`git add`してからビルドする（`path:.#`を使うテストは例外）。
- 設定ファイル（`~/.claude/settings.json`、`~/.config/opencode/opencode.json`、`~/.config/muse/settings.json`、`~/.config/karabiner/karabiner.json`）は実ファイル配置。前回配置分とNix生成分のどちらとも違うと、switchはdiffを表示し、実ファイルを`~/.local/state/home-manager/editable-configs/backup/`へ退避して上書きする。残したい変更は退避から正本へ取り込む。`HM_EDITABLE_STRICT=1`なら上書きせず中止する。
- Home Manager switchからtool install・CLI更新は走らない。`just install-*` / `just update-*`を明示的に実行する。
- `mise.lock`は手編集しない。
- 外部Skillはflake inputで固定し`home-manager/ai/extensions.nix`で選択する。改善は`home-manager/ai/skills/`へ同名で置く。Nix storeや`~/.claude/skills`を直接編集しない。
- `home-manager/`には設定値とoption割当だけを置く。変換関数・package・shim・asset生成は`lib/`へ。
- zshの`sed`はGNU sedのaliasなので、`sed -i ''`（macOS流）は失敗する。`sed -i`を使うか、Editツールで編集する。
- mise toolはビルド済みバイナリを配るbackend（`github:`、公式release）を選ぶ。ソースをコンパイルするbackend（vfox-luaなど）とaquaは避ける。
- CLI追加は`mise/mise.toml`が先。Homebrew（`nix-darwin/configuration.nix`）はmiseで扱えないものだけ。Home Manager moduleが本体を要求し、miseに置く必然がないもの（gh、starship、direnv、delta）はnixpkgsの標準packageを使う。
- npm配布のstdio MCPを`home-manager/ai/mcp.nix`へ足すときは、mise配下の`bunx`でバージョンを固定する。外部plugin内の`npx`は互換性を確認できたものだけ変更する。

## Rules

- このリポジトリは**PUBLIC**。secret・token・個人情報・他者の私的内容をコミット・コメント・出力に含めない。
- commit prefixは`<tool>:`（`ai:`、`mise:`、`opencode:`）。汎用のNix変更は`nix:`、文書のみは`docs:`。
- 設定変更は`just switch-home-manager`、CLI追加は`just install-mise`まで実行して反映する。`sudo`を伴う操作と`update*`は User が明示したときだけ。
- 作業開始時に`git status`で未コミット差分を確認し、既存の変更を巻き込まない。commit・pushは依頼されたときだけ行う。
- 使われていないSkill・Plugin・MCPは外す提案をしてよい。削除は User の確認後に行う。
