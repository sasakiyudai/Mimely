import 'package:json_annotation/json_annotation.dart';
import 'user_profile.dart';

part 'comment.g.dart';

@JsonSerializable()
class Comment {
  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'generated_media_id')
  final String generatedMediaId;
  final String content;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  // Nested objects (for joins)
  @JsonKey(includeFromJson: false, includeToJson: false)
  final UserProfile? user;

  Comment({
    required this.id,
    required this.userId,
    required this.generatedMediaId,
    required this.content,
    required this.createdAt,
    required this.updatedAt,
    this.user,
  });

  factory Comment.fromJson(Map<String, dynamic> json) =>
      _$CommentFromJson(json);

  Map<String, dynamic> toJson() => _$CommentToJson(this);
}
