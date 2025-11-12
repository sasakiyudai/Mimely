import 'dart:io';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'package:uuid/uuid.dart';

class StorageRepository {
  final SupabaseClient _supabase;

  StorageRepository(this._supabase);

  // Upload media asset (image or video)
  Future<String> uploadMediaAsset(File file) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final extension = file.path.split('.').last;
    final fileName = '${const Uuid().v4()}.$extension';
    final path = '${user.id}/$fileName';

    await _supabase.storage.from('media-assets').upload(
          path,
          file,
          fileOptions: const FileOptions(
            cacheControl: '3600',
            upsert: false,
          ),
        );

    return path;
  }

  // Upload generated media
  Future<String> uploadGeneratedMedia(File file) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final extension = file.path.split('.').last;
    final fileName = '${const Uuid().v4()}.$extension';
    final path = '${user.id}/$fileName';

    await _supabase.storage.from('generated-media').upload(
          path,
          file,
          fileOptions: const FileOptions(
            cacheControl: '3600',
            upsert: false,
          ),
        );

    return path;
  }

  // Upload thumbnail
  Future<String> uploadThumbnail(File file) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    final extension = file.path.split('.').last;
    final fileName = '${const Uuid().v4()}.$extension';
    final path = '${user.id}/$fileName';

    await _supabase.storage.from('thumbnails').upload(
          path,
          file,
          fileOptions: const FileOptions(
            cacheControl: '3600',
            upsert: false,
          ),
        );

    return path;
  }

  // Get public URL for generated media
  String getPublicUrl(String bucket, String path) {
    return _supabase.storage.from(bucket).getPublicUrl(path);
  }

  // Delete file
  Future<void> deleteFile(String bucket, String path) async {
    await _supabase.storage.from(bucket).remove([path]);
  }
}
