import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:traveller_manager/core/theme/app_colors.dart';
import 'package:traveller_manager/core/widgets/aero_widgets.dart';
import 'package:traveller_manager/core/widgets/liquid_glass_container.dart';
import 'package:traveller_manager/features/assistance/presentation/pages/assistance_pages.dart';
import 'package:traveller_manager/features/services/domain/entities/service_entities.dart';
import 'package:traveller_manager/features/services/presentation/bloc/services_bloc.dart';

/// 12 Hotel Details Screen
class HotelDetailPage extends StatelessWidget {
  final HotelBookingEntity hotel;
  final String tripId;

  const HotelDetailPage({super.key, required this.hotel, required this.tripId});

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Hotel details'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AeroServiceHeader(
              icon: Icons.bed_rounded,
              title: hotel.hotelName,
              subtitle: hotel.location,
              badge: AeroPillBadge.fromStatus(hotel.status),
            ),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 8),
              child: Column(
                children: [
                  AeroKeyValueRow(label: 'Check-in', value: hotel.checkIn),
                  const Divider(height: 1),
                  AeroKeyValueRow(label: 'Check-out', value: hotel.checkOut),
                  const Divider(height: 1),
                  AeroKeyValueRow(
                    label: 'Stay length',
                    value: '${hotel.nights} nights',
                  ),
                  const Divider(height: 1),
                  AeroKeyValueRow(label: 'Role', value: hotel.guestRole),
                  const Divider(height: 1),
                  AeroKeyValueRow(
                    label: 'Reservation',
                    value: hotel.reservationRef,
                  ),
                  const Divider(height: 1),
                  AeroKeyValueRow(label: 'Address', value: hotel.address),
                  if (hotel.isShared) ...[
                    const Divider(height: 1),
                    const AeroKeyValueRow(
                      label: 'Booking type',
                      value: 'Shared stay',
                    ),
                  ],
                ],
              ),
            ),
            if (hotel.lateArrivalTime != null) ...[
              const AeroSectionHeader(title: 'Arrival adjustment'),
              LiquidGlassContainer(
                borderRadius: 26,
                padding: const EdgeInsets.symmetric(
                  horizontal: 18,
                  vertical: 6,
                ),
                child: AeroListRow(
                  icon: Icons.schedule_rounded,
                  iconBg: AppColors.successBg,
                  iconColor: AppColors.success,
                  title: 'Late arrival · ${hotel.lateArrivalTime}',
                  subtitle: 'Harbor Hotel confirmed late check-in',
                  trailing: AeroPillBadge.fromStatus(
                    hotel.lateArrivalStatus ?? 'Accepted',
                  ),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => AssistanceListPage(
                          tripId: tripId,
                          flightTitle: 'Flight JY 214',
                          subtitle:
                              'Mira Saleh · 25 Dec · Damascus to Istanbul',
                        ),
                      ),
                    );
                  },
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 13 / 13B / 13C Airport Pickup / Shared Transfer Screen
class TransferDetailPage extends StatelessWidget {
  final TransferBookingEntity transfer;
  final String tripId;
  final bool isCancelledTrip;

  const TransferDetailPage({
    super.key,
    required this.transfer,
    required this.tripId,
    this.isCancelledTrip = false,
  });

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: AeroGlassBackBar(
        title: transfer.isShared ? 'Shared transfer' : 'Airport pickup',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            AeroServiceHeader(
              icon: Icons.directions_car_filled_rounded,
              title: transfer.providerName,
              subtitle:
                  '${transfer.bookingRef} · Vehicle ${transfer.vehicleRef}',
              badge: AeroPillBadge.fromStatus(transfer.status),
            ),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Scheduled pickup',
                        style: TextStyle(
                          fontSize: 13.5,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      Text(
                        transfer.pickupTime,
                        style: const TextStyle(
                          fontSize: 24,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                        ),
                      ),
                    ],
                  ),
                  if (transfer.pickupTime != transfer.originalPickupTime) ...[
                    const SizedBox(height: 4),
                    Text(
                      'Updated from original ${transfer.originalPickupTime} pickup',
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.cobalt,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ],
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  const SizedBox(height: 12),
                  _StopRow(
                    dotColor: AppColors.cobalt,
                    label: 'Pickup',
                    value: transfer.pickupLocation,
                  ),
                  const SizedBox(height: 12),
                  _StopRow(
                    dotColor: AppColors.success,
                    label: 'Drop-off',
                    value: transfer.dropoffLocation,
                  ),
                ],
              ),
            ),
            const AeroSectionHeader(title: 'Request status'),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: AeroListRow(
                icon: Icons.sync_alt_rounded,
                title: 'Pickup change request',
                subtitle:
                    '${transfer.originalPickupTime} → ${transfer.pickupTime}',
                trailing: AeroPillBadge.fromStatus(transfer.requestStatus),
                onTap: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TransferChangePage(
                        tripId: tripId,
                        transfer: transfer,
                      ),
                    ),
                  );
                },
              ),
            ),
            const SizedBox(height: 18),
            if (!transfer.isShared)
              AeroPrimaryButton(
                label: isCancelledTrip
                    ? 'Reschedule or cancel pickup'
                    : 'Request pickup change',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => TransferChangePage(
                        tripId: tripId,
                        transfer: transfer,
                      ),
                    ),
                  );
                },
              ),
          ],
        ),
      ),
    );
  }
}

class _StopRow extends StatelessWidget {
  final Color dotColor;
  final String label;
  final String value;

  const _StopRow({
    required this.dotColor,
    required this.label,
    required this.value,
  });

  @override
  Widget build(BuildContext context) {
    return Row(
      children: [
        Container(
          width: 10,
          height: 10,
          decoration: BoxDecoration(color: dotColor, shape: BoxShape.circle),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  fontSize: 12,
                  color: AppColors.textMuted,
                ),
              ),
              Text(
                value,
                style: const TextStyle(
                  fontSize: 14.5,
                  fontWeight: FontWeight.w700,
                  color: AppColors.textPrimary,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }
}

/// 08 Link Service -> 08B Verify Reservation -> 08C Linked Service
class LinkServicePage extends StatefulWidget {
  final String tripId;
  final String tripSubtitle;

  const LinkServicePage({
    super.key,
    required this.tripId,
    required this.tripSubtitle,
  });

  @override
  State<LinkServicePage> createState() => _LinkServicePageState();
}

class _LinkServicePageState extends State<LinkServicePage> {
  String _selectedType = 'Hotel';
  final _partnerCtrl = TextEditingController(text: 'Bosphorus Suites');
  final _refCtrl = TextEditingController(text: 'BS-91420');
  String? _error;

  @override
  void dispose() {
    _partnerCtrl.dispose();
    _refCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Link a service'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Existing reservation',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.5,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              widget.tripSubtitle,
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            AeroSegmentedControl<String>(
              items: const [('Hotel', 'Hotel'), ('Transfer', 'Transfer')],
              selected: _selectedType,
              onChanged: (val) => setState(() {
                _selectedType = val;
                if (val == 'Hotel') {
                  _partnerCtrl.text = 'Bosphorus Suites';
                  _refCtrl.text = 'BS-91420';
                } else {
                  _partnerCtrl.text = 'Istanbul Executive Ride';
                  _refCtrl.text = 'TR-885';
                }
              }),
            ),
            const SizedBox(height: 16),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  AeroGlassTextField(
                    label: _selectedType == 'Hotel'
                        ? 'Hotel name'
                        : 'Transfer provider',
                    controller: _partnerCtrl,
                  ),
                  const SizedBox(height: 14),
                  AeroGlassTextField(
                    label: 'Reservation reference',
                    controller: _refCtrl,
                    errorText: _error,
                  ),
                  const SizedBox(height: 20),
                  AeroPrimaryButton(
                    label: 'Continue',
                    onPressed: () {
                      if (_partnerCtrl.text.trim().isEmpty ||
                          _refCtrl.text.trim().isEmpty) {
                        setState(
                          () => _error = 'Enter both partner name and reservation reference.',
                        );
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => VerifyServicePage(
                            tripId: widget.tripId,
                            serviceType: _selectedType,
                            providerName: _partnerCtrl.text.trim(),
                            reservationRef: _refCtrl.text.trim(),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 08B Verify Reservation Screen
class VerifyServicePage extends StatefulWidget {
  final String tripId;
  final String serviceType;
  final String providerName;
  final String reservationRef;

  const VerifyServicePage({
    super.key,
    required this.tripId,
    required this.serviceType,
    required this.providerName,
    required this.reservationRef,
  });

  @override
  State<VerifyServicePage> createState() => _VerifyServicePageState();
}

class _VerifyServicePageState extends State<VerifyServicePage> {
  final _codeCtrl = TextEditingController(text: '042916');
  String? _error;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Verify reservation'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          children: [
            AeroServiceHeader(
              icon: widget.serviceType == 'Hotel'
                  ? Icons.hotel_rounded
                  : Icons.directions_car_rounded,
              title: widget.providerName,
              subtitle:
                  'Reference ${widget.reservationRef} · Enter provider code',
            ),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  AeroGlassTextField(
                    label: 'Provider verification code',
                    controller: _codeCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    errorText: _error,
                  ),
                  const SizedBox(height: 18),
                  AeroPrimaryButton(
                    label: 'Verify and link',
                    onPressed: () {
                      if (_codeCtrl.text.trim().length != 6) {
                        setState(() => _error = 'Enter the 6-digit code.');
                        return;
                      }
                      context.read<ServicesBloc>().add(
                        ServiceLinkSubmitted(
                          tripId: widget.tripId,
                          serviceType: widget.serviceType,
                          providerName: widget.providerName,
                          reservationRef: widget.reservationRef,
                        ),
                      );
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => LinkedServiceSuccessPage(
                            serviceType: widget.serviceType,
                            providerName: widget.providerName,
                            reservationRef: widget.reservationRef,
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 08C Linked Service Confirmation Screen
class LinkedServiceSuccessPage extends StatelessWidget {
  final String serviceType;
  final String providerName;
  final String reservationRef;

  const LinkedServiceSuccessPage({
    super.key,
    required this.serviceType,
    required this.providerName,
    required this.reservationRef,
  });

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Service details'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        child: Column(
          children: [
            AeroServiceHeader(
              icon: serviceType == 'Hotel'
                  ? Icons.hotel_rounded
                  : Icons.directions_car_rounded,
              title: providerName,
              subtitle: '$serviceType · $reservationRef',
              badge: const AeroPillBadge(
                label: 'Linked',
                tone: AeroPillTone.ok,
              ),
            ),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  AeroKeyValueRow(label: 'Service type', value: serviceType),
                  const Divider(height: 1),
                  AeroKeyValueRow(label: 'Provider', value: providerName),
                  const Divider(height: 1),
                  AeroKeyValueRow(
                    label: 'Reservation ref',
                    value: reservationRef,
                  ),
                  const Divider(height: 1),
                  const AeroKeyValueRow(
                    label: 'Monitoring',
                    value: 'Active with flight',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            AeroPrimaryButton(
              label: 'Back to trip',
              onPressed: () {
                Navigator.of(context).pop();
                Navigator.of(context).pop();
              },
            ),
          ],
        ),
      ),
    );
  }
}

/// 17 Change Pickup -> 17B Review Request -> 16D Submitted
class TransferChangePage extends StatefulWidget {
  final String tripId;
  final TransferBookingEntity transfer;

  const TransferChangePage({
    super.key,
    required this.tripId,
    required this.transfer,
  });

  @override
  State<TransferChangePage> createState() => _TransferChangePageState();
}

class _TransferChangePageState extends State<TransferChangePage> {
  String _action = 'Reschedule';
  final _dateCtrl = TextEditingController(text: '2026-11-17');
  final _timeCtrl = TextEditingController(text: '18:00');
  String? _error;

  @override
  void dispose() {
    _dateCtrl.dispose();
    _timeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Transfer request'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Request a change',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            Text(
              '${widget.transfer.providerName} · ${widget.transfer.bookingRef}',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 16),
            AeroSegmentedControl<String>(
              items: const [
                ('Reschedule', 'Reschedule'),
                ('Cancel', 'Cancel transfer'),
              ],
              selected: _action,
              onChanged: (v) => setState(() {
                _action = v;
                _error = null;
              }),
            ),
            const SizedBox(height: 16),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  AeroKeyValueRow(
                    label: 'Current pickup',
                    value:
                        '${widget.transfer.pickupTime} · ${widget.transfer.pickupLocation}',
                  ),
                  if (_action == 'Reschedule') ...[
                    const Divider(height: 20),
                    AeroGlassTextField(
                      label: 'New date (YYYY-MM-DD)',
                      controller: _dateCtrl,
                    ),
                    const SizedBox(height: 14),
                    AeroGlassTextField(
                      label: 'New pickup time (HH:MM)',
                      controller: _timeCtrl,
                      errorText: _error,
                    ),
                  ] else ...[
                    const Divider(height: 20),
                    const Text(
                      'We will notify the transfer partner to cancel this pickup without penalty due to flight disruption.',
                      style: TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textSecondary,
                        height: 1.4,
                      ),
                    ),
                  ],
                  const SizedBox(height: 20),
                  AeroPrimaryButton(
                    label: 'Review request',
                    onPressed: () {
                      if (_action == 'Reschedule') {
                        final dt = DateTime.tryParse(
                          '${_dateCtrl.text.trim()} ${_timeCtrl.text.trim()}:00',
                        );
                        if (dt == null) {
                          setState(
                            () => _error =
                                'Use valid YYYY-MM-DD date and HH:MM time.',
                          );
                          return;
                        }
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => ReviewTransferRequestPage(
                            tripId: widget.tripId,
                            transfer: widget.transfer,
                            actionType: _action,
                            requestedDate: _dateCtrl.text.trim(),
                            requestedTime: _timeCtrl.text.trim(),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 17B Review Transfer Request & 16D Submitted Screen
class ReviewTransferRequestPage extends StatefulWidget {
  final String tripId;
  final TransferBookingEntity transfer;
  final String actionType;
  final String requestedDate;
  final String requestedTime;

  const ReviewTransferRequestPage({
    super.key,
    required this.tripId,
    required this.transfer,
    required this.actionType,
    required this.requestedDate,
    required this.requestedTime,
  });

  @override
  State<ReviewTransferRequestPage> createState() =>
      _ReviewTransferRequestPageState();
}

class _ReviewTransferRequestPageState extends State<ReviewTransferRequestPage> {
  bool _submitted = false;

  @override
  Widget build(BuildContext context) {
    final isCancel = widget.actionType == 'Cancel';
    return AeroScaffold(
      topBar: AeroGlassBackBar(
        title: _submitted ? 'Request sent' : 'Review request',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          children: [
            AeroServiceHeader(
              icon: _submitted
                  ? Icons.check_circle_outline_rounded
                  : Icons.directions_car_filled_rounded,
              iconColor: _submitted ? AppColors.success : AppColors.cobalt,
              title: _submitted
                  ? 'Request submitted'
                  : (isCancel ? 'Cancel transfer?' : 'Confirm new pickup'),
              subtitle:
                  '${widget.transfer.providerName} · ${widget.transfer.bookingRef}',
              badge: AeroPillBadge(
                label: _submitted ? 'Submitted' : widget.actionType,
                tone: _submitted ? AeroPillTone.ok : AeroPillTone.wait,
              ),
            ),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  AeroKeyValueRow(
                    label: 'Partner',
                    value: widget.transfer.providerName,
                  ),
                  const Divider(height: 1),
                  AeroKeyValueRow(
                    label: 'Booking ref',
                    value: widget.transfer.bookingRef,
                  ),
                  const Divider(height: 1),
                  AeroKeyValueRow(
                    label: 'Requested action',
                    value: isCancel
                        ? 'Cancel pickup'
                        : '${widget.requestedDate} · ${widget.requestedTime}',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (!_submitted)
              AeroPrimaryButton(
                label: isCancel
                    ? 'Send cancellation request'
                    : 'Send reschedule request',
                onPressed: () {
                  context.read<ServicesBloc>().add(
                    TransferChangeSubmitted(
                      tripId: widget.tripId,
                      transferId: widget.transfer.id,
                      actionType: widget.actionType,
                      requestedDate: widget.requestedDate,
                      requestedTime: widget.requestedTime,
                    ),
                  );
                  setState(() => _submitted = true);
                  showAeroToast(
                    context,
                    'Request sent to ${widget.transfer.providerName}.',
                  );
                },
              )
            else
              AeroPrimaryButton(
                label: 'Done',
                onPressed: () {
                  Navigator.of(context).pop();
                  Navigator.of(context).pop();
                },
              ),
          ],
        ),
      ),
    );
  }
}
