import 'package:json_annotation/json_annotation.dart';
import 'user_profile.dart';
import 'generated_media.dart';

part 'message.g.dart';

enum MessageType {
  text,
  meme,
  image,
}

@JsonSerializable()
class Message {
  final String id;
  @JsonKey(name: 'chat_id')
  final String chatId;
  @JsonKey(name: 'sender_id')
  final String senderId;
  final String? content;
  @JsonKey(name: 'media_id')
  final String? mediaId;
  @JsonKey(name: 'message_type')
  final MessageType messageType;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  // Relations (not from DB directly)
  @JsonKey(includeFromJson: false, includeToJson: false)
  final UserProfile? sender;
  @JsonKey(includeFromJson: false, includeToJson: false)
  final GeneratedMedia? media;

  Message({
    required this.id,
    required this.chatId,
    required this.senderId,
    this.content,
    this.mediaId,
    required this.messageType,
    required this.createdAt,
    required this.updatedAt,
    this.sender,
    this.media,
  });

  factory Message.fromJson(Map<String, dynamic> json) => _$MessageFromJson(json);

  Map<String, dynamic> toJson() => _$MessageToJson(this);

  Message copyWith({
    String? id,
    String? chatId,
    String? senderId,
    String? content,
    String? mediaId,
    MessageType? messageType,
    DateTime? createdAt,
    DateTime? updatedAt,
    UserProfile? sender,
    GeneratedMedia? media,
  }) {
    return Message(
      id: id ?? this.id,
      chatId: chatId ?? this.chatId,
      senderId: senderId ?? this.senderId,
      content: content ?? this.content,
      mediaId: mediaId ?? this.mediaId,
      messageType: messageType ?? this.messageType,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      sender: sender ?? this.sender,
      media: media ?? this.media,
    );
  }
}
