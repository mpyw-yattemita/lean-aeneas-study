# lean-aeneas-study

Rust で書いた Web アプリのロジックを [Aeneas](https://github.com/AeneasVerif/aeneas) で Lean 4 に変換し、性質を証明する勉強用リポジトリです。

```
rust/src/*.rs ──Charon──▶ .llbc ──Aeneas──▶ lean/WebappLogic.lean ◀── lean/Study/*.lean（手で書く仕様と証明）
                                             （自動生成・編集しない）            │
                                                                                 ▼
                                                                    Lean カーネルが検査
```

## 章

| 章 | Rust | 証明 | 証明すること |
|---|---|---|---|
| 料金計算 | [`pricing.rs`](rust/src/pricing.rs) | [`Pricing.lean`](lean/Study/Pricing.lean) | 割引後の価格は元の価格以下。`price * percent` があふれない条件 |
| 注文ステータス | [`order.rs`](rust/src/order.rs) | [`Order.lean`](lean/Study/Order.lean) | どの遷移もステータスを後戻りさせない。配達済みとキャンセルは終端 |
| 認可 | [`authz.rs`](rust/src/authz.rs) | [`Authz.lean`](lean/Study/Authz.lean) | 削除できるのは「管理者」か「ロックされていない自分の文書を持つメンバー」だけ |
| カート合計 | [`cart.rs`](rust/src/cart.rs) | [`Cart.lean`](lean/Study/Cart.lean) | `while` ループが小計の和を正しく計算する（ループ不変条件） |
| ページング | [`paging.rs`](rust/src/paging.rs) | [`Paging.lean`](lean/Study/Paging.lean) | ページはデータの範囲内に収まり、隣のページと隙間も重なりもない |

おすすめの順番は表の上からです。カート合計だけはループを扱うので、ほかの章より難しくなっています。

## セットアップ

| 道具 | 入れ方 | 用途 |
|---|---|---|
| elan | `brew install elan-init` | Lean のバージョン管理。`lean/lean-toolchain` を読んで自動で切り替える |
| IntelliJ IDEA + [lean4ij](https://github.com/onriv/lean4ij) | Marketplace から入れる | 証明を書く。VS Code なら公式の `lean4` 拡張 |
| rustup | <https://rustup.rs> | 変換し直すときだけ必要。Charon が自分の nightly を自動で入れる |

初回だけ、依存ライブラリ（Aeneas と Mathlib）のビルド済みファイルを取ってきます。

```sh
cd lean
lake exe cache get   # Mathlib
lake build           # Aeneas はビルド済みアーカイブを自動で取得する
```

> [!IMPORTANT]
> エディタでは `lean/` をプロジェクトのルートとして開いてください。
> 証明を書くときは **infoview**（今の証明ゴールと仮定の一覧）を常に表示しておきます。
> `step` を 1 行進めるたびにゴールがどう変わるかを見ながら書きます。

## Rust を変えたとき

```sh
./scripts/extract.sh   # Rust → Lean を生成し直す
cd lean && lake build  # 証明が今のコードでも通るか確かめる
```

`scripts/extract.sh` は、固定したバージョンの Aeneas（Charon 込み）を `.aeneas/` にダウンロードして使います。

> [!TIP]
> Rust を変えて証明が壊れたら、それは「仕様が変わった」という合図です。
> たとえば `order.rs` に `(Shipped, Cancel) => Some(Pending)` を足すと、
> `order.transition.spec` のその 1 ケースだけが証明できなくなります。

## CI

| ジョブ | 確かめること |
|---|---|
| Rust -> Lean is up to date | 生成し直した Lean が、コミット済みの `lean/WebappLogic.lean` と一致する |
| Proofs check | `lake build --wfail` が通る（警告もエラーとして扱う） |
| 同上（`axiom-audit`） | `webapp_logic` の定理が `sorry`・`native_decide`・自作の公理に頼っていない |

## 何が保証されて、何が保証されないか

| 保証される | 保証されない（信頼している） |
|---|---|
| 生成された Lean のコードが仕様を満たす | Charon と Aeneas の変換が Rust の意味を正しく写していること |
| 前提条件の下では panic もオーバーフローも起きない | 標準ライブラリ（`Vec` など）の Lean 側のモデルが正しいこと |
| | 仕様そのものが、あなたの意図を正しく書けていること |

> [!NOTE]
> Aeneas は整数のオーバーフローを、release ビルドでも「失敗」として扱います。
> Rust 側も同じ動きにするため、`rust/Cargo.toml` で release でも `overflow-checks = true` にしています。

## 参考

| 資料 | 内容 |
|---|---|
| [Aeneas の公式チュートリアル](https://github.com/AeneasVerif/aeneas/tree/main/tests/lean/Tutorial) | このリポジトリの書き方の手本。`BaseTutorial.lean` から読む |
| [Aeneas の tips 集](https://github.com/AeneasVerif/aeneas/blob/main/documentation/tips-and-tricks.md) | タクティクの選び方と落とし穴 |
| [Functional Programming in Lean](https://lean-lang.org/functional_programming_in_lean/) | `do` 記法とモナド。生成コードを読むのに必要 |
| [Theorem Proving in Lean 4](https://lean-lang.org/theorem_proving_in_lean4/) | タクティクの辞書代わり |
