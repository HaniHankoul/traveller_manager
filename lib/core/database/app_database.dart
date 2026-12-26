import 'package:path/path.dart' as p;
import 'package:sqflite/sqflite.dart';

/// Singleton SQLite database manager for AeroLink.
///
/// All local datasources read/write through this database. When backend API
/// integration is added in the future, remote datasources can sync into these
/// same tables for seamless offline-first caching.
class AppDatabase {
  AppDatabase._internal();
  static final AppDatabase instance = AppDatabase._internal();

  static const String _dbName = 'aerolink_local.db';
  static const int _dbVersion = 1;

  Database? _database;

  Future<Database> get database async {
    if (_database != null && _database!.isOpen) {
      return _database!;
    }
    _database = await _initDatabase();
    return _database!;
  }

  Future<Database> _initDatabase() async {
    final dbPath = await getDatabasesPath();
    final fullPath = p.join(dbPath, _dbName);
    return openDatabase(
      fullPath,
      version: _dbVersion,
      onCreate: _onCreate,
      onConfigure: (db) async {
        await db.execute('PRAGMA foreign_keys = ON');
      },
    );
  }

  Future<void> _onCreate(Database db, int version) async {
    await db.execute('''
      CREATE TABLE users (
        id TEXT PRIMARY KEY,
        full_name TEXT NOT NULL,
        email TEXT NOT NULL UNIQUE,
        contact_email TEXT NOT NULL,
        password TEXT NOT NULL,
        initials TEXT NOT NULL,
        is_signed_in INTEGER NOT NULL DEFAULT 0
      )
    ''');

    await db.execute('''
      CREATE TABLE trips (
        id TEXT PRIMARY KEY,
        flight_number TEXT NOT NULL,
        airline TEXT NOT NULL,
        booking_ref TEXT NOT NULL,
        passenger_name TEXT NOT NULL,
        is_managed INTEGER NOT NULL DEFAULT 0,
        origin_code TEXT NOT NULL,
        origin_city TEXT NOT NULL,
        destination_code TEXT NOT NULL,
        destination_city TEXT NOT NULL,
        departure_date TEXT NOT NULL,
        scheduled_departure TEXT NOT NULL,
        scheduled_arrival TEXT NOT NULL,
        actual_arrival TEXT NOT NULL,
        status TEXT NOT NULL,
        category TEXT NOT NULL,
        delay_minutes INTEGER NOT NULL DEFAULT 0,
        disruption_reason TEXT
      )
    ''');

    await db.execute('''
      CREATE TABLE flight_history (
        id TEXT PRIMARY KEY,
        trip_id TEXT NOT NULL,
        time_label TEXT NOT NULL,
        title TEXT NOT NULL,
        subtitle TEXT NOT NULL,
        sort_order INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE delay_predictions (
        trip_id TEXT PRIMARY KEY,
        estimated_delay_minutes INTEGER NOT NULL,
        delay_probability INTEGER NOT NULL,
        cancellation_probability INTEGER NOT NULL,
        summary TEXT NOT NULL,
        updated_at TEXT NOT NULL,
        FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE weather_reports (
        id TEXT PRIMARY KEY,
        trip_id TEXT NOT NULL,
        airport_code TEXT NOT NULL,
        airport_name TEXT NOT NULL,
        temperature_c INTEGER NOT NULL,
        condition TEXT NOT NULL,
        window_label TEXT NOT NULL,
        visibility_m INTEGER NOT NULL,
        wind_ms INTEGER NOT NULL,
        issued_label TEXT NOT NULL,
        FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE hotel_bookings (
        id TEXT PRIMARY KEY,
        trip_id TEXT NOT NULL,
        hotel_name TEXT NOT NULL,
        location TEXT NOT NULL,
        address TEXT NOT NULL,
        reservation_ref TEXT NOT NULL,
        check_in TEXT NOT NULL,
        check_out TEXT NOT NULL,
        nights INTEGER NOT NULL,
        guest_role TEXT NOT NULL,
        is_shared INTEGER NOT NULL DEFAULT 0,
        status TEXT NOT NULL,
        late_arrival_time TEXT,
        late_arrival_status TEXT,
        FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE transfer_bookings (
        id TEXT PRIMARY KEY,
        trip_id TEXT NOT NULL,
        provider_name TEXT NOT NULL,
        booking_ref TEXT NOT NULL,
        vehicle_ref TEXT NOT NULL,
        pickup_time TEXT NOT NULL,
        original_pickup_time TEXT NOT NULL,
        pickup_location TEXT NOT NULL,
        dropoff_location TEXT NOT NULL,
        status TEXT NOT NULL,
        request_status TEXT NOT NULL,
        is_shared INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE linked_services (
        id TEXT PRIMARY KEY,
        trip_id TEXT NOT NULL,
        service_type TEXT NOT NULL,
        provider_name TEXT NOT NULL,
        reservation_ref TEXT NOT NULL,
        status TEXT NOT NULL,
        created_at TEXT NOT NULL,
        FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE assistance_cases (
        id TEXT PRIMARY KEY,
        trip_id TEXT NOT NULL,
        title TEXT NOT NULL,
        trigger_source TEXT NOT NULL,
        status TEXT NOT NULL,
        summary TEXT NOT NULL,
        created_label TEXT NOT NULL,
        is_cancellation INTEGER NOT NULL DEFAULT 0,
        FOREIGN KEY (trip_id) REFERENCES trips(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE partner_requests (
        id TEXT PRIMARY KEY,
        case_id TEXT NOT NULL,
        trip_id TEXT NOT NULL,
        partner_type TEXT NOT NULL,
        partner_name TEXT NOT NULL,
        reference_code TEXT NOT NULL,
        title TEXT NOT NULL,
        original_value TEXT NOT NULL,
        requested_value TEXT NOT NULL,
        action_type TEXT NOT NULL,
        status TEXT NOT NULL,
        updated_label TEXT NOT NULL,
        details TEXT NOT NULL,
        FOREIGN KEY (case_id) REFERENCES assistance_cases(id) ON DELETE CASCADE
      )
    ''');

    await db.execute('''
      CREATE TABLE update_messages (
        id TEXT PRIMARY KEY,
        trip_id TEXT NOT NULL,
        flight_number TEXT NOT NULL,
        title TEXT NOT NULL,
        body TEXT NOT NULL,
        category TEXT NOT NULL,
        timestamp_label TEXT NOT NULL,
        channel_label TEXT NOT NULL,
        is_read INTEGER NOT NULL DEFAULT 0,
        related_request_id TEXT,
        icon_type TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE booking_access (
        id TEXT PRIMARY KEY,
        trip_id TEXT NOT NULL,
        flight_number TEXT NOT NULL,
        traveler_name TEXT NOT NULL,
        masked_email TEXT NOT NULL,
        recipient_email TEXT NOT NULL,
        direction TEXT NOT NULL,
        status TEXT NOT NULL,
        permissions_summary TEXT NOT NULL
      )
    ''');

    await db.execute('''
      CREATE TABLE notification_prefs (
        user_id TEXT PRIMARY KEY,
        push_enabled INTEGER NOT NULL DEFAULT 1,
        flight_changes INTEGER NOT NULL DEFAULT 1,
        assistance_updates INTEGER NOT NULL DEFAULT 1,
        delay_predictions INTEGER NOT NULL DEFAULT 1,
        FOREIGN KEY (user_id) REFERENCES users(id) ON DELETE CASCADE
      )
    ''');

    await _seedInitialData(db);
  }

  Future<void> _seedInitialData(Database db) async {
    final batch = db.batch();

    // 1. Demo User (Mira Saleh)
    batch.insert('users', {
      'id': 'user_mira',
      'full_name': 'Mira Saleh',
      'email': 'mira@example.com',
      'contact_email': 'mira@example.com',
      'password': 'Journey!2026',
      'initials': 'MS',
      'is_signed_in': 0,
    });

    // 2. Notification Preferences
    batch.insert('notification_prefs', {
      'user_id': 'user_mira',
      'push_enabled': 1,
      'flight_changes': 1,
      'assistance_updates': 1,
      'delay_predictions': 1,
    });

    // 3. Trips (Upcoming: Mira JY 214, Samer JY 214; Past: JY 215; Cancelled: JY 219)
    batch.insert('trips', {
      'id': 'trip_jy214_mira',
      'flight_number': 'JY 214',
      'airline': 'Journey Air',
      'booking_ref': 'ABC123',
      'passenger_name': 'Mira Saleh',
      'is_managed': 0,
      'origin_code': 'DAM',
      'origin_city': 'Damascus',
      'destination_code': 'IST',
      'destination_city': 'Istanbul',
      'departure_date': '25 Dec',
      'scheduled_departure': '12:00',
      'scheduled_arrival': '14:00',
      'actual_arrival': '14:35',
      'status': 'Delayed 35 min',
      'category': 'upcoming',
      'delay_minutes': 35,
      'disruption_reason': 'Inbound aircraft turnaround and rain at IST',
    });

    batch.insert('trips', {
      'id': 'trip_jy214_samer',
      'flight_number': 'JY 214',
      'airline': 'Journey Air',
      'booking_ref': 'SAM412',
      'passenger_name': 'Samer Saleh',
      'is_managed': 1,
      'origin_code': 'DAM',
      'origin_city': 'Damascus',
      'destination_code': 'IST',
      'destination_city': 'Istanbul',
      'departure_date': '25 Dec',
      'scheduled_departure': '12:00',
      'scheduled_arrival': '14:00',
      'actual_arrival': '14:35',
      'status': 'Delayed 35 min',
      'category': 'upcoming',
      'delay_minutes': 35,
      'disruption_reason': 'Inbound aircraft turnaround and rain at IST',
    });

    batch.insert('trips', {
      'id': 'trip_jy215_mira',
      'flight_number': 'JY 215',
      'airline': 'Journey Air',
      'booking_ref': 'PST215',
      'passenger_name': 'Mira Saleh',
      'is_managed': 0,
      'origin_code': 'IST',
      'origin_city': 'Istanbul',
      'destination_code': 'DAM',
      'destination_city': 'Damascus',
      'departure_date': '04 Dec',
      'scheduled_departure': '11:55',
      'scheduled_arrival': '13:55',
      'actual_arrival': '13:55',
      'status': 'Arrived',
      'category': 'past',
      'delay_minutes': 0,
      'disruption_reason': null,
    });

    batch.insert('trips', {
      'id': 'trip_jy219_mira',
      'flight_number': 'JY 219',
      'airline': 'Journey Air',
      'booking_ref': 'CNL219',
      'passenger_name': 'Mira Saleh',
      'is_managed': 0,
      'origin_code': 'DAM',
      'origin_city': 'Damascus',
      'destination_code': 'IST',
      'destination_city': 'Istanbul',
      'departure_date': '17 Nov',
      'scheduled_departure': '11:30',
      'scheduled_arrival': '13:30',
      'actual_arrival': '--:--',
      'status': 'Cancelled',
      'category': 'cancelled',
      'delay_minutes': 0,
      'disruption_reason': 'Severe weather',
    });

    // 4. Flight History for JY 214
    batch.insert('flight_history', {
      'id': 'fh_1',
      'trip_id': 'trip_jy214_mira',
      'time_label': '10:05',
      'title': 'Official arrival revised to 14:35',
      'subtitle': 'Journey Air confirmed a 35 min delay due to weather at IST.',
      'sort_order': 1,
    });
    batch.insert('flight_history', {
      'id': 'fh_2',
      'trip_id': 'trip_jy214_mira',
      'time_label': '09:40',
      'title': 'Delay outlook raised to 80%',
      'subtitle':
          'Estimated delay 40 min. Partner assistance opened automatically.',
      'sort_order': 2,
    });
    batch.insert('flight_history', {
      'id': 'fh_3',
      'trip_id': 'trip_jy214_mira',
      'time_label': '08:00',
      'title': 'Scheduled on time',
      'subtitle': 'Departure 12:00 DAM · Scheduled arrival 14:00 IST.',
      'sort_order': 3,
    });

    // 5. Delay Predictions
    batch.insert('delay_predictions', {
      'trip_id': 'trip_jy214_mira',
      'estimated_delay_minutes': 40,
      'delay_probability': 80,
      'cancellation_probability': 10,
      'summary': 'High likelihood of delay >= 15 min due to rain and low visibility in Istanbul.',
      'updated_at': '25 Dec, 09:45',
    });
    batch.insert('delay_predictions', {
      'trip_id': 'trip_jy214_samer',
      'estimated_delay_minutes': 40,
      'delay_probability': 80,
      'cancellation_probability': 10,
      'summary': 'High likelihood of delay >= 15 min due to rain and low visibility in Istanbul.',
      'updated_at': '25 Dec, 09:45',
    });

    // 6. Airport Weather Reports
    batch.insert('weather_reports', {
      'id': 'wx_ist',
      'trip_id': 'trip_jy214_mira',
      'airport_code': 'IST',
      'airport_name': 'Istanbul Airport',
      'temperature_c': 8,
      'condition': 'Light rain',
      'window_label': '13:00–15:00',
      'visibility_m': 2000,
      'wind_ms': 7,
      'issued_label': 'Issued 08:00',
    });
    batch.insert('weather_reports', {
      'id': 'wx_dam',
      'trip_id': 'trip_jy214_mira',
      'airport_code': 'DAM',
      'airport_name': 'Damascus International',
      'temperature_c': 16,
      'condition': 'Clear skies',
      'window_label': 'Current conditions',
      'visibility_m': 10000,
      'wind_ms': 3,
      'issued_label': 'Observed 09:45',
    });

    // 7. Hotel Bookings
    batch.insert('hotel_bookings', {
      'id': 'hotel_harbor_mira',
      'trip_id': 'trip_jy214_mira',
      'hotel_name': 'Harbor Hotel',
      'location': 'Karaköy, Istanbul',
      'address': '18 İskele Street, Karaköy, Istanbul',
      'reservation_ref': 'HT-84219',
      'check_in': '25 Dec',
      'check_out': '27 Dec',
      'nights': 2,
      'guest_role': 'Guest',
      'is_shared': 1,
      'status': 'Confirmed',
      'late_arrival_time': '16:30',
      'late_arrival_status': 'Accepted',
    });

    // 8. Transfer Bookings
    batch.insert('transfer_bookings', {
      'id': 'tr_city_mira',
      'trip_id': 'trip_jy214_mira',
      'provider_name': 'City Transfer',
      'booking_ref': 'TR-402',
      'vehicle_ref': 'CT-31',
      'pickup_time': '15:30',
      'original_pickup_time': '14:30',
      'pickup_location': 'Arrivals Exit 2, IST',
      'dropoff_location': 'Harbor Hotel, Karaköy',
      'status': 'Confirmed',
      'request_status': 'Pending',
      'is_shared': 0,
    });
    batch.insert('transfer_bookings', {
      'id': 'tr_city_samer',
      'trip_id': 'trip_jy214_samer',
      'provider_name': 'City Transfer',
      'booking_ref': 'TR-403',
      'vehicle_ref': 'CT-32',
      'pickup_time': '15:00',
      'original_pickup_time': '15:00',
      'pickup_location': 'Arrivals Exit 2, IST',
      'dropoff_location': 'Harbor Hotel, Karaköy',
      'status': 'Confirmed',
      'request_status': 'Confirmed',
      'is_shared': 1,
    });
    batch.insert('transfer_bookings', {
      'id': 'tr_express_cancel',
      'trip_id': 'trip_jy219_mira',
      'provider_name': 'Airport Express',
      'booking_ref': 'TR-149',
      'vehicle_ref': 'AE-14',
      'pickup_time': '14:30',
      'original_pickup_time': '14:30',
      'pickup_location': 'Arrivals Exit 2, IST',
      'dropoff_location': 'Harbor Hotel, Karaköy',
      'status': 'Action needed',
      'request_status': 'Open',
      'is_shared': 0,
    });

    // 9. Assistance Cases
    batch.insert('assistance_cases', {
      'id': 'case_jy214_delay',
      'trip_id': 'trip_jy214_mira',
      'title': 'Possible flight delay',
      'trigger_source': 'Triggered by delay prediction',
      'status': 'In progress',
      'summary': 'AeroLink contacted Harbor Hotel and City Transfer to adjust your arrival schedule.',
      'created_label': '25 Dec, 09:42',
      'is_cancellation': 0,
    });
    batch.insert('assistance_cases', {
      'id': 'case_jy219_cancel',
      'trip_id': 'trip_jy219_mira',
      'title': 'Flight cancellation',
      'trigger_source': 'Severe weather · JY 219',
      'status': 'Action needed',
      'summary': 'Your flight JY 219 on 17 Nov was cancelled. Choose to reschedule or cancel your Airport Express pickup.',
      'created_label': '17 Nov, 11:30',
      'is_cancellation': 1,
    });

    // 10. Partner Requests
    batch.insert('partner_requests', {
      'id': 'req_hotel_late',
      'case_id': 'case_jy214_delay',
      'trip_id': 'trip_jy214_mira',
      'partner_type': 'Hotel',
      'partner_name': 'Harbor Hotel',
      'reference_code': 'HT-84219',
      'title': 'Late arrival',
      'original_value': '15:00',
      'requested_value': '16:30',
      'action_type': 'Late arrival',
      'status': 'Accepted',
      'updated_label': '25 Dec, 09:58',
      'details': 'Harbor Hotel confirmed your room will be held for late check-in at 16:30.',
    });
    batch.insert('partner_requests', {
      'id': 'req_pickup_change',
      'case_id': 'case_jy214_delay',
      'trip_id': 'trip_jy214_mira',
      'partner_type': 'Transfer',
      'partner_name': 'City Transfer',
      'reference_code': 'TR-402',
      'title': 'Pickup change',
      'original_value': '14:30',
      'requested_value': '15:30',
      'action_type': 'Reschedule',
      'status': 'Pending',
      'updated_label': '25 Dec, 10:02',
      'details': 'Requested moving pickup from 14:30 to 15:30 at Arrivals Exit 2 (Vehicle CT-31 / CT-33).',
    });

    // 11. Update Messages
    batch.insert('update_messages', {
      'id': 'msg_pickup_confirmed',
      'trip_id': 'trip_jy214_mira',
      'flight_number': 'JY 214',
      'title': 'Pickup confirmed for 15:30',
      'body': 'City Transfer confirmed your revised pickup at Arrivals Exit 2 for 15:30 (Vehicle CT-33).',
      'category': 'Transfer',
      'timestamp_label': '25 Dec, 10:15',
      'channel_label': 'In-app alert',
      'is_read': 0,
      'related_request_id': 'req_pickup_change',
      'icon_type': 'transfer',
    });
    batch.insert('update_messages', {
      'id': 'msg_hotel_accepted',
      'trip_id': 'trip_jy214_mira',
      'flight_number': 'JY 214',
      'title': 'Late arrival accepted',
      'body': 'Harbor Hotel (HT-84219) confirmed late check-in for 16:30 with no extra fee.',
      'category': 'Hotel',
      'timestamp_label': '25 Dec, 09:58',
      'channel_label': 'Partner confirmation',
      'is_read': 0,
      'related_request_id': 'req_hotel_late',
      'icon_type': 'hotel',
    });
    batch.insert('update_messages', {
      'id': 'msg_pickup_sent',
      'trip_id': 'trip_jy214_mira',
      'flight_number': 'JY 214',
      'title': 'Pickup request sent',
      'body': 'AeroLink sent a pickup change request (14:30 → 15:30) to City Transfer for booking TR-402.',
      'category': 'Assistance',
      'timestamp_label': '25 Dec, 09:44',
      'channel_label': 'Assistance update',
      'is_read': 1,
      'related_request_id': 'req_pickup_change',
      'icon_type': 'clock',
    });

    // 12. Booking Access (Shared by me & Managing for others)
    batch.insert('booking_access', {
      'id': 'acc_shared_samer',
      'trip_id': 'trip_jy214_mira',
      'flight_number': 'JY 214',
      'traveler_name': 'Mira Saleh',
      'masked_email': 's•••@example.com',
      'recipient_email': 'samer@example.com',
      'direction': 'shared_by_me',
      'status': 'Active',
      'permissions_summary':
          'Can view flight status, hotel, and transfer updates for JY 214.',
    });
    batch.insert('booking_access', {
      'id': 'acc_managing_samer',
      'trip_id': 'trip_jy214_samer',
      'flight_number': 'JY 214',
      'traveler_name': 'Samer Saleh',
      'masked_email': 'samer@example.com',
      'recipient_email': 'mira@example.com',
      'direction': 'managing_for_others',
      'status': 'Active',
      'permissions_summary': 'You can view and coordinate travel services for Samer Saleh on JY 214.',
    });

    await batch.commit(noResult: true);
  }
}
