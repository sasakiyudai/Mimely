import 'package:supabase_flutter/supabase_flutter.dart';
import '../models/generated_media.dart';

class AIGenerationService {
  final SupabaseClient _supabase;

  AIGenerationService(this._supabase);

  /// Start AI generation process
  /// Returns the generated media ID that can be used to track status
  Future<String> generateMedia({
    required String mediaAssetId,
    required String filterId,
    String? customPrompt,
  }) async {
    final user = _supabase.auth.currentUser;
    if (user == null) throw Exception('User not authenticated');

    try {
      // Call Edge Function
      final response = await _supabase.functions.invoke(
        'generate-media',
        body: {
          'media_asset_id': mediaAssetId,
          'filter_id': filterId,
          if (customPrompt != null) 'custom_prompt': customPrompt,
        },
      );

      if (response.data == null) {
        throw Exception('Generation failed: No response data');
      }

      final data = response.data as Map<String, dynamic>;

      if (data['error'] != null) {
        throw Exception('Generation failed: ${data['error']}');
      }

      return data['generated_media_id'] as String;
    } catch (e) {
      throw Exception('Failed to start generation: $e');
    }
  }

  /// Get generation status by polling the database
  Future<GeneratedMedia> getGenerationStatus(String generatedMediaId) async {
    final response = await _supabase
        .from('generated_media')
        .select()
        .eq('id', generatedMediaId)
        .single();

    return GeneratedMedia.fromJson(response);
  }

  /// Poll for generation completion
  /// Returns when generation is complete or failed
  /// Throws exception if generation fails
  Stream<GeneratedMedia> pollGenerationStatus(String generatedMediaId) async* {
    while (true) {
      final status = await getGenerationStatus(generatedMediaId);
      yield status;

      if (status.status == GenerationStatus.completed) {
        return;
      }

      if (status.status == GenerationStatus.failed) {
        throw Exception(status.errorMessage ?? 'Generation failed');
      }

      // Wait before next poll
      await Future.delayed(const Duration(seconds: 2));
    }
  }

  /// Convenience method to generate and wait for completion
  Future<GeneratedMedia> generateAndWait({
    required String mediaAssetId,
    required String filterId,
    String? customPrompt,
    void Function(GeneratedMedia)? onProgress,
  }) async {
    // Start generation
    final generatedMediaId = await generateMedia(
      mediaAssetId: mediaAssetId,
      filterId: filterId,
      customPrompt: customPrompt,
    );

    // Poll for completion
    GeneratedMedia? result;
    await for (final status in pollGenerationStatus(generatedMediaId)) {
      if (onProgress != null) {
        onProgress(status);
      }
      result = status;
    }

    if (result == null) {
      throw Exception('Generation failed: No result');
    }

    return result;
  }

  /// Cancel generation (if possible)
  /// Note: This only marks as cancelled in DB, actual API calls may still complete
  Future<void> cancelGeneration(String generatedMediaId) async {
    await _supabase
        .from('generated_media')
        .update({'status': 'failed', 'error_message': 'Cancelled by user'})
        .eq('id', generatedMediaId);
  }
}
