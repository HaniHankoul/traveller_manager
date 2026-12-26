import 'package:traveller_manager/features/assistance/domain/entities/assistance_entities.dart';

class AssistanceCaseModel extends AssistanceCaseEntity {
  const AssistanceCaseModel({
    required super.id,
    required super.tripId,
    required super.title,
    required super.triggerSource,
    required super.status,
    required super.summary,
    required super.createdLabel,
    required super.isCancellation,
  });

  factory AssistanceCaseModel.fromMap(Map<String, dynamic> map) {
    return AssistanceCaseModel(
      id: map['id'] as String,
      tripId: map['trip_id'] as String,
      title: map['title'] as String,
      triggerSource: map['trigger_source'] as String,
      status: map['status'] as String,
      summary: map['summary'] as String,
      createdLabel: map['created_label'] as String,
      isCancellation: (map['is_cancellation'] as int? ?? 0) == 1,
    );
  }
}

class PartnerRequestModel extends PartnerRequestEntity {
  const PartnerRequestModel({
    required super.id,
    required super.caseId,
    required super.tripId,
    required super.partnerType,
    required super.partnerName,
    required super.referenceCode,
    required super.title,
    required super.originalValue,
    required super.requestedValue,
    required super.actionType,
    required super.status,
    required super.updatedLabel,
    required super.details,
  });

  factory PartnerRequestModel.fromMap(Map<String, dynamic> map) {
    return PartnerRequestModel(
      id: map['id'] as String,
      caseId: map['case_id'] as String,
      tripId: map['trip_id'] as String,
      partnerType: map['partner_type'] as String,
      partnerName: map['partner_name'] as String,
      referenceCode: map['reference_code'] as String,
      title: map['title'] as String,
      originalValue: map['original_value'] as String,
      requestedValue: map['requested_value'] as String,
      actionType: map['action_type'] as String,
      status: map['status'] as String,
      updatedLabel: map['updated_label'] as String,
      details: map['details'] as String,
    );
  }
}
