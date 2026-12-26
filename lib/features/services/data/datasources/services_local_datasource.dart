import 'package:sqflite/sqflite.dart';
import 'package:traveller_manager/core/database/app_database.dart';
import 'package:traveller_manager/features/services/data/models/service_models.dart';

abstract class ServicesLocalDataSource {
  Future<HotelBookingModel?> getHotelForTrip(String tripId);
  Future<TransferBookingModel?> getTransferForTrip(String tripId);
  Future<List<LinkedServiceModel>> getLinkedServicesForTrip(String tripId);
  Future<LinkedServiceModel> insertLinkedService({
    required String tripId,
    required String serviceType,
    required String providerName,
    required String reservationRef,
  });
  Future<void> recordTransferChangeRequest({
    required String tripId,
    required String transferId,
    required String actionType,
    String? requestedDate,
    String? requestedTime,
  });
}

class ServicesLocalDataSourceImpl implements ServicesLocalDataSource {
  final AppDatabase appDatabase;
  const ServicesLocalDataSourceImpl(this.appDatabase);

  @override
  Future<HotelBookingModel?> getHotelForTrip(String tripId) async {
    final db = await appDatabase.database;
    var rows = await db.query('hotel_bookings', where: 'trip_id = ?', whereArgs: [tripId], limit: 1);
    if (rows.isEmpty && tripId == 'trip_jy214_samer') {
      rows = await db.query('hotel_bookings', where: 'trip_id = ?', whereArgs: ['trip_jy214_mira'], limit: 1);
    }
    if (rows.isEmpty) return null;
    return HotelBookingModel.fromMap(rows.first);
  }

  @override
  Future<TransferBookingModel?> getTransferForTrip(String tripId) async {
    final db = await appDatabase.database;
    final rows = await db.query('transfer_bookings', where: 'trip_id = ?', whereArgs: [tripId], limit: 1);
    if (rows.isEmpty) return null;
    return TransferBookingModel.fromMap(rows.first);
  }

  @override
  Future<List<LinkedServiceModel>> getLinkedServicesForTrip(String tripId) async {
    final db = await appDatabase.database;
    final rows = await db.query('linked_services', where: 'trip_id = ?', whereArgs: [tripId]);
    return rows.map(LinkedServiceModel.fromMap).toList();
  }

  @override
  Future<LinkedServiceModel> insertLinkedService({
    required String tripId,
    required String serviceType,
    required String providerName,
    required String reservationRef,
  }) async {
    final db = await appDatabase.database;
    final id = 'ls_${DateTime.now().millisecondsSinceEpoch}';
    final now = '25 Dec, 10:20';
    final model = LinkedServiceModel(
      id: id,
      tripId: tripId,
      serviceType: serviceType,
      providerName: providerName.trim(),
      reservationRef: reservationRef.trim().toUpperCase(),
      status: 'Linked',
      createdAt: now,
    );
    await db.insert('linked_services', {
      'id': model.id,
      'trip_id': model.tripId,
      'service_type': model.serviceType,
      'provider_name': model.providerName,
      'reservation_ref': model.reservationRef,
      'status': model.status,
      'created_at': model.createdAt,
    }, conflictAlgorithm: ConflictAlgorithm.replace);
    return model;
  }

  @override
  Future<void> recordTransferChangeRequest({
    required String tripId,
    required String transferId,
    required String actionType,
    String? requestedDate,
    String? requestedTime,
  }) async {
    final db = await appDatabase.database;
    final isCancel = actionType == 'Cancel';
    final requestedVal = isCancel
        ? 'Cancel transfer'
        : '${requestedDate ?? '17 Nov'} · ${requestedTime ?? '18:00'}';

    await db.update(
      'transfer_bookings',
      {
        'status': isCancel ? 'Cancellation requested' : 'Change requested',
        'request_status': 'Submitted',
      },
      where: 'id = ?',
      whereArgs: [transferId],
    );

    final reqId = 'req_${DateTime.now().millisecondsSinceEpoch}';
    final caseId = tripId == 'trip_jy219_mira' ? 'case_jy219_cancel' : 'case_jy214_delay';
    await db.insert('partner_requests', {
      'id': reqId,
      'case_id': caseId,
      'trip_id': tripId,
      'partner_type': 'Transfer',
      'partner_name': tripId == 'trip_jy219_mira' ? 'Airport Express' : 'City Transfer',
      'reference_code': tripId == 'trip_jy219_mira' ? 'TR-149' : 'TR-402',
      'title': isCancel ? 'Transfer cancellation' : 'Pickup reschedule',
      'original_value': '14:30',
      'requested_value': requestedVal,
      'action_type': actionType,
      'status': 'Submitted',
      'updated_label': 'Just now',
      'details': isCancel
          ? 'Cancellation request sent to Airport Express for TR-149.'
          : 'Reschedule request for $requestedVal sent to partner.',
    }, conflictAlgorithm: ConflictAlgorithm.replace);
  }
}
