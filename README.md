# Aibin SNS運用管制塔 - デプロイ手順書

外注者・スタッフ全員が**Claudeログイン不要**で使えるWebアプリとして公開する手順です。

---

## ⏱️ 所要時間: 約30分

3つのサービスを使います:
- **Supabase** (データベース、無料)
- **GitHub** (コード保管、無料)
- **Netlify** (Webサイト公開、無料)

---

## 📋 STEP 1: Supabase でデータベース作成（10分）

### 1-1. アカウント作成
1. https://supabase.com にアクセス
2. 右上の「Start your project」をクリック
3. GitHubアカウントでサインアップ（GitHubアカウントがない場合は先にGitHubアカウントを作成）

### 1-2. プロジェクト作成
1. ダッシュボードで「New Project」をクリック
2. 入力内容:
   - **Project name**: `aibin-sns`（任意）
   - **Database password**: 強力なパスワードを設定 → 必ずメモ
   - **Region**: `Northeast Asia (Tokyo)` を選択
   - **Pricing Plan**: Free
3. 「Create new project」をクリック → 1〜2分待つ

### 1-3. テーブル作成
1. 左サイドバーから **「SQL Editor」** を開く
2. 「New query」をクリック
3. このリポジトリの `supabase-setup.sql` の内容を**全部コピペ**
4. 右下の「Run」ボタンをクリック → 「Success. No rows returned」が出ればOK

### 1-4. APIキー取得（後で使うのでメモ）
1. 左サイドバー下の **歯車マーク（Settings）** → **「API」**
2. 以下の2つをコピーしてメモ:
   - **Project URL** (例: `https://xxxxx.supabase.co`)
   - **anon public key** (`eyJhbGc...` で始まる長い文字列)

---

## 📋 STEP 2: GitHub にコードをアップロード（10分）

### 2-1. GitHub アカウント作成（既にある場合はスキップ）
1. https://github.com にアクセスしてサインアップ

### 2-2. 新しいリポジトリ作成
1. 右上「+」 → 「New repository」
2. **Repository name**: `aibin-sns`（任意）
3. **Private** を選択（コードを公開したくない場合）
4. 「Create repository」をクリック

### 2-3. このフォルダをアップロード
**方法A: ブラウザでドラッグ&ドロップ（簡単）**
1. 作成したリポジトリページで「uploading an existing file」リンクをクリック
2. このフォルダ内のファイル全部（`node_modules`は除く）をドラッグ&ドロップ
3. 下の「Commit changes」をクリック

**方法B: コマンドラインでpush（Git使える人向け）**
```bash
cd aibin-sns
git init
git add .
git commit -m "initial"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/aibin-sns.git
git push -u origin main
```

---

## 📋 STEP 3: Netlify でデプロイ（10分）

### 3-1. アカウント作成
1. https://www.netlify.com にアクセス
2. 「Sign up」→ GitHubアカウントで連携

### 3-2. サイト作成
1. ダッシュボードで「Add new site」 → 「Import an existing project」
2. 「Deploy with GitHub」を選択
3. 認証画面が出たら許可
4. 先ほど作成した `aibin-sns` リポジトリを選択

### 3-3. ビルド設定（自動で入っていればそのまま）
- **Build command**: `npm run build`
- **Publish directory**: `dist`

### 3-4. 環境変数の設定（重要！）
1. 「Show advanced」をクリック
2. 「New variable」を2回クリックして以下を追加:
   - `VITE_SUPABASE_URL` = STEP 1-4でメモした Project URL
   - `VITE_SUPABASE_ANON_KEY` = STEP 1-4でメモした anon public key

### 3-5. デプロイ実行
1. 「Deploy site」をクリック
2. 1〜3分待つ → ビルド完了
3. 上部に表示されるURL（例: `https://random-name.netlify.app`）が公開URLです！

### 3-6. URLをカスタマイズ（任意）
1. 「Site configuration」→ 「Change site name」
2. `aibin-sns` のような分かりやすい名前に変更可能
3. → URLが `https://aibin-sns.netlify.app` のようになります

---

## ✅ 公開後の使い方

### オーナー（梅中さん）
1. 公開URL（例: `https://aibin-sns.netlify.app`）にアクセス
2. 右上🔒「ロック中」→ デフォルトPIN `0000` で解除
3. 鍵アイコン🔑から **必ずPINを変更**（重要）
4. 外注者管理タブで担当者を登録、専用URLを取得

### スタッフ
- 公開URLそのままアクセス → 閲覧モード（売上・外注費は非表示）

### 外注者
- 個別の専用URL（`#c=コード` 付き）にアクセス → 自動ログイン → 担当店舗の投稿だけ見える

---

## 🔄 コードを更新したい時

1. ローカルでファイルを編集
2. GitHubにpush（または「Add file」→「Upload files」で上書きアップロード）
3. → Netlifyが自動的に再ビルド・再公開（1〜3分）

---

## 🆘 トラブルシューティング

| 症状 | 対処 |
|-|-|
| ビルドが失敗する | Netlifyのデプロイログを確認、`package.json`が正しいか確認 |
| データが保存されない | Netlifyの環境変数（VITE_SUPABASE_URL, VITE_SUPABASE_ANON_KEY）が正しいか確認 |
| 「Failed to fetch」エラー | SupabaseのRLSポリシーが正しく設定されているか、SQLを再実行 |
| PINを忘れた | Supabaseダッシュボード > Table Editor > kv_shared テーブルから `aibin_sns_owner_pin_v1` の行を削除 → デフォルトの `0000` に戻る |
| 外注者リンクが効かない | URLの末尾の `#c=コード` が抜けてないか確認 |

---

## 💰 コスト

完全無料の範囲:
- **Supabase Free**: データベース500MB、月50,000リクエスト → 30店舗の運用なら余裕
- **Netlify Free**: 月100GB帯域、ビルド300分 → 数十人のアクセスなら余裕
- **GitHub Free**: プライベートリポジトリ無制限

将来スケールした時に有料化を検討すれば十分です。

---

## 📞 困ったら

ClaudeチャットでスクショとエラーメッセージをURL付きで送ってください。
