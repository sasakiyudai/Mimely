import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/filter.dart';

class FilterRepository {
  final SupabaseClient _supabase;

  FilterRepository(this._supabase);

  // Get trending filters
  Future<List<Filter>> getTrendingFilters({int limit = 20}) async {
    final response = await _supabase
        .from('filters')
        .select()
        .eq('is_public', true)
        .order('trend_score', ascending: false)
        .limit(limit);

    return (response as List).map((json) => Filter.fromJson(json)).toList();
  }

  // Get filters by category
  Future<List<Filter>> getFiltersByCategory(String category) async {
    final response = await _supabase
        .from('filters')
        .select()
        .eq('is_public', true)
        .eq('category', category)
        .order('trend_score', ascending: false);

    return (response as List).map((json) => Filter.fromJson(json)).toList();
  }

  // Get user's filters
  Future<List<Filter>> getUserFilters(String userId) async {
    final response = await _supabase
        .from('filters')
        .select()
        .eq('creator_id', userId)
        .order('created_at', ascending: false);

    return (response as List).map((json) => Filter.fromJson(json)).toList();
  }

  // Get filter by ID
  Future<Filter?> getFilterById(String id) async {
    final response =
        await _supabase.from('filters').select().eq('id', id).maybeSingle();

    if (response == null) return null;
    return Filter.fromJson(response);
  }

  // Create filter
  Future<Filter> createFilter({
    required String name,
    String? description,
    required String promptTemplate,
    String? category,
    required String aiProvider,
    required String aiModel,
    Map<String, dynamic>? settings,
    String? thumbnailUrl,
    bool isPublic = true,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final data = {
      'creator_id': user.id,
      'name': name,
      if (description != null) 'description': description,
      'prompt_template': promptTemplate,
      if (category != null) 'category': category,
      'ai_provider': aiProvider,
      'ai_model': aiModel,
      if (settings != null) 'settings': settings,
      if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
      'is_public': isPublic,
    };

    final response = await _supabase.from('filters').insert(data).select().single();

    return Filter.fromJson(response);
  }

  // Update filter
  Future<void> updateFilter({
    required String id,
    String? name,
    String? description,
    String? promptTemplate,
    String? category,
    bool? isPublic,
    String? thumbnailUrl,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final updates = {
      if (name != null) 'name': name,
      if (description != null) 'description': description,
      if (promptTemplate != null) 'prompt_template': promptTemplate,
      if (category != null) 'category': category,
      if (isPublic != null) 'is_public': isPublic,
      if (thumbnailUrl != null) 'thumbnail_url': thumbnailUrl,
      'updated_at': DateTime.now().toIso8601String(),
    };

    await _supabase
        .from('filters')
        .update(updates)
        .eq('id', id)
        .eq('creator_id', user.id);
  }

  // Delete filter
  Future<void> deleteFilter(String id) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _supabase
        .from('filters')
        .delete()
        .eq('id', id)
        .eq('creator_id', user.id);
  }

  // Like filter
  Future<void> likeFilter(String filterId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _supabase.from('likes').insert({
      'user_id': user.id,
      'filter_id': filterId,
    });
  }

  // Unlike filter
  Future<void> unlikeFilter(String filterId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _supabase
        .from('likes')
        .delete()
        .eq('user_id', user.id)
        .eq('filter_id', filterId);
  }

  // Like/Unlike filter (toggle)
  Future<void> toggleLike(String filterId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Check if already liked
    final existing = await _supabase
        .from('likes')
        .select()
        .eq('user_id', user.id)
        .eq('filter_id', filterId)
        .maybeSingle();

    if (existing != null) {
      await unlikeFilter(filterId);
    } else {
      await likeFilter(filterId);
    }
  }

  // Check if user has liked
  Future<bool> hasLiked(String filterId) async {
    final user = _supabase.auth.currentUser;
    if (user == null) return false;

    final response = await _supabase
        .from('likes')
        .select()
        .eq('user_id', user.id)
        .eq('filter_id', filterId)
        .maybeSingle();

    return response != null;
  }

  // Create remix (use filter)
  Future<void> createRemix({
    required String filterId,
    required String generatedMediaId,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    await _supabase.from('remixes').insert({
      'user_id': user.id,
      'filter_id': filterId,
      'generated_media_id': generatedMediaId,
    });
  }

  // Calculate trend scores (admin function)
  Future<void> calculateTrendScores() async {
    await _supabase.rpc('calculate_trend_score');
  }

  // Search filters
  Future<List<Filter>> searchFilters(String query) async {
    final response = await _supabase
        .from('filters')
        .select()
        .eq('is_public', true)
        .or('name.ilike.%$query%,description.ilike.%$query%')
        .order('trend_score', ascending: false)
        .limit(50);

    return (response as List).map((json) => Filter.fromJson(json)).toList();
  }
}
