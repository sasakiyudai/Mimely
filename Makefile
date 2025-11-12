.PHONY: help setup clean supabase-start supabase-stop supabase-reset supabase-status flutter-get flutter-gen flutter-clean ios android ios-release android-release dev dev-stop dev-logs devices doctor upgrade open-studio logs-db logs-api logs-studio logs-functions ps-supabase functions-serve functions-deploy

# デフォルトターゲット
help: ## ヘルプを表示
	@echo "Mimely - 利用可能なコマンド:"
	@echo ""
	@grep -E '^[a-zA-Z_-]+:.*?## .*$$' $(MAKEFILE_LIST) | awk 'BEGIN {FS = ":.*?## "}; {printf "  \033[36m%-25s\033[0m %s\n", $$1, $$2}'
	@echo ""
	@echo "クイックスタート:"
	@echo "  1. make setup             # 初回セットアップ"
	@echo "  2. make dev               # 開発環境起動"
	@echo "  3. make ios               # iOSアプリ起動"
	@echo ""
	@echo "ログ表示:"
	@echo "  make dev-logs             # 全ログ表示（Supabase）"
	@echo "  make logs-functions       # Edge Functionsログ"
	@echo "  make logs-db              # データベースログ"
	@echo "  make logs-api             # APIログ"
	@echo "  make logs-studio          # Studioログ"
	@echo ""
	@echo "Edge Functions:"
	@echo "  make functions-serve      # Edge Functionsをローカル実行"
	@echo "  make functions-deploy     # Edge Functionsをデプロイ"

# ============================================================
# セットアップ
# ============================================================

setup: ## 初回セットアップ（依存関係 + Supabase起動）
	@echo "📦 依存関係をインストール中..."
	flutter pub get
	@echo "🚀 Supabaseを起動中..."
	supabase start
	@echo "✅ セットアップ完了！"
	@echo ""
	@echo "次のステップ:"
	@echo "  make ios     # iOSアプリを起動"
	@echo "  make android # Androidアプリを起動"

clean: ## キャッシュとビルドファイルをクリーン
	@echo "🧹 クリーン中..."
	flutter clean
	flutter pub get
	@echo "✅ クリーン完了！"

# ============================================================
# Supabase関連
# ============================================================

supabase-start: ## Supabaseローカル環境を起動
	@echo "🚀 Supabaseを起動中..."
	supabase start
	@echo "✅ Supabase起動完了！"
	@echo ""
	@echo "📊 ダッシュボード: http://localhost:54323"
	@echo "🗄️  Database URL: postgresql://postgres:postgres@127.0.0.1:54322/postgres"
	@echo "📡 API URL: http://localhost:54321"

supabase-stop: ## Supabaseローカル環境を停止
	@echo "⏹️  Supabaseを停止中..."
	supabase stop
	@echo "✅ Supabase停止完了！"

supabase-reset: ## Supabaseローカル環境をリセット（全スキーマ再適用）
	@echo "🔄 Supabaseをリセット中..."
	supabase db reset
	@echo "✅ Supabaseリセット完了！"

supabase-status: ## Supabaseローカル環境のステータスを確認
	@echo "📊 Supabase ステータス:"
	@supabase status

# ============================================================
# Flutter関連
# ============================================================

flutter-get: ## 依存関係を取得
	@echo "📦 依存関係を取得中..."
	flutter pub get
	@echo "✅ 完了！"

flutter-gen: ## コード生成（Freezed等）
	@echo "⚙️  コード生成中..."
	flutter pub run build_runner build --delete-conflicting-outputs
	@echo "✅ コード生成完了！"

flutter-gen-watch: ## コード生成（ウォッチモード）
	@echo "👀 ウォッチモードでコード生成中..."
	@echo "ファイル変更時に自動生成されます"
	flutter pub run build_runner watch --delete-conflicting-outputs

flutter-clean: ## Flutterビルドキャッシュをクリーン
	@echo "🧹 Flutterをクリーン中..."
	flutter clean
	@echo "✅ クリーン完了！"

flutter-analyze: ## Dart/Flutter静的解析
	@echo "🔍 静的解析中..."
	flutter analyze
	@echo "✅ 解析完了！"

# ============================================================
# アプリ起動
# ============================================================

ios: ## iOSシミュレーターでアプリを起動
	@echo "📱 iOSアプリを起動中..."
	@DEVICE=$$(flutter devices | grep -i "ios\|iphone\|ipad" | head -1 | cut -d '•' -f 2 | xargs); \
	if [ -z "$$DEVICE" ]; then \
		echo "❌ iOSデバイスが見つかりません"; \
		echo ""; \
		echo "利用可能なデバイス:"; \
		flutter devices; \
		echo ""; \
		echo "💡 Xcodeでシミュレーターを起動するか、実機を接続してください"; \
		exit 1; \
	fi; \
	echo "使用デバイス: $$DEVICE"; \
	flutter run -d "$$DEVICE"

android: ## Androidエミュレーターでアプリを起動
	@echo "🤖 Androidアプリを起動中..."
	@DEVICE=$$(flutter devices | grep -i "android" | grep -v "web" | head -1 | cut -d '•' -f 2 | xargs); \
	if [ -z "$$DEVICE" ]; then \
		echo "❌ Androidデバイスが見つかりません"; \
		echo ""; \
		echo "利用可能なデバイス:"; \
		flutter devices; \
		echo ""; \
		echo "💡 Android Studioでエミュレーターを起動するか、USBデバッグを有効にして実機を接続してください"; \
		exit 1; \
	fi; \
	echo "使用デバイス: $$DEVICE"; \
	flutter run -d "$$DEVICE"

ios-release: ## iOSを実機でReleaseモード実行
	@echo "📱 iOSをReleaseモードで実機実行中..."
	@echo ""
	@DEVICE=$$(flutter devices | grep -E "iPhone|iPad" | grep -v "Simulator" | head -1 | cut -d '•' -f 2 | xargs); \
	if [ -z "$$DEVICE" ]; then \
		echo "❌ 実機デバイスが見つかりません"; \
		echo ""; \
		echo "利用可能なデバイス:"; \
		flutter devices; \
		exit 1; \
	fi; \
	echo "使用デバイス: $$DEVICE"; \
	echo ""; \
	flutter run --release -d "$$DEVICE"

android-release: ## Androidを実機でReleaseモード実行
	@echo "🤖 AndroidをReleaseモードで実機実行中..."
	@echo ""
	@DEVICE=$$(flutter devices | grep -i "android" | grep -v "web" | head -1 | cut -d '•' -f 2 | xargs); \
	if [ -z "$$DEVICE" ]; then \
		echo "❌ Androidデバイスが見つかりません"; \
		echo ""; \
		echo "利用可能なデバイス:"; \
		flutter devices; \
		echo ""; \
		echo "💡 Androidデバイスを接続してUSBデバッグを有効にしてください"; \
		exit 1; \
	fi; \
	echo "使用デバイス: $$DEVICE"; \
	echo ""; \
	flutter run --release -d "$$DEVICE"

# ============================================================
# 開発環境
# ============================================================

dev: ## 開発環境を起動（Supabase + Edge Functions）
	@echo "🚀 開発環境を起動中..."
	@echo ""
	@echo "1️⃣  Supabaseを起動..."
	@$(MAKE) supabase-start
	@echo ""
	@echo "2️⃣  Edge Functionsを起動..."
	@echo "   バックグラウンドで実行中..."
	@nohup supabase functions serve > /tmp/supabase-functions.log 2>&1 & echo $$! > /tmp/supabase-functions.pid
	@sleep 2
	@if ps -p $$(cat /tmp/supabase-functions.pid 2>/dev/null) > /dev/null 2>&1; then \
		echo "   ✅ Edge Functions起動完了"; \
	else \
		echo "   ⚠️  Edge Functions起動に失敗しました"; \
		echo "   ログ: tail -f /tmp/supabase-functions.log"; \
	fi
	@echo ""
	@echo "🎉 開発環境起動完了！"
	@echo ""
	@echo "📊 利用可能なサービス:"
	@echo "  • Supabase Studio:    http://localhost:54323"
	@echo "  • Database:           postgresql://postgres:postgres@127.0.0.1:54322/postgres"
	@echo "  • API URL:            http://localhost:54321"
	@echo "  • Edge Functions:     http://localhost:54321/functions/v1"
	@echo ""
	@echo "📝 ログ確認:"
	@echo "  make logs-functions   # Edge Functionsのログ"
	@echo "  make dev-logs         # 全ログ"
	@echo ""
	@echo "📱 次のステップ:"
	@echo "  make ios              # iOSアプリを起動"
	@echo "  make android          # Androidアプリを起動"
	@echo ""
	@echo "⏹️  停止:"
	@echo "  make dev-stop"

dev-stop: ## 開発環境を停止
	@echo "⏹️  開発環境を停止中..."
	@echo "🔧 Edge Functionsを停止中..."
	@if [ -f /tmp/supabase-functions.pid ]; then \
		PID=$$(cat /tmp/supabase-functions.pid); \
		if ps -p $$PID > /dev/null 2>&1; then \
			kill $$PID 2>/dev/null || true; \
			echo "   ✅ Edge Functions停止完了"; \
		fi; \
		rm -f /tmp/supabase-functions.pid; \
	fi
	@echo "🗄️  Supabaseを停止中..."
	@$(MAKE) supabase-stop
	@echo "✅ すべて停止しました"

dev-status: ## 開発環境のステータスを確認
	@echo "📊 開発環境ステータス:"
	@echo ""
	@echo "🗄️  Supabase:"
	@if docker ps --filter "name=supabase" --format "{{.Names}}" | grep -q "supabase"; then \
		echo "  ✅ 起動中"; \
		supabase status 2>/dev/null || true; \
	else \
		echo "  ❌ 停止中"; \
	fi
	@echo ""
	@echo "🔧 Edge Functions:"
	@if [ -f /tmp/supabase-functions.pid ] && ps -p $$(cat /tmp/supabase-functions.pid) > /dev/null 2>&1; then \
		echo "  ✅ 起動中 (PID: $$(cat /tmp/supabase-functions.pid))"; \
	else \
		echo "  ❌ 停止中"; \
	fi

dev-logs: ## 開発環境のログをリアルタイム表示（Supabase）
	@echo "📊 開発環境のすべてのログを表示中..."
	@echo "Ctrl+C で終了"
	@echo ""
	@if [ -z "$$(docker ps -q --filter 'name=supabase')" ]; then \
		echo "❌ Supabaseが起動していません。先に 'make dev' を実行してください"; \
		exit 1; \
	fi
	@echo "監視中のサービス:"
	@docker ps --filter "name=supabase" --format "  - {{.Names}}"
	@echo ""
	@docker ps --filter "name=supabase" --format "{{.Names}}" | while read container; do \
		(docker logs -f --tail 5 --timestamps $$container 2>&1 | while read line; do \
			printf "\033[36m[$$container]\033[0m $$line\n"; \
		done) & \
	done; \
	wait

# ============================================================
# テスト
# ============================================================

test: ## 全テストを実行
	@echo "🧪 テストを実行中..."
	flutter test
	@echo "✅ テスト完了！"

test-coverage: ## カバレッジ付きテスト実行
	@echo "📊 カバレッジ付きテスト実行中..."
	flutter test --coverage
	@echo "✅ テスト完了！"
	@echo ""
	@echo "カバレッジレポート: coverage/lcov.info"

# ============================================================
# ビルド
# ============================================================

build-ios: ## iOS向けにビルド（Release）
	@echo "🏗️  iOS Releaseビルド中..."
	flutter build ios --release
	@echo "✅ ビルド完了！"

build-android: ## Android向けにビルド（Release）
	@echo "🏗️  Android Releaseビルド中..."
	flutter build appbundle --release
	@echo "✅ ビルド完了！"

# ============================================================
# データベースユーティリティ
# ============================================================

db-migration-new: ## 新しいマイグレーションを作成
	@if [ -z "$(NAME)" ]; then \
		echo "❌ エラー: NAME を指定してください"; \
		echo "使用例: make db-migration-new NAME=add_user_table"; \
		exit 1; \
	fi
	@echo "📝 マイグレーションを生成中: $(NAME)"
	supabase migration new $(NAME)
	@echo "✅ マイグレーション生成完了！"

db-reset: ## データベースをリセット（全スキーマ再適用）
	@echo "🔄 データベースをリセット中..."
	supabase db reset
	@echo "✅ リセット完了！"

db-shell: ## PostgreSQLシェルを起動
	@echo "🐘 PostgreSQLシェルを起動中..."
	@echo "接続先: postgresql://postgres:postgres@127.0.0.1:54322/postgres"
	@echo ""
	psql postgresql://postgres:postgres@127.0.0.1:54322/postgres

db-dump: ## データベースをダンプ
	@echo "💾 データベースをダンプ中..."
	pg_dump postgresql://postgres:postgres@127.0.0.1:54322/postgres > backup_$$(date +%Y%m%d_%H%M%S).sql
	@echo "✅ ダンプ完了！"

# ============================================================
# Lint & Format
# ============================================================

format: ## Dartコードをフォーマット
	@echo "✨ コードをフォーマット中..."
	dart format lib/
	@echo "✅ フォーマット完了！"

lint: ## Lintチェック
	@echo "🔍 Lintチェック中..."
	flutter analyze
	@echo "✅ Lintチェック完了！"

# ============================================================
# ユーティリティ
# ============================================================

devices: ## 利用可能なデバイスを表示
	@echo "📱 利用可能なデバイス:"
	@flutter devices

doctor: ## Flutter Doctorを実行
	@echo "🩺 Flutter Doctorを実行中..."
	@flutter doctor -v

upgrade: ## Flutterパッケージをアップグレード
	@echo "⬆️  パッケージをアップグレード中..."
	@flutter pub upgrade
	@echo "✅ アップグレード完了！"

open-studio: ## Supabase Studioをブラウザで開く
	@echo "🌐 Supabase Studioを開いています..."
	@URL=$$(supabase status 2>/dev/null | grep "Studio URL" | awk '{print $$NF}'); \
	if [ -z "$$URL" ]; then \
		echo "❌ Supabaseが起動していません。先に 'make supabase-start' を実行してください"; \
		exit 1; \
	fi; \
	open "$$URL"

# ============================================================
# ログ表示（個別サービス）
# ============================================================

logs-db: ## データベースのログを表示
	@echo "📊 データベースログを表示中..."
	@CONTAINER=$$(docker ps --filter "name=supabase" --filter "name=db" --format "{{.Names}}" | head -1); \
	if [ -z "$$CONTAINER" ]; then \
		echo "❌ データベースコンテナが見つかりません"; \
		exit 1; \
	fi; \
	echo "コンテナ: $$CONTAINER"; \
	docker logs $$CONTAINER --tail 100 -f

logs-api: ## Supabase APIのログを表示
	@echo "📊 APIログを表示中..."
	@CONTAINER=$$(docker ps --filter "name=supabase" --filter "name=kong" --format "{{.Names}}" | head -1); \
	if [ -z "$$CONTAINER" ]; then \
		echo "❌ APIコンテナが見つかりません"; \
		exit 1; \
	fi; \
	echo "コンテナ: $$CONTAINER"; \
	docker logs $$CONTAINER --tail 100 -f

logs-studio: ## Supabase Studioのログを表示
	@echo "📊 Studioログを表示中..."
	@CONTAINER=$$(docker ps --filter "name=supabase" --filter "name=studio" --format "{{.Names}}" | head -1); \
	if [ -z "$$CONTAINER" ]; then \
		echo "❌ Studioコンテナが見つかりません"; \
		exit 1; \
	fi; \
	echo "コンテナ: $$CONTAINER"; \
	docker logs $$CONTAINER --tail 100 -f

logs-functions: ## Edge Functionsのログを表示
	@echo "📊 Edge Functionsログを表示中..."
	@if [ -f /tmp/supabase-functions.log ]; then \
		tail -f /tmp/supabase-functions.log; \
	else \
		echo "❌ ログファイルが見つかりません"; \
		echo "先に 'make dev' を実行してください"; \
	fi

ps-supabase: ## Supabaseのプロセス一覧を表示
	@echo "🐳 Supabaseコンテナ一覧:"
	@docker ps --filter "name=supabase" --format "table {{.Names}}\t{{.Status}}\t{{.Ports}}"

# ============================================================
# Edge Functions管理
# ============================================================

functions-serve: ## Edge Functionsをローカルで実行（フォアグラウンド）
	@echo "🔧 Edge Functionsを起動中..."
	@echo "Ctrl+C で停止"
	@echo ""
	supabase functions serve

functions-deploy: ## Edge Functionsをデプロイ
	@echo "🚀 Edge Functionsをデプロイ中..."
	@if [ -z "$$(supabase projects list 2>/dev/null)" ]; then \
		echo "❌ プロジェクトにリンクされていません"; \
		echo "先に 'supabase link' を実行してください"; \
		exit 1; \
	fi
	@echo ""
	@echo "デプロイ可能なFunctions:"
	@ls -1 supabase/functions/ | grep -v "^_" | sed 's/^/  • /'
	@echo ""
	@read -p "デプロイしますか? (y/N): " confirm; \
	if [ "$$confirm" = "y" ] || [ "$$confirm" = "Y" ]; then \
		supabase functions deploy; \
		echo "✅ デプロイ完了！"; \
	else \
		echo "❌ キャンセルしました"; \
	fi
