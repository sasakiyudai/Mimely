import 'package:json_annotation/json_annotation.dart';
import 'user_profile.dart';

part 'chat.g.dart';

enum ChatType {
  direct,
  group,
}

@JsonSerializable()
class Chat {
  final String id;
  final ChatType type;
  final String? name;
  @JsonKey(name: 'avatar_url')
  final String? avatarUrl;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  // Relations (not from DB directly)
  @JsonKey(includeFromJson: false, includeToJson: false)
  final List<UserProfile>? members;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final String? lastMessage;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final DateTime? lastMessageAt;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final int? unreadCount;

  Chat({
    required this.id,
    required this.type,
    this.name,
    this.avatarUrl,
    required this.createdAt,
    required this.updatedAt,
    this.members,
    this.lastMessage,
    this.lastMessageAt,
    this.unreadCount,
  });

  factory Chat.fromJson(Map<String, dynamic> json) => _$ChatFromJson(json);

  Map<String, dynamic> toJson() => _$ChatToJson(this);

  Chat copyWith({
    String? id,
    ChatType? type,
    String? name,
    String? avatarUrl,
    DateTime? createdAt,
    DateTime? updatedAt,
    List<UserProfile>? members,
    String? lastMessage,
    DateTime? lastMessageAt,
    int? unreadCount,
  }) {
    return Chat(
      id: id ?? this.id,
      type: type ?? this.type,
      name: name ?? this.name,
      avatarUrl: avatarUrl ?? this.avatarUrl,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      members: members ?? this.members,
      lastMessage: lastMessage ?? this.lastMessage,
      lastMessageAt: lastMessageAt ?? this.lastMessageAt,
      unreadCount: unreadCount ?? this.unreadCount,
    );
  }
}
