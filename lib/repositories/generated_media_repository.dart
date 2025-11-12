import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/generated_media.dart';
import '../models/comment.dart';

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

  // Get single generated media
  Future<GeneratedMedia?> getMediaById(String id) async {
    final response =
        await _supabase.from('generated_media').select().eq('id', id).maybeSingle();

    if (response == null) return null;
    return GeneratedMedia.fromJson(response);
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

  // Like/Unlike media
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
      await _supabase
          .from('likes')
          .delete()
          .eq('user_id', user.id)
          .eq('generated_media_id', mediaId);
    } else {
      // Like
      await _supabase.from('likes').insert({
        'user_id': user.id,
        'generated_media_id': mediaId,
      });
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

  // Get comments for media
  Future<List<Comment>> getComments(String mediaId) async {
    final response = await _supabase
        .from('comments')
        .select()
        .eq('generated_media_id', mediaId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Comment.fromJson(json)).toList();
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
