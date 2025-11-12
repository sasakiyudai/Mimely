// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'filter.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

Filter _$FilterFromJson(Map<String, dynamic> json) => Filter(
  id: json['id'] as String,
  creatorId: json['creator_id'] as String,
  name: json['name'] as String,
  description: json['description'] as String?,
  promptTemplate: json['prompt_template'] as String,
  thumbnailUrl: json['thumbnail_url'] as String?,
  category: json['category'] as String?,
  aiProvider: $enumDecode(_$AIProviderEnumMap, json['ai_provider']),
  aiModel: json['ai_model'] as String,
  settings: json['settings'] as Map<String, dynamic>?,
  usedCount: (json['used_count'] as num?)?.toInt() ?? 0,
  likeCount: (json['like_count'] as num?)?.toInt() ?? 0,
  trendScore: (json['trend_score'] as num?)?.toDouble() ?? 0,
  isPublic: json['is_public'] as bool? ?? true,
  isFeatured: json['is_featured'] as bool? ?? false,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$FilterToJson(Filter instance) => <String, dynamic>{
  'id': instance.id,
  'creator_id': instance.creatorId,
  'name': instance.name,
  'description': instance.description,
  'prompt_template': instance.promptTemplate,
  'thumbnail_url': instance.thumbnailUrl,
  'category': instance.category,
  'ai_provider': _$AIProviderEnumMap[instance.aiProvider]!,
  'ai_model': instance.aiModel,
  'settings': instance.settings,
  'used_count': instance.usedCount,
  'like_count': instance.likeCount,
  'trend_score': instance.trendScore,
  'is_public': instance.isPublic,
  'is_featured': instance.isFeatured,
  'created_at': instance.createdAt.toIso8601String(),
  'updated_at': instance.updatedAt.toIso8601String(),
};

const _$AIProviderEnumMap = {
  AIProvider.openai: 'openai',
  AIProvider.replicate: 'replicate',
  AIProvider.runway: 'runway',
  AIProvider.pika: 'pika',
};
