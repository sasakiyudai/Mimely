# Mimely

FlutterとSupabaseを使用したモバイルアプリケーション

## プロジェクト構成

```
lib/
├── models/         # データモデル
├── screens/        # 画面
├── services/       # ビジネスロジック・API呼び出し
├── widgets/        # 共通ウィジェット
├── utils/          # ユーティリティ関数
├── main.dart       # アプリケーションのエントリーポイント
└── supabase_config.dart  # Supabase設定
```

## セットアップ

### 1. 依存関係のインストール

```bash
flutter pub get
```

### 2. Supabaseのセットアップ

#### オプションA: ローカル開発環境（推奨）

1. Supabase CLIがインストールされていることを確認：
   ```bash
   brew install supabase/tap/supabase
   ```

2. ローカルSupabaseを起動：
   ```bash
   supabase start
   ```

3. `.env`ファイルはすでにローカル設定済みです：
   ```bash
   SUPABASE_URL=http://127.0.0.1:54321
   SUPABASE_ANON_KEY=eyJhbGciOiJIUzI1NiIsInR5cCI6IkpXVCJ9...
   ```

4. Supabase Studioにアクセス：
   - URL: http://127.0.0.1:54323
   - データベースの確認やテーブルの閲覧ができます

#### オプションB: 本番環境のSupabase

1. [Supabase](https://supabase.com/)でアカウントを作成し、新しいプロジェクトを作成
2. プロジェクトの設定（Settings > API）から以下の情報を取得：
   - Project URL
   - Anon Key (public)
3. `.env`ファイルの本番環境セクションをコメント解除して編集：
   ```bash
   SUPABASE_URL=https://your-project.supabase.co
   SUPABASE_ANON_KEY=your_anon_key_here
   ```

**注意**: `.env`ファイルは`.gitignore`に含まれており、Gitにコミットされません。

### 3. データベーススキーマ

プロジェクトには以下のテーブルが含まれています：

- **profiles**: ユーザープロファイル情報
  - 認証時に自動的に作成されます
  - Row Level Security (RLS) が有効
  - ユーザーは自分のプロファイルのみ編集可能

マイグレーションファイル: `supabase/migrations/20251112092646_initial_schema.sql`

### 4. アプリケーションの実行

```bash
flutter run
```

### Supabase管理コマンド

```bash
# ローカルSupabaseを起動
supabase start

# ローカルSupabaseを停止
supabase stop

# データベースのステータス確認
supabase status

# 新しいマイグレーションを作成
supabase migration new <migration_name>

# データベースをリセット（全データ削除）
supabase db reset
```

## 主な機能

- Supabase認証サービス統合
- 基本的なプロジェクト構造
- Material Design 3対応

## 開発リソース

- [Flutter Documentation](https://docs.flutter.dev/)
- [Supabase Documentation](https://supabase.com/docs)
- [Supabase Flutter Documentation](https://supabase.com/docs/reference/dart/introduction)
