import 'package:supabase_flutter/supabase_flutter.dart';

/// 認証サービス
class AuthService {
  final SupabaseClient _supabase = Supabase.instance.client;

  /// 現在のユーザーを取得
  User? get currentUser => _supabase.auth.currentUser;

  /// ログイン状態のストリーム
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  /// メールアドレスでサインアップ
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signUp(
      email: email,
      password: password,
    );
  }

  /// メールアドレスでサインイン
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  /// サインアウト
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  /// パスワードリセットメールを送信
  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }
}
