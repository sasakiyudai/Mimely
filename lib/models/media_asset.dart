import 'package:json_annotation/json_annotation.dart';

part 'media_asset.g.dart';

enum FileType {
  image,
  video,
}

@JsonSerializable()
class MediaAsset {
  final String id;
  @JsonKey(name: 'user_id')
  final String userId;
  @JsonKey(name: 'storage_path')
  final String storagePath;
  @JsonKey(name: 'file_type')
  final FileType fileType;
  @JsonKey(name: 'file_size')
  final int fileSize;
  final int? duration;
  final int? width;
  final int? height;
  @JsonKey(name: 'thumbnail_path')
  final String? thumbnailPath;
  @JsonKey(name: 'created_at')
  final DateTime createdAt;
  @JsonKey(name: 'updated_at')
  final DateTime updatedAt;

  MediaAsset({
    required this.id,
    required this.userId,
    required this.storagePath,
    required this.fileType,
    required this.fileSize,
    this.duration,
    this.width,
    this.height,
    this.thumbnailPath,
    required this.createdAt,
    required this.updatedAt,
  });

  factory MediaAsset.fromJson(Map<String, dynamic> json) =>
      _$MediaAssetFromJson(json);

  Map<String, dynamic> toJson() => _$MediaAssetToJson(this);
}
