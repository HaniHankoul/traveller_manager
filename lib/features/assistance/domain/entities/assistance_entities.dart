import 'package:equatable/equatable.dart';

class AssistanceCaseEntity extends Equatable {
  final String id;
  final String tripId;
  final String title;
  final String triggerSource;
  final String status;
  final String summary;
  final String createdLabel;
  final bool isCancellation;

  const AssistanceCaseEntity({
    required this.id,
    required this.tripId,
    required this.title,
    required this.triggerSource,
    required this.status,
    required this.summary,
    required this.createdLabel,
    required this.isCancellation,
  });

  @override
  List<Object?> get props => [
        id,
        tripId,
        title,
        triggerSource,
        status,
        summary,
        createdLabel,
        isCancellation,
      ];
}

class PartnerRequestEntity extends Equatable {
  final String id;
  final String caseId;
  final String tripId;
  final String partnerType;
  final String partnerName;
  final String referenceCode;
  final String title;
  final String originalValue;
  final String requestedValue;
  final String actionType;
  final String status; // Pending | Accepted | Declined | Submitted
  final String updatedLabel;
  final String details;

  const PartnerRequestEntity({
    required this.id,
    required this.caseId,
    required this.tripId,
    required this.partnerType,
    required this.partnerName,
    required this.referenceCode,
    required this.title,
    required this.originalValue,
    required this.requestedValue,
    required this.actionType,
    required this.status,
    required this.updatedLabel,
    required this.details,
  });

  @override
  List<Object?> get props => [
        id,
        caseId,
        tripId,
        partnerType,
        partnerName,
        referenceCode,
        title,
        originalValue,
        requestedValue,
        actionType,
        status,
        updatedLabel,
        details,
      ];
}
