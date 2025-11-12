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

### 2. Supabaseの設定

1. [Supabase](https://supabase.com/)でアカウントを作成し、新しいプロジェクトを作成
2. プロジェクトの設定（Settings > API）から以下の情報を取得：
   - Project URL
   - Anon Key (public)
3. プロジェクトルートの`.env`ファイルを編集し、取得した情報を設定：

```bash
SUPABASE_URL=https://your-project.supabase.co
SUPABASE_ANON_KEY=your_anon_key_here
```

**注意**: `.env`ファイルは`.gitignore`に含まれており、Gitにコミットされません。チームメンバーは`.env.example`を参考に自分の`.env`ファイルを作成してください。

### 3. アプリケーションの実行

```bash
flutter run
```

## 主な機能

- Supabase認証サービス統合
- 基本的なプロジェクト構造
- Material Design 3対応

## 開発リソース

- [Flutter Documentation](https://docs.flutter.dev/)
- [Supabase Documentation](https://supabase.com/docs)
- [Supabase Flutter Documentation](https://supabase.com/docs/reference/dart/introduction)
