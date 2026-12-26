import 'package:equatable/equatable.dart';

class HotelBookingEntity extends Equatable {
  final String id;
  final String tripId;
  final String hotelName;
  final String location;
  final String address;
  final String reservationRef;
  final String checkIn;
  final String checkOut;
  final int nights;
  final String guestRole;
  final bool isShared;
  final String status;
  final String? lateArrivalTime;
  final String? lateArrivalStatus;

  const HotelBookingEntity({
    required this.id,
    required this.tripId,
    required this.hotelName,
    required this.location,
    required this.address,
    required this.reservationRef,
    required this.checkIn,
    required this.checkOut,
    required this.nights,
    required this.guestRole,
    required this.isShared,
    required this.status,
    this.lateArrivalTime,
    this.lateArrivalStatus,
  });

  @override
  List<Object?> get props => [
        id,
        tripId,
        hotelName,
        location,
        address,
        reservationRef,
        checkIn,
        checkOut,
        nights,
        guestRole,
        isShared,
        status,
        lateArrivalTime,
        lateArrivalStatus,
      ];
}

class TransferBookingEntity extends Equatable {
  final String id;
  final String tripId;
  final String providerName;
  final String bookingRef;
  final String vehicleRef;
  final String pickupTime;
  final String originalPickupTime;
  final String pickupLocation;
  final String dropoffLocation;
  final String status;
  final String requestStatus;
  final bool isShared;

  const TransferBookingEntity({
    required this.id,
    required this.tripId,
    required this.providerName,
    required this.bookingRef,
    required this.vehicleRef,
    required this.pickupTime,
    required this.originalPickupTime,
    required this.pickupLocation,
    required this.dropoffLocation,
    required this.status,
    required this.requestStatus,
    required this.isShared,
  });

  @override
  List<Object?> get props => [
        id,
        tripId,
        providerName,
        bookingRef,
        vehicleRef,
        pickupTime,
        originalPickupTime,
        pickupLocation,
        dropoffLocation,
        status,
        requestStatus,
        isShared,
      ];
}

class LinkedServiceEntity extends Equatable {
  final String id;
  final String tripId;
  final String serviceType; // Hotel | Transfer
  final String providerName;
  final String reservationRef;
  final String status;
  final String createdAt;

  const LinkedServiceEntity({
    required this.id,
    required this.tripId,
    required this.serviceType,
    required this.providerName,
    required this.reservationRef,
    required this.status,
    required this.createdAt,
  });

  @override
  List<Object?> get props => [id, tripId, serviceType, providerName, reservationRef, status, createdAt];
}

class TripServicesBundle extends Equatable {
  final HotelBookingEntity? hotel;
  final TransferBookingEntity? transfer;
  final List<LinkedServiceEntity> linkedServices;

  const TripServicesBundle({
    this.hotel,
    this.transfer,
    this.linkedServices = const [],
  });

  @override
  List<Object?> get props => [hotel, transfer, linkedServices];
}
