import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/media_asset.dart';

class MediaAssetRepository {
  final SupabaseClient _supabase;

  MediaAssetRepository(this._supabase);

  // Create media asset record after upload
  Future<MediaAsset> createAsset({
    required String storagePath,
    required FileType fileType,
    required int fileSize,
    int? duration,
    int? width,
    int? height,
    String? thumbnailPath,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final data = {
      'user_id': user.id,
      'storage_path': storagePath,
      'file_type': fileType == FileType.image ? 'image' : 'video',
      'file_size': fileSize,
      if (duration != null) 'duration': duration,
      if (width != null) 'width': width,
      if (height != null) 'height': height,
      if (thumbnailPath != null) 'thumbnail_path': thumbnailPath,
    };

    final response = await _supabase
        .from('media_assets')
        .insert(data)
        .select()
        .single();

    return MediaAsset.fromJson(response);
  }

  // Get user's media assets
  Future<List<MediaAsset>> getUserAssets(String userId) async {
    final response = await _supabase
        .from('media_assets')
        .select()
        .eq('user_id', userId)
        .order('created_at', ascending: false);

    return (response as List)
        .map((json) => MediaAsset.fromJson(json))
        .toList();
  }

  // Get current user's media assets
  Future<List<MediaAsset>> getMyAssets() async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    return getUserAssets(user.id);
  }

  // Get media asset by ID
  Future<MediaAsset?> getAssetById(String id) async {
    final response = await _supabase
        .from('media_assets')
        .select()
        .eq('id', id)
        .maybeSingle();

    if (response == null) return null;
    return MediaAsset.fromJson(response);
  }

  // Delete media asset
  Future<void> deleteAsset(String id) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    // Get asset to find storage path
    final asset = await getAssetById(id);
    if (asset == null) return;

    // Verify ownership
    if (asset.userId != user.id) {
      throw Exception('Unauthorized: Cannot delete asset that does not belong to you');
    }

    // Delete from storage
    await _supabase.storage.from('media-assets').remove([asset.storagePath]);

    // Delete thumbnail if exists
    if (asset.thumbnailPath != null) {
      await _supabase.storage.from('thumbnails').remove([asset.thumbnailPath!]);
    }

    // Delete from database
    await _supabase.from('media_assets').delete().eq('id', id);
  }

  // Get storage URL for media asset
  String getAssetUrl(MediaAsset asset) {
    return _supabase.storage.from('media-assets').getPublicUrl(asset.storagePath);
  }

  // Get thumbnail URL for media asset
  String? getThumbnailUrl(MediaAsset asset) {
    if (asset.thumbnailPath == null) return null;
    return _supabase.storage.from('thumbnails').getPublicUrl(asset.thumbnailPath!);
  }
}
