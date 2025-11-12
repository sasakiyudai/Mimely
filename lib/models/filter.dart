import 'package:json_annotation/json_annotation.dart';

part 'filter.g.dart';

enum AIProvider {
  openai,
  replicate,
  runway,
  pika,
}

@JsonSerializable()
class Filter {
  final String id;
  @JsonKey(name: 'creator_id')
  final String creatorId;
  final String name;
  final String? description;
  @JsonKey(name: 'prompt_template')
  final String promptTemplate;
  @JsonKey(name: 'thumbnail_url')
  final String? thumbnailUrl;
  final String? category;
  @JsonKey(name: 'ai_provider')
  final AIProvider aiProvider;
  @JsonKey(name: 'ai_model')
  final String aiModel;
  final Map<String, dynamic>? settings;
  @JsonKey(name: 'used_count')
  final int usedCount;
  @JsonKey(name: 'like_count')
  final int likeCount;
  @JsonKey(name: 'trend_score')
  final double trendScore;
  @JsonKey(name: 'is_public')
  final bool isPublic;
  @JsonKey(name: 'is_featured')
  final bool isFeatured;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  Filter({
    required this.id,
    required this.creatorId,
    required this.name,
    this.description,
    required this.promptTemplate,
    this.thumbnailUrl,
    this.category,
    required this.aiProvider,
    required this.aiModel,
    this.settings,
    this.usedCount = 0,
    this.likeCount = 0,
    this.trendScore = 0,
    this.isPublic = true,
    this.isFeatured = false,
    required this.createdAt,
    required this.updatedAt,
  });

  factory Filter.fromJson(Map<String, dynamic> json) => _$FilterFromJson(json);

  Map<String, dynamic> toJson() => _$FilterToJson(this);
}
