import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/generated_media.dart';
import '../models/comment.dart';
import '../models/filter.dart';
import '../models/user_profile.dart';

class GeneratedMediaRepository {
  final SupabaseClient _supabase;

  GeneratedMediaRepository(this._supabase);

  // Get feed (all public generated media)
  Future<List<GeneratedMedia>> getFeed({
    int limit = 20,
    int offset = 0,
  }) async {
    final response = await _supabase
        .from('generated_media')
        .select()
        .eq('is_public', true)
        .eq('status', 'completed')
        .order('created_at', ascending: false)
        .range(offset, offset + limit - 1);

    return (response as List)
        .map((json) => GeneratedMedia.fromJson(json))
        .toList();
  }

  // Get user's generated media
  Future<List<GeneratedMedia>> getUserMedia(String userId) async {
    final response = await _supabase
        .from('generated_media')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => GeneratedMedia.fromJson(json))
        .toList();
  }

  // Get single generated media with nested data
  Future<GeneratedMedia?> getMediaById(String id) async {
    final response = await _supabase
        .from('generated_media')
        .select('''
          *,
          filters(*),
          user:profiles!generated_media_user_id_profiles_fkey(*)
        ''')
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return _parseGeneratedMediaWithRelations(response);
  }

  // Create generated media record
  Future<GeneratedMedia> createMedia({
    required String sourceMediaId,
    String? filterId,
    String? customPrompt,
    required String resultStoragePath,
    required String resultType,
    required String aiProvider,
    required String aiModel,
    String? thumbnailPath,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final data = {
      'user_id': user.id,
      'source_media_id': sourceMediaId,
      if (filterId != null) 'filter_id': filterId,
      if (customPrompt != null) 'custom_prompt': customPrompt,
      'result_storage_path': resultStoragePath,
      'result_type': resultType,
      'ai_provider': aiProvider,
      'ai_model': aiModel,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
      'status': 'pending',
    };

    final response =
        await _supabase.from('generated_media').insert(data).select().single();

    return GeneratedMedia.fromJson(response);
  }

  // Update media status
  Future<void> updateMediaStatus({
    required String id,
    required String status,
    String? errorMessage,
    int? generationTime,
    Map<String, dynamic>? aiMetadata,
  }) async {
    final updates = {
      'status': status,
      if (errorMessage != null) 'error_message': errorMessage,
      if (generationTime != null) 'generation_time': generationTime,
      if (aiMetadata != null) 'ai_metadata': aiMetadata,
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabase.from('generated_media').update(updates).eq('id', id);
  }

  // Like media
  Future<void> likeMedia(String mediaId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _supabase.from('likes').insert({
      'user_id': user.id,
      'generated_media_id': mediaId,
    });
  }

  // Unlike media
  Future<void> unlikeMedia(String mediaId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _supabase
        .from('likes')
        .delete()
        .eq('user_id', user.id)
        .eq('generated_media_id', mediaId);
  }

  // Like/Unlike media (toggle)
  Future<void> toggleLike(String mediaId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Check if already liked
    final existing = await _supabase
        .from('likes')
        .select()
        .eq('user_id', user.id)
        .eq('generated_media_id', mediaId)
        .maybeSingle();

    if (existing != null) {
      // Unlike
      await unlikeMedia(mediaId);
    } else {
      // Like
      await likeMedia(mediaId);
    }
  }

  // Check if user has liked
  Future<bool> hasLiked(String mediaId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;

    final response = await _supabase
        .from('likes')
        .select()
        .eq('user_id', user.id)
        .eq('generated_media_id', mediaId)
        .maybeSingle();

    return response != null;
  }

  // Get comments for media with user data
  Future<List<Comment>> getComments(String mediaId) async {
    final response = await _supabase
        .from('comments')
        .select('*, user:profiles!comments_user_id_profiles_fkey(*)')
        .eq('generated_media_id', mediaId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => _parseCommentWithUser(json))
        .toList();
  }

  // Helper to parse GeneratedMedia with relations
  GeneratedMedia _parseGeneratedMediaWithRelations(Map<String, dynamic> json) {
    Filter? filter;
    if (json['filters'] != null) {
      filter = Filter.fromJson(json['filters']);
    }

    UserProfile? creator;
    if (json['user'] != null) {
      creator = UserProfile.fromJson(json['user']);
    }

    // Remove nested objects before parsing
    final mediaJson = Map<String, dynamic>.from(json);
    mediaJson.remove('filters');
    mediaJson.remove('user');

    final media = GeneratedMedia.fromJson(mediaJson);

    // Create new instance with nested objects
    return GeneratedMedia(
      id: media.id,
      userId: media.userId,
      sourceMediaId: media.sourceMediaId,
      filterId: media.filterId,
      customPrompt: media.customPrompt,
      resultStoragePath: media.resultStoragePath,
      resultType: media.resultType,
      thumbnailPath: media.thumbnailPath,
      duration: media.duration,
      width: media.width,
      height: media.height,
      aiProvider: media.aiProvider,
      aiModel: media.aiModel,
      generationTime: media.generationTime,
      aiMetadata: media.aiMetadata,
      status: media.status,
      errorMessage: media.errorMessage,
      likeCount: media.likeCount,
      commentCount: media.commentCount,
      remixCount: media.remixCount,
      viewCount: media.viewCount,
      isPublic: media.isPublic,
      createdAt: media.createdAt,
      updatedAt: media.updatedAt,
      filter: filter,
      creator: creator,
    );
  }

  // Helper to parse Comment with user
  Comment _parseCommentWithUser(Map<String, dynamic> json) {
    final userJson = json['user'] as Map<String, dynamic>;
    final user = UserProfile.fromJson(userJson);

    // Remove nested object before parsing
    final commentJson = Map<String, dynamic>.from(json);
    commentJson.remove('user');

    final comment = Comment.fromJson(commentJson);

    // Create new instance with user
    return Comment(
      id: comment.id,
      userId: comment.userId,
      generatedMediaId: comment.generatedMediaId,
      content: comment.content,
      createdAt: comment.createdAt,
      updatedAt: comment.updatedAt,
      user: user,
    );
  }

  // Add comment
  Future<Comment> addComment(String mediaId, String content) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final response = await _supabase.from('comments').insert({
      'user_id': user.id,
      'generated_media_id': mediaId,
      'content': content,
    }).select().single();

    return Comment.fromJson(response);
  }

  // Delete comment
  Future<void> deleteComment(String commentId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _supabase
        .from('comments')
        .delete()
        .eq('id', commentId)
        .eq('user_id', user.id);
  }

  // Increment view count
  Future<void> incrementViewCount(String mediaId) async {
    await _supabase.rpc('increment_view_count', params: {
      'media_id': mediaId,
    });
  }

  // Delete media
  Future<void> deleteMedia(String id) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _supabase
        .from('generated_media')
        .delete()
        .eq('id', id)
        .eq('user_id', user.id);
  }
}
