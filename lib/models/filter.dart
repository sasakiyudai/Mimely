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

  Filter copyWith({
    String? id,
    String? creatorId,
    String? name,
    String? description,
    String? promptTemplate,
    String? thumbnailUrl,
    String? category,
    AIProvider? aiProvider,
    String? aiModel,
    Map<String, dynamic>? settings,
    int? usedCount,
    int? likeCount,
    double? trendScore,
    bool? isPublic,
    bool? isFeatured,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return Filter(
      id: id ?? this.id,
      creatorId: creatorId ?? this.creatorId,
      name: name ?? this.name,
      description: description ?? this.description,
      promptTemplate: promptTemplate ?? this.promptTemplate,
      thumbnailUrl: thumbnailUrl ?? this.thumbnailUrl,
      category: category ?? this.category,
      aiProvider: aiProvider ?? this.aiProvider,
      aiModel: aiModel ?? this.aiModel,
      settings: settings ?? this.settings,
      usedCount: usedCount ?? this.usedCount,
      likeCount: likeCount ?? this.likeCount,
      trendScore: trendScore ?? this.trendScore,
      isPublic: isPublic ?? this.isPublic,
      isFeatured: isFeatured ?? this.isFeatured,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }
}
