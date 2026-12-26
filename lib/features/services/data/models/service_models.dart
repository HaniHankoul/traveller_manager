import 'package:traveller_manager/features/services/domain/entities/service_entities.dart';

class HotelBookingModel extends HotelBookingEntity {
  const HotelBookingModel({
    required super.id,
    required super.tripId,
    required super.hotelName,
    required super.location,
    required super.address,
    required super.reservationRef,
    required super.checkIn,
    required super.checkOut,
    required super.nights,
    required super.guestRole,
    required super.isShared,
    required super.status,
    super.lateArrivalTime,
    super.lateArrivalStatus,
  });

  factory HotelBookingModel.fromMap(Map<String, dynamic> map) {
    return HotelBookingModel(
      id: map['id'] as String,
      tripId: map['trip_id'] as String,
      hotelName: map['hotel_name'] as String,
      location: map['location'] as String,
      address: map['address'] as String,
      reservationRef: map['reservation_ref'] as String,
      checkIn: map['check_in'] as String,
      checkOut: map['check_out'] as String,
      nights: map['nights'] as int,
      guestRole: map['guest_role'] as String,
      isShared: (map['is_shared'] as int? ?? 0) == 1,
      status: map['status'] as String,
      lateArrivalTime: map['late_arrival_time'] as String?,
      lateArrivalStatus: map['late_arrival_status'] as String?,
    );
  }
}

class TransferBookingModel extends TransferBookingEntity {
  const TransferBookingModel({
    required super.id,
    required super.tripId,
    required super.providerName,
    required super.bookingRef,
    required super.vehicleRef,
    required super.pickupTime,
    required super.originalPickupTime,
    required super.pickupLocation,
    required super.dropoffLocation,
    required super.status,
    required super.requestStatus,
    required super.isShared,
  });

  factory TransferBookingModel.fromMap(Map<String, dynamic> map) {
    return TransferBookingModel(
      id: map['id'] as String,
      tripId: map['trip_id'] as String,
      providerName: map['provider_name'] as String,
      bookingRef: map['booking_ref'] as String,
      vehicleRef: map['vehicle_ref'] as String,
      pickupTime: map['pickup_time'] as String,
      originalPickupTime: map['original_pickup_time'] as String,
      pickupLocation: map['pickup_location'] as String,
      dropoffLocation: map['dropoff_location'] as String,
      status: map['status'] as String,
      requestStatus: map['request_status'] as String,
      isShared: (map['is_shared'] as int? ?? 0) == 1,
    );
  }
}

class LinkedServiceModel extends LinkedServiceEntity {
  const LinkedServiceModel({
    required super.id,
    required super.tripId,
    required super.serviceType,
    required super.providerName,
    required super.reservationRef,
    required super.status,
    required super.createdAt,
  });

  factory LinkedServiceModel.fromMap(Map<String, dynamic> map) {
    return LinkedServiceModel(
      id: map['id'] as String,
      tripId: map['trip_id'] as String,
      serviceType: map['service_type'] as String,
      providerName: map['provider_name'] as String,
      reservationRef: map['reservation_ref'] as String,
      status: map['status'] as String,
      createdAt: map['created_at'] as String,
    );
  }
}
