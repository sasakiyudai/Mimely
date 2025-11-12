import 'package:json_annotation/json_annotation.dart';
import 'package:supabase_flutter/supabase_flutter.dart';
import 'filter.dart';
import 'user_profile.dart';

part 'generated_media.g.dart';

enum GenerationStatus {
  pending,
  processing,
  completed,
  failed,
}

enum ResultType {
  image,
  video,
}

@JsonSerializable()
class GeneratedMedia {
  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'source_media_id')
  final String? sourceMediaId;
  @JsonKey(name: 'filter_id')
  final String? filterId;
  @JsonKey(name: 'custom_prompt')
  final String? customPrompt;
  @JsonKey(name: 'result_storage_path')
  final String resultStoragePath;
  @JsonKey(name: 'result_type')
  final ResultType resultType;
  @JsonKey(name: 'thumbnail_path')
  final String? thumbnailPath;
  final int? duration;
  final int? width;
  final int? height;
  @JsonKey(name: 'ai_provider')
  final String aiProvider;
  @JsonKey(name: 'ai_model')
  final String aiModel;
  @JsonKey(name: 'generation_time')
  final int? generationTime;
  @JsonKey(name: 'ai_metadata')
  final Map<String, dynamic>? aiMetadata;
  final GenerationStatus status;
  @JsonKey(name: 'error_message')
  final String? errorMessage;
  @JsonKey(name: 'like_count')
  final int likeCount;
  @JsonKey(name: 'comment_count')
  final int commentCount;
  @JsonKey(name: 'remix_count')
  final int remixCount;
  @JsonKey(name: 'view_count')
  final int viewCount;
  @JsonKey(name: 'is_public')
  final bool isPublic;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  // Nested objects (for joins)
  @JsonKey(includeFromJson: false, includeToJson: false)
  final Filter? filter;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final UserProfile? creator;

  GeneratedMedia({
    required this.id,
    required this.userId,
    this.sourceMediaId,
    this.filterId,
    this.customPrompt,
    required this.resultStoragePath,
    required this.resultType,
    this.thumbnailPath,
    this.duration,
    this.width,
    this.height,
    required this.aiProvider,
    required this.aiModel,
    this.generationTime,
    this.aiMetadata,
    this.status = GenerationStatus.pending,
    this.errorMessage,
    this.likeCount = 0,
    this.commentCount = 0,
    this.remixCount = 0,
    this.viewCount = 0,
    this.isPublic = true,
    required this.createdAt,
    required this.updatedAt,
    this.filter,
    this.creator,
  });

  // Helper getters
  bool get isVideo => resultType == ResultType.video;

  String get resultUrl {
    final supabase = Supabase.instance.client;
    return supabase.storage.from('generated-media').getPublicUrl(resultStoragePath);
  }

  String? get thumbnailUrl {
    if (thumbnailPath == null) return null;
    final supabase = Supabase.instance.client;
    return supabase.storage.from('generated-media').getPublicUrl(thumbnailPath!);
  }

  factory GeneratedMedia.fromJson(Map<String, dynamic> json) =>
      _$GeneratedMediaFromJson(json);

  Map<String, dynamic> toJson() => _$GeneratedMediaToJson(this);
}
