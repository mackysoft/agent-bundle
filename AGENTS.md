# AgentBundle

日本語で応答する。既存の作業と今回の差分を区別し、ユーザーの変更や手で管理しているスキルを保つ。

## 変更と検証

- スキルの正本は `bundle/skills/<category>/<name>/`。`skill.json` に説明と依存関係、`SKILL.md.template` に本文を置く。判断基準や固有の知見を残し、モデルの思考順や一般的な作業手順を細かく指定しない。利用方法や収録内容の変更は `README.md` に反映する。
- CLI は `src/AgentBundle/` で構成する。生成、導入先の管理、操作結果の JSON は Agent Distribution に委ねる。`artifacts/` は生成物なので編集・コミットしない。
- `bash scripts/verify.sh` で書式、生成、パッケージの実動作、Git 操作を検証する。書式の修正は `dotnet restore AgentBundle.slnx` 後に `bash scripts/code-quality.sh format` を使う。テストは利用者から観測できる結果を確認する。

## リリース

公開を依頼されたときだけ `bundle/bundle.json` の `bundleVersion` を前回公開版から 1 増やし、変更と一緒に PR で確認する。パッケージのバージョンは公開時に指定する。

既定ブランチの `verify` 成功後に `package-publish.yaml` を実行する。`release_tag` は接頭辞のない `X.Y.Z`、`notes` は必要な移行案内。NuGet と GitHub Release のバージョン、配布物、対象コミットを確認する。

グローバルツールを更新したら `agent-bundle --version` と `skills list` で確認する。導入済みスキルの変更は元のホスト・範囲・選択を尊重し、手動管理のファイルと重複させない。
