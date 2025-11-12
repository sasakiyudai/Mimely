import 'package:flutter_riverpod/flutter_riverpod.dart';
import '../repositories/auth_repository.dart';
import '../repositories/generated_media_repository.dart';
import '../repositories/filter_repository.dart';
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
