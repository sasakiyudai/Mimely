import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/auth_repository.dart';
import '../repositories/generated_media_repository.dart';
import '../repositories/filter_repository.dart';
import '../repositories/storage_repository.dart';
import '../repositories/media_asset_repository.dart';
import '../repositories/chat_repository.dart';
import '../services/ai_generation_service.dart';
import '../services/media_service.dart';
import 'supabase_provider.dart';

// Auth repository provider
final authRepositoryProvider = Provider<AuthRepository>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return AuthRepository(supabase);
});

// Generated media repository provider
final generatedMediaRepositoryProvider = Provider<GeneratedMediaRepository>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return GeneratedMediaRepository(supabase);
});

// Filter repository provider
final filterRepositoryProvider = Provider<FilterRepository>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return FilterRepository(supabase);
});

// Storage repository provider
final storageRepositoryProvider = Provider<StorageRepository>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return StorageRepository(supabase);
});

// Media asset repository provider
final mediaAssetRepositoryProvider = Provider<MediaAssetRepository>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return MediaAssetRepository(supabase);
});

// AI generation service provider
final aiGenerationServiceProvider = Provider<AIGenerationService>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return AIGenerationService(supabase);
});

// Media service provider
final mediaServiceProvider = Provider<MediaService>((ref) {
  return MediaService();
});

// Chat repository provider
final chatRepositoryProvider = Provider<ChatRepository>((ref) {
  final supabase = ref.watch(supabaseClientProvider);
  return ChatRepository(supabase);
});
