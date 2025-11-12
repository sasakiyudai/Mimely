import 'dart:io';
import 'package:dio/dio.dart';
import 'package:path_provider/path_provider.dart';
import 'package:permission_handler/permission_handler.dart';
import 'package:share_plus/share_plus.dart';
import '../models/generated_media.dart';

class MediaService {
  final Dio _dio = Dio();

  /// Share generated media
  Future<void> shareMedia(GeneratedMedia media) async {
    try {
      // Download file to temp directory
      final tempDir = await getTemporaryDirectory();
      final fileName = '${media.id}.${media.isVideo ? 'mp4' : 'png'}';
      final filePath = '${tempDir.path}/$fileName';

      // Download the file
      await _dio.download(
        media.resultUrl,
        filePath,
      );

      // Share the file
      await Share.shareXFiles(
        [XFile(filePath)],
        text: 'Check out this meme created with Mimely!',
      );
    } catch (e) {
      throw Exception('Failed to share media: $e');
    }
  }

  /// Download generated media to device
  Future<String> downloadMedia(GeneratedMedia media) async {
    try {
      // Request storage permission
      final status = await Permission.storage.request();
      if (!status.isGranted) {
        // Try photos permission for iOS/Android 13+
        final photosStatus = await Permission.photos.request();
        if (!photosStatus.isGranted) {
          throw Exception('Storage permission denied');
        }
      }

      // Get downloads directory
      Directory? directory;
      if (Platform.isAndroid) {
        directory = Directory('/storage/emulated/0/Download/Mimely');
      } else if (Platform.isIOS) {
        directory = await getApplicationDocumentsDirectory();
      }

      if (directory == null) {
        throw Exception('Could not get download directory');
      }

      // Create directory if it doesn't exist
      if (!await directory.exists()) {
        await directory.create(recursive: true);
      }

      // Generate unique filename
      final timestamp = DateTime.now().millisecondsSinceEpoch;
      final fileName = 'mimely_${timestamp}.${media.isVideo ? 'mp4' : 'png'}';
      final filePath = '${directory.path}/$fileName';

      // Download the file
      await _dio.download(
        media.resultUrl,
        filePath,
        onReceiveProgress: (received, total) {
          if (total != -1) {
            final progress = (received / total * 100).toStringAsFixed(0);
            print('Download progress: $progress%');
          }
        },
      );

      return filePath;
    } catch (e) {
      throw Exception('Failed to download media: $e');
    }
  }

  /// Copy media URL to clipboard
  String getMediaShareUrl(GeneratedMedia media) {
    // In a real app, this would be a deep link URL
    // For now, just return the result URL
    return media.resultUrl;
  }
}
