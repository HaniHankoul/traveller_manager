import 'package:equatable/equatable.dart';

class UpdateMessageEntity extends Equatable {
  final String id;
  final String tripId;
  final String flightNumber;
  final String title;
  final String body;
  final String category;
  final String timestampLabel;
  final String channelLabel;
  final bool isRead;
  final String? relatedRequestId;
  final String iconType;

  const UpdateMessageEntity({
    required this.id,
    required this.tripId,
    required this.flightNumber,
    required this.title,
    required this.body,
    required this.category,
    required this.timestampLabel,
    required this.channelLabel,
    required this.isRead,
    this.relatedRequestId,
    required this.iconType,
  });

  UpdateMessageEntity copyWith({bool? isRead}) {
    return UpdateMessageEntity(
      id: id,
      tripId: tripId,
      flightNumber: flightNumber,
      title: title,
      body: body,
      category: category,
      timestampLabel: timestampLabel,
      channelLabel: channelLabel,
      isRead: isRead ?? this.isRead,
      relatedRequestId: relatedRequestId,
      iconType: iconType,
    );
  }

  @override
  List<Object?> get props => [
        id,
        tripId,
        flightNumber,
        title,
        body,
        category,
        timestampLabel,
        channelLabel,
        isRead,
        relatedRequestId,
        iconType,
      ];
}
