import 'package:traveller_manager/features/updates/domain/entities/update_message_entity.dart';

class UpdateMessageModel extends UpdateMessageEntity {
  const UpdateMessageModel({
    required super.id,
    required super.tripId,
    required super.flightNumber,
    required super.title,
    required super.body,
    required super.category,
    required super.timestampLabel,
    required super.channelLabel,
    required super.isRead,
    super.relatedRequestId,
    required super.iconType,
  });

  factory UpdateMessageModel.fromMap(Map<String, dynamic> map) {
    return UpdateMessageModel(
      id: map['id'] as String,
      tripId: map['trip_id'] as String,
      flightNumber: map['flight_number'] as String,
      title: map['title'] as String,
      body: map['body'] as String,
      category: map['category'] as String,
      timestampLabel: map['timestamp_label'] as String,
      channelLabel: map['channel_label'] as String,
      isRead: (map['is_read'] as int? ?? 0) == 1,
      relatedRequestId: map['related_request_id'] as String?,
      iconType: map['icon_type'] as String? ?? 'bell',
    );
  }
}
