// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'media_asset.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

MediaAsset _$MediaAssetFromJson(Map<String, dynamic> json) => MediaAsset(
  id: json['id'] as String,
  userId: json['user_id'] as String,
  storagePath: json['storage_path'] as String,
  fileType: $enumDecode(_$FileTypeEnumMap, json['file_type']),
  fileSize: (json['file_size'] as num).toInt(),
  duration: (json['duration'] as num?)?.toInt(),
  width: (json['width'] as num?)?.toInt(),
  height: (json['height'] as num?)?.toInt(),
  thumbnailPath: json['thumbnail_path'] as String?,
  createdAt: DateTime.parse(json['created_at'] as String),
  updatedAt: DateTime.parse(json['updated_at'] as String),
);

Map<String, dynamic> _$MediaAssetToJson(MediaAsset instance) =>
    <String, dynamic>{
      'id': instance.id,
      'user_id': instance.userId,
      'storage_path': instance.storagePath,
      'file_type': _$FileTypeEnumMap[instance.fileType]!,
      'file_size': instance.fileSize,
      'duration': instance.duration,
      'width': instance.width,
      'height': instance.height,
      'thumbnail_path': instance.thumbnailPath,
      'created_at': instance.createdAt.toIso8601String(),
      'updated_at': instance.updatedAt.toIso8601String(),
    };

const _$FileTypeEnumMap = {FileType.image: 'image', FileType.video: 'video'};
