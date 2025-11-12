import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:google_sign_in/google_sign_in.dart';
import 'package:flutter_dotenv/flutter_dotenv.dart';
import '../models/user_profile.dart';

class AuthRepository {
  final SupabaseClient _supabase;

  AuthRepository(this._supabase);

  // Get current user
  User? get currentUser => _supabase.auth.currentUser;

  // Auth state stream
  Stream<AuthState> get authStateChanges => _supabase.auth.onAuthStateChange;

  // Sign up with email
  Future<AuthResponse> signUpWithEmail({
    required String email,
    required String password,
    String? username,
    String? fullName,
  }) async {
    final response = await _supabase.auth.signUp(
      email: email,
      password: password,
      data: {
        if (username != null) 'username': username,
        if (fullName != null) 'full_name': fullName,
      },
    );
    return response;
  }

  // Sign in with email
  Future<AuthResponse> signInWithEmail({
    required String email,
    required String password,
  }) async {
    return await _supabase.auth.signInWithPassword(
      email: email,
      password: password,
    );
  }

  // Sign in with Google (Native)
  Future<AuthResponse> signInWithGoogle() async {
    // Get client IDs from environment
    final webClientId = dotenv.env['GOOGLE_WEB_CLIENT_ID'];
    final iosClientId = dotenv.env['GOOGLE_IOS_CLIENT_ID'];

    if (webClientId == null) {
      throw AuthException('Google Web Client ID not configured');
    }

    // Initialize Google Sign In
    final googleSignIn = GoogleSignIn(
      serverClientId: webClientId,
      clientId: iosClientId, // iOS only
      scopes: ['email', 'profile'],
    );

    try {
      // Attempt lightweight authentication first (iOS)
      GoogleSignInAccount? googleUser;
      try {
        googleUser = await googleSignIn.signInSilently();
      } catch (e) {
        // If silent sign-in fails, use interactive sign-in
        googleUser = null;
      }

      // If no user from silent sign-in, show Google sign-in UI
      if (googleUser == null) {
        googleUser = await googleSignIn.signIn();
      }

      if (googleUser == null) {
        throw AuthException('Google sign-in was cancelled');
      }

      // Get authentication details
      final googleAuth = await googleUser.authentication;
      final idToken = googleAuth.idToken;
      final accessToken = googleAuth.accessToken;

      if (idToken == null) {
        throw AuthException('No ID Token found');
      }

      // Sign in to Supabase with Google credentials
      final response = await _supabase.auth.signInWithIdToken(
        provider: OAuthProvider.google,
        idToken: idToken,
        accessToken: accessToken,
      );

      return response;
    } catch (e) {
      // Sign out from Google on error
      await googleSignIn.signOut();
      rethrow;
    }
  }

  // Sign in with Apple
  Future<bool> signInWithApple() async {
    return await _supabase.auth.signInWithOAuth(
      OAuthProvider.apple,
      redirectTo: 'mimely://login-callback',
    );
  }

  // Sign out
  Future<void> signOut() async {
    await _supabase.auth.signOut();
  }

  // Reset password
  Future<void> resetPassword(String email) async {
    await _supabase.auth.resetPasswordForEmail(email);
  }

  // Get current user profile
  Future<UserProfile?> getCurrentUserProfile() async {
    final user = currentUser;
    if (user == null) return null;

    final response = await _supabase
        .from('profiles')
        .select()
        .eq('id', user.id)
        .maybeSingle();

    if (response == null) return null;
    return UserProfile.fromJson(response);
  }

  // Update user profile
  Future<void> updateProfile({
    String? username,
    String? displayName,
    String? bio,
    String? avatarUrl,
  }) async {
    final user = currentUser;
    if (user == null) throw Exception('User not authenticated');

    final updates = {
      if (username != null) 'username': username,
      if (displayName != null) 'display_name': displayName,
      if (bio != null) 'bio': bio,
      if (avatarUrl != null) 'avatar_url': avatarUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabase.from('profiles').update(updates).eq('id', user.id);
  }

  // Follow a user
  Future<void> followUser(String targetUserId) async {
    final user = currentUser;
    if (user == null) throw Exception('User not authenticated');

    if (user.id == targetUserId) {
      throw Exception('Cannot follow yourself');
    }

    await _supabase.from('follows').insert({
      'follower_id': user.id,
      'following_id': targetUserId,
    });
  }

  // Unfollow a user
  Future<void> unfollowUser(String targetUserId) async {
    final user = currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _supabase
        .from('follows')
        .delete()
        .eq('follower_id', user.id)
        .eq('following_id', targetUserId);
  }

  // Check if current user is following target user
  Future<bool> isFollowing(String targetUserId) async {
    final user = currentUser;
    if (user == null) return false;

    final response = await _supabase
        .from('follows')
        .select()
        .eq('follower_id', user.id)
        .eq('following_id', targetUserId)
        .maybeSingle();

    return response != null;
  }

  // Get user profile by ID
  Future<UserProfile?> getUserProfile(String userId) async {
    final response = await _supabase
        .from('profiles')
        .select()
        .eq('id', userId)
        .maybeSingle();

    if (response == null) return null;
    return UserProfile.fromJson(response);
  }

  // Get user profile by username
  Future<UserProfile?> getUserProfileByUsername(String username) async {
    final response = await _supabase
        .from('profiles')
        .select()
        .eq('username', username)
        .maybeSingle();

    if (response == null) return null;
    return UserProfile.fromJson(response);
  }

  // Get followers list
  Future<List<UserProfile>> getFollowers(String userId) async {
    final response = await _supabase
        .from('follows')
        .select('follower:profiles!follower_id(*)')
        .eq('following_id', userId);

    return (response as List)
        .map((item) => UserProfile.fromJson(item['follower']))
        .toList();
  }

  // Get following list
  Future<List<UserProfile>> getFollowing(String userId) async {
    final response = await _supabase
        .from('follows')
        .select('following:profiles!following_id(*)')
        .eq('follower_id', userId);

    return (response as List)
        .map((item) => UserProfile.fromJson(item['following']))
        .toList();
  }
}
