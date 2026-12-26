import 'package:traveller_manager/core/database/app_database.dart';
import 'package:traveller_manager/features/assistance/data/models/assistance_models.dart';

abstract class AssistanceLocalDataSource {
  Future<List<AssistanceCaseModel>> getCasesForTrip(String tripId);
  Future<List<PartnerRequestModel>> getRequestsForCase(String caseId);
  Future<List<PartnerRequestModel>> getAllRequestsForTrip(String tripId);
  Future<void> updateRequestStatus(String requestId, String status);
}

class AssistanceLocalDataSourceImpl implements AssistanceLocalDataSource {
  final AppDatabase appDatabase;
  const AssistanceLocalDataSourceImpl(this.appDatabase);

  @override
  Future<List<AssistanceCaseModel>> getCasesForTrip(String tripId) async {
    final db = await appDatabase.database;
    final rows = await db.query('assistance_cases', where: 'trip_id = ?', whereArgs: [tripId]);
    return rows.map(AssistanceCaseModel.fromMap).toList();
  }

  @override
  Future<List<PartnerRequestModel>> getRequestsForCase(String caseId) async {
    final db = await appDatabase.database;
    final rows = await db.query('partner_requests', where: 'case_id = ?', whereArgs: [caseId]);
    return rows.map(PartnerRequestModel.fromMap).toList();
  }

  @override
  Future<List<PartnerRequestModel>> getAllRequestsForTrip(String tripId) async {
    final db = await appDatabase.database;
    final rows = await db.query('partner_requests', where: 'trip_id = ?', whereArgs: [tripId]);
    return rows.map(PartnerRequestModel.fromMap).toList();
  }

  @override
  Future<void> updateRequestStatus(String requestId, String status) async {
    final db = await appDatabase.database;
    await db.update(
      'partner_requests',
      {'status': status, 'updated_label': 'Updated just now'},
      where: 'id = ?',
      whereArgs: [requestId],
    );
  }
}
