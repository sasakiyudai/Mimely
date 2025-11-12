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

## クイックスタート（Makefile使用）

このプロジェクトにはMakefileが含まれており、開発を簡単に始められます。

```bash
# 初回セットアップ（依存関係 + Supabase起動）
make setup

# 開発環境起動
make dev

# iOSアプリ起動
make ios

# Androidアプリ起動
make android

# ヘルプ表示（全コマンド一覧）
make help
```

## セットアップ（手動）

### 1. 依存関係のインストール

```bash
flutter pub get
# または
make flutter-get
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

## Makefileコマンド一覧

### 開発環境管理

| コマンド | 説明 |
|---------|------|
| `make setup` | 初回セットアップ（依存関係 + Supabase起動） |
| `make dev` | 開発環境起動（Supabase） |
| `make dev-stop` | 開発環境停止 |
| `make dev-status` | 開発環境のステータス確認 |
| `make clean` | キャッシュとビルドファイルをクリーン |

### Supabase管理

| コマンド | 説明 |
|---------|------|
| `make supabase-start` | Supabaseローカル環境を起動 |
| `make supabase-stop` | Supabaseローカル環境を停止 |
| `make supabase-reset` | Supabaseをリセット（全スキーマ再適用） |
| `make supabase-status` | Supabaseステータス確認 |
| `make open-studio` | Supabase StudioをブラウザでOpen |

### Flutter開発

| コマンド | 説明 |
|---------|------|
| `make flutter-get` | 依存関係を取得 |
| `make flutter-clean` | Flutterビルドキャッシュをクリーン |
| `make flutter-analyze` | 静的解析 |
| `make format` | コードフォーマット |
| `make test` | テスト実行 |

### アプリ起動

| コマンド | 説明 |
|---------|------|
| `make ios` | iOSシミュレーターでアプリ起動 |
| `make android` | Androidエミュレーターでアプリ起動 |
| `make ios-release` | iOS実機でReleaseモード実行 |
| `make android-release` | Android実機でReleaseモード実行 |

### データベース管理

| コマンド | 説明 |
|---------|------|
| `make db-migration-new NAME=xxx` | 新しいマイグレーションを作成 |
| `make db-reset` | データベースリセット |
| `make db-shell` | PostgreSQLシェルを起動 |
| `make db-dump` | データベースをダンプ |

### ログ確認

| コマンド | 説明 |
|---------|------|
| `make dev-logs` | 全ログをリアルタイム表示 |
| `make logs-db` | データベースログ |
| `make logs-api` | APIログ |
| `make logs-studio` | Studioログ |
| `make ps-supabase` | Supabaseコンテナ一覧 |

### ユーティリティ

| コマンド | 説明 |
|---------|------|
| `make devices` | 利用可能なデバイス一覧 |
| `make doctor` | Flutter Doctorを実行 |
| `make upgrade` | パッケージをアップグレード |
| `make help` | 全コマンドのヘルプを表示 |

## 主な機能

- Supabase認証サービス統合
- 基本的なプロジェクト構造
- Material Design 3対応

## 開発リソース

- [Flutter Documentation](https://docs.flutter.dev/)
- [Supabase Documentation](https://supabase.com/docs)
- [Supabase Flutter Documentation](https://supabase.com/docs/reference/dart/introduction)
