// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'generated_media.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

GeneratedMedia _$GeneratedMediaFromJson(Map<String, dynamic> json) =>
    GeneratedMedia(
      id: json['id'] as String,
      userId: json['user_id'] as String,
      sourceMediaId: json['source_media_id'] as String?,
      filterId: json['filter_id'] as String?,
      customPrompt: json['custom_prompt'] as String?,
      resultStoragePath: json['result_storage_path'] as String,
      resultType: $enumDecode(_$ResultTypeEnumMap, json['result_type']),
      thumbnailPath: json['thumbnail_path'] as String?,
      duration: (json['duration'] as num?)?.toInt(),
      width: (json['width'] as num?)?.toInt(),
      height: (json['height'] as num?)?.toInt(),
      aiProvider: json['ai_provider'] as String,
      aiModel: json['ai_model'] as String,
      generationTime: (json['generation_time'] as num?)?.toInt(),
      aiMetadata: json['ai_metadata'] as Map<String, dynamic>?,
      status:
          $enumDecodeNullable(_$GenerationStatusEnumMap, json['status']) ??
          GenerationStatus.pending,
      errorMessage: json['error_message'] as String?,
      likeCount: (json['like_count'] as num?)?.toInt() ?? 0,
      commentCount: (json['comment_count'] as num?)?.toInt() ?? 0,
      remixCount: (json['remix_count'] as num?)?.toInt() ?? 0,
      viewCount: (json['view_count'] as num?)?.toInt() ?? 0,
      isPublic: json['is_public'] as bool? ?? true,
      createdAt: DateTime.parse(json['created_at'] as String),
      updatedAt: DateTime.parse(json['updated_at'] as String),
    );

Map<String, dynamic> _$GeneratedMediaToJson(GeneratedMedia instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'source_media_id': instance.sourceMediaId,
      'filter_id': instance.filterId,
      'custom_prompt': instance.customPrompt,
      'result_storage_path': instance.resultStoragePath,
      'result_type': _$ResultTypeEnumMap[instance.resultType]!,
      'thumbnail_path': instance.thumbnailPath,
      'duration': instance.duration,
      'width': instance.width,
      'height': instance.height,
      'ai_provider': instance.aiProvider,
      'ai_model': instance.aiModel,
      'generation_time': instance.generationTime,
      'ai_metadata': instance.aiMetadata,
      'status': _$GenerationStatusEnumMap[instance.status]!,
      'error_message': instance.errorMessage,
      'like_count': instance.likeCount,
      'comment_count': instance.commentCount,
      'remix_count': instance.remixCount,
      'view_count': instance.viewCount,
      'is_public': instance.isPublic,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };

const _$ResultTypeEnumMap = {
  ResultType.image: 'image',
  ResultType.video: 'video',
};

const _$GenerationStatusEnumMap = {
  GenerationStatus.pending: 'pending',
  GenerationStatus.processing: 'processing',
  GenerationStatus.completed: 'completed',
  GenerationStatus.failed: 'failed',
};
