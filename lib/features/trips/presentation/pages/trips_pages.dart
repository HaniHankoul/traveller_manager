import 'package:liquid_glass_widgets/liquid_glass_widgets.dart';
import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:traveller_manager/core/theme/app_colors.dart';
import 'package:traveller_manager/core/widgets/aero_widgets.dart';
import 'package:traveller_manager/core/widgets/liquid_glass_container.dart';
import 'package:traveller_manager/features/assistance/presentation/pages/assistance_pages.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:traveller_manager/features/services/presentation/bloc/services_bloc.dart';
import 'package:traveller_manager/features/services/presentation/pages/service_pages.dart';
import 'package:traveller_manager/features/trips/domain/entities/trip_entities.dart';
import 'package:traveller_manager/features/trips/presentation/bloc/trips_bloc.dart';
import 'package:traveller_manager/features/trips/presentation/bloc/trips_event.dart';
import 'package:traveller_manager/features/trips/presentation/bloc/trips_state.dart';
import 'package:traveller_manager/features/trips/presentation/widgets/flight_ticket_card.dart';

/// 05 Home Screen & 05B Offline State
class HomePage extends StatelessWidget {
  final VoidCallback onOpenTripsTab;

  const HomePage({super.key, required this.onOpenTripsTab});

  @override
  Widget build(BuildContext context) {
    final user = context.watch<AuthBloc>().state.user;
    final firstName = user?.firstName ?? 'Mira';

    return BlocBuilder<TripsBloc, TripsState>(
      builder: (context, tripsState) {
        if (tripsState.isOffline) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 16, 18, 110),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Home',
                  style: TextStyle(
                    fontSize: 30,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 28),
                AeroEmptyStateCard(
                  icon: Icons.wifi_off_rounded,
                  title: 'You’re offline',
                  subtitle: 'Live flight updates are paused, but your saved trips remain available.',
                  primaryLabel: 'Retry',
                  onPrimary: () {
                    context.read<TripsBloc>().add(
                      const TripsOfflineToggled(false),
                    );
                    showAeroToast(context, 'Your itinerary is up to date.');
                  },
                  secondaryLabel: 'View saved trips',
                  onSecondary: () {
                    context.read<TripsBloc>().add(
                      const TripsOfflineToggled(false),
                    );
                    onOpenTripsTab();
                  },
                ),
              ],
            ),
          );
        }

        final primary = tripsState.primaryUpcomingTrip;
        final prediction = tripsState.selectedDetail?.prediction;
        final servicesState = context.watch<ServicesBloc>().state;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Friday, 25 December',
                        style: TextStyle(
                          fontSize: 13.5,
                          fontWeight: FontWeight.w600,
                          color: AppColors.textSecondary,
                        ),
                      ),
                      const SizedBox(height: 2),
                      Text(
                        'Good morning, $firstName',
                        style: const TextStyle(
                          fontSize: 28,
                          fontWeight: FontWeight.w800,
                          color: AppColors.textPrimary,
                          letterSpacing: -0.7,
                        ),
                      ),
                    ],
                  ),
                  AeroCircleIconButton(
                    icon: Icons.wifi_off_rounded,
                    tooltip: 'Preview offline mode',
                    onTap: () => context.read<TripsBloc>().add(
                      const TripsOfflineToggled(true),
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 16),
              if (primary != null) ...[
                FlightTicketCard(
                  trip: primary,
                  onTap: () {
                    context.read<TripsBloc>().add(
                      TripDetailRequested(primary.id),
                    );
                    context.read<ServicesBloc>().add(
                      ServicesLoadForTrip(primary.id),
                    );
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => TripDetailPage(trip: primary),
                      ),
                    );
                  },
                ),
                const SizedBox(height: 14),
                LiquidGlassContainer(
                  borderRadius: 26,
                  padding: const EdgeInsets.all(18),
                  onTap: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => DelayOutlookPage(
                          trip: primary,
                          prediction: prediction,
                          weather:
                              tripsState.selectedDetail?.weather ?? const [],
                        ),
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      AeroDelayRing(
                        percentage: prediction?.delayProbability ?? 80,
                        size: 74,
                      ),
                      const SizedBox(width: 16),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Delay outlook',
                              style: TextStyle(
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                                color: AppColors.textSecondary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            Text(
                              '${prediction?.estimatedDelayMinutes ?? 40} min estimated delay',
                              style: const TextStyle(
                                fontSize: 17,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const SizedBox(height: 3),
                            const Text(
                              'Rain expected in Istanbul · Tap for details',
                              style: TextStyle(
                                fontSize: 12.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const Icon(
                        Icons.chevron_right_rounded,
                        color: AppColors.textMuted,
                      ),
                    ],
                  ),
                ),
                const AeroSectionHeader(title: 'Travel services'),
                LiquidGlassContainer(
                  borderRadius: 26,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      AeroListRow(
                        icon: Icons.bed_rounded,
                        title:
                            servicesState.bundle.hotel?.hotelName ??
                            'Harbor Hotel',
                        subtitle: 'Karaköy, Istanbul · Late arrival 16:30',
                        trailing: const AeroPillBadge(
                          label: 'Confirmed',
                          tone: AeroPillTone.ok,
                        ),
                        onTap: () {
                          final hotel = servicesState.bundle.hotel;
                          if (hotel != null) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => HotelDetailPage(
                                  hotel: hotel,
                                  tripId: primary.id,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                      const Divider(height: 1),
                      AeroListRow(
                        icon: Icons.directions_car_filled_rounded,
                        title:
                            servicesState.bundle.transfer?.providerName ??
                            'Airport pickup',
                        subtitle:
                            '${servicesState.bundle.transfer?.pickupTime ?? '15:30'} · Arrivals Exit 2',
                        trailing: AeroPillBadge.fromStatus(
                          servicesState.bundle.transfer?.requestStatus ??
                              'Pending',
                        ),
                        onTap: () {
                          final tr = servicesState.bundle.transfer;
                          if (tr != null) {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => TransferDetailPage(
                                  transfer: tr,
                                  tripId: primary.id,
                                ),
                              ),
                            );
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ],
            ],
          ),
        );
      },
    );
  }
}

/// 06 Trips Tab (06 Upcoming, 06B Cancelled, 06C Past, 06D Empty)
class TripsPage extends StatelessWidget {
  const TripsPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<TripsBloc, TripsState>(
      builder: (context, state) {
        final filtered = state.filteredTrips;

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Trips',
                    style: TextStyle(
                      fontSize: 30,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.7,
                    ),
                  ),
                  AeroCircleIconButton(
                    icon: Icons.add_rounded,
                    tooltip: 'Link a booking',
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => const LinkBookingPage(),
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 12),
              AeroSegmentedControl<String>(
                items: const [
                  ('upcoming', 'Upcoming'),
                  ('past', 'Past'),
                  ('cancelled', 'Cancelled'),
                ],
                selected: state.selectedCategory,
                onChanged: (cat) =>
                    context.read<TripsBloc>().add(TripsCategoryChanged(cat)),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  for (final label in ['All', 'My trips', 'Managing']) ...[
                    AeroFilterChip(
                      label: label,
                      selected: state.ownershipFilter == label,
                      onTap: () => context.read<TripsBloc>().add(
                        TripsOwnershipFilterChanged(label),
                      ),
                    ),
                    const SizedBox(width: 8),
                  ],
                ],
              ),
              const SizedBox(height: 16),
              if (filtered.isEmpty)
                AeroEmptyStateCard(
                  icon: Icons.luggage_rounded,
                  title: 'No trips here',
                  subtitle: 'Link an airline booking to start tracking delays, hotel stays, and airport transfers.',
                  primaryLabel: 'Link booking',
                  onPrimary: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const LinkBookingPage(),
                      ),
                    );
                  },
                  secondaryLabel: 'Refresh',
                  onSecondary: () {
                    context.read<TripsBloc>().add(const TripsLoadRequested());
                    showAeroToast(context, 'Trips refreshed.');
                  },
                )
              else
                Column(
                  children: [
                    for (final trip in filtered) ...[
                      FlightTicketCard(
                        trip: trip,
                        onTap: () {
                          context.read<TripsBloc>().add(
                            TripDetailRequested(trip.id),
                          );
                          context.read<ServicesBloc>().add(
                            ServicesLoadForTrip(trip.id),
                          );
                          Navigator.of(context).push(
                            MaterialPageRoute(
                              builder: (_) => TripDetailPage(trip: trip),
                            ),
                          );
                        },
                      ),
                      const SizedBox(height: 14),
                    ],
                  ],
                ),
            ],
          ),
        );
      },
    );
  }
}

/// 09 Trip Details (09B Revised, 09C Arrived, 09D Managed, 09E Cancelled, 09F On time)
class TripDetailPage extends StatefulWidget {
  final TripEntity trip;
  const TripDetailPage({super.key, required this.trip});

  @override
  State<TripDetailPage> createState() => _TripDetailPageState();
}

class _TripDetailPageState extends State<TripDetailPage> {
  bool _revealRef = false;

  @override
  void initState() {
    super.initState();
    context.read<TripsBloc>().add(TripDetailRequested(widget.trip.id));
    context.read<ServicesBloc>().add(ServicesLoadForTrip(widget.trip.id));
  }

  @override
  Widget build(BuildContext context) {
    final trip = widget.trip;
    final detail = context.watch<TripsBloc>().state.selectedDetail;
    final services = context.watch<ServicesBloc>().state.bundle;

    return AeroScaffold(
      topBar: AeroGlassBackBar(
        title: trip.isManaged ? 'Managing trip' : 'Trip details',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 6, 18, 32),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      trip.passengerName,
                      style: const TextStyle(
                        fontSize: 22,
                        fontWeight: FontWeight.w800,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    Text(
                      '${trip.originCity} to ${trip.destinationCity} · ${trip.departureDate}',
                      style: const TextStyle(
                        fontSize: 13.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                if (trip.isManaged)
                  const AeroPillBadge(
                    label: 'Shared access',
                    tone: AeroPillTone.info,
                  ),
              ],
            ),
            const SizedBox(height: 14),
            FlightTicketCard(
              trip: trip,
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(
                    builder: (_) => FlightUpdatesPage(
                      trip: trip,
                      history: detail?.history ?? const [],
                    ),
                  ),
                );
              },
            ),
            const SizedBox(height: 14),
            LiquidGlassContainer(
              borderRadius: 24,
              padding: const EdgeInsets.symmetric(horizontal: 18, vertical: 6),
              child: Column(
                children: [
                  AeroKeyValueRow(
                    label: 'Booking reference',
                    value: _revealRef ? trip.bookingRef : trip.maskedBookingRef,
                    trailing: GestureDetector(
                      onTap: () => setState(() => _revealRef = !_revealRef),
                      child: Icon(
                        _revealRef
                            ? Icons.visibility_off_outlined
                            : Icons.visibility_outlined,
                        size: 19,
                        color: AppColors.cobalt,
                      ),
                    ),
                  ),
                  if (trip.disruptionReason != null) ...[
                    const Divider(height: 1),
                    AeroKeyValueRow(
                      label: trip.isCancelled
                          ? 'Cancellation reason'
                          : 'Update note',
                      value: trip.disruptionReason!,
                    ),
                  ],
                ],
              ),
            ),
            if (!trip.isCancelled && !trip.isPast) ...[
              const AeroSectionHeader(title: 'Flight intelligence'),
              LiquidGlassContainer(
                borderRadius: 26,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Column(
                  children: [
                    AeroListRow(
                      icon: Icons.flight_takeoff_rounded,
                      title: 'Flight updates',
                      subtitle: trip.isDelayed
                          ? 'Official arrival ${trip.actualArrival} (${trip.delayMinutes} min delayed)'
                          : 'Operating on schedule',
                      showChevron: true,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => FlightUpdatesPage(
                              trip: trip,
                              history: detail?.history ?? const [],
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    AeroListRow(
                      icon: Icons.insights_rounded,
                      iconBg: AppColors.warningBg,
                      iconColor: AppColors.warning,
                      title: 'Delay outlook',
                      subtitle: detail?.prediction != null
                          ? '${detail!.prediction!.delayProbability}% chance · ~${detail.prediction!.estimatedDelayMinutes} min'
                          : 'On time · Low delay risk',
                      showChevron: true,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => DelayOutlookPage(
                              trip: trip,
                              prediction: detail?.prediction,
                              weather: detail?.weather ?? const [],
                            ),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
            ],
            AeroSectionHeader(
              title: 'Linked services',
              actionLabel: trip.isManaged ? null : '+ Link service',
              onAction: trip.isManaged
                  ? null
                  : () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => LinkServicePage(
                            tripId: trip.id,
                            tripSubtitle:
                                '${trip.passengerName} · ${trip.flightNumber} · ${trip.departureDate}',
                          ),
                        ),
                      );
                    },
            ),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  if (services.hotel != null) ...[
                    AeroListRow(
                      icon: Icons.bed_rounded,
                      title: services.hotel!.hotelName,
                      subtitle:
                          '${services.hotel!.checkIn} – ${services.hotel!.checkOut} · ${services.hotel!.reservationRef}',
                      trailing: AeroPillBadge.fromStatus(
                        services.hotel!.status,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => HotelDetailPage(
                              hotel: services.hotel!,
                              tripId: trip.id,
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                  ],
                  if (services.transfer != null) ...[
                    AeroListRow(
                      icon: Icons.directions_car_filled_rounded,
                      title: services.transfer!.providerName,
                      subtitle:
                          '${services.transfer!.pickupTime} · ${services.transfer!.bookingRef}',
                      trailing: AeroPillBadge.fromStatus(
                        services.transfer!.status,
                      ),
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => TransferDetailPage(
                              transfer: services.transfer!,
                              tripId: trip.id,
                              isCancelledTrip: trip.isCancelled,
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                  ],
                  for (final ls in services.linkedServices) ...[
                    AeroListRow(
                      icon: ls.serviceType == 'Hotel'
                          ? Icons.hotel_rounded
                          : Icons.local_taxi_rounded,
                      title: ls.providerName,
                      subtitle: '${ls.serviceType} · ${ls.reservationRef}',
                      trailing: AeroPillBadge.fromStatus(ls.status),
                    ),
                    const Divider(height: 1),
                  ],
                  AeroListRow(
                    icon: Icons.support_agent_rounded,
                    iconBg: trip.isCancelled
                        ? AppColors.dangerBg
                        : AppColors.infoBg,
                    iconColor: trip.isCancelled
                        ? AppColors.danger
                        : AppColors.cobalt,
                    title: trip.isCancelled
                        ? 'Cancellation assistance'
                        : 'Assistance',
                    subtitle: trip.isCancelled
                        ? 'Reschedule or cancel airport pickup'
                        : 'Partner requests & case updates',
                    showChevron: true,
                    onTap: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => AssistanceListPage(
                            tripId: trip.id,
                            flightTitle: 'Flight ${trip.flightNumber}',
                            subtitle:
                                '${trip.passengerName} · ${trip.departureDate} · ${trip.originCity} to ${trip.destinationCity}',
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

/// 10 Flight Updates & History Screen
class FlightUpdatesPage extends StatefulWidget {
  final TripEntity trip;
  final List<FlightHistoryEventEntity> history;

  const FlightUpdatesPage({
    super.key,
    required this.trip,
    required this.history,
  });

  @override
  State<FlightUpdatesPage> createState() => _FlightUpdatesPageState();
}

class _FlightUpdatesPageState extends State<FlightUpdatesPage> {
  bool _refreshing = false;

  Future<void> _refresh() async {
    setState(() => _refreshing = true);
    await Future.delayed(const Duration(milliseconds: 500));
    if (!mounted) return;
    setState(() => _refreshing = false);
    showAeroToast(context, 'Flight ${widget.trip.flightNumber} is up to date.');
  }

  @override
  Widget build(BuildContext context) {
    final t = widget.trip;
    return AeroScaffold(
      topBar: AeroGlassBackBar(
        title: 'Flight updates',
        trailing: AeroCircleIconButton(
          icon: _refreshing
              ? Icons.hourglass_top_rounded
              : Icons.refresh_rounded,
          tooltip: 'Check for new updates',
          onTap: _refresh,
        ),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              t.flightNumber,
              style: const TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            Text(
              '${t.originCity} (${t.originCode}) to ${t.destinationCity} (${t.destinationCode}) · ${t.departureDate}',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 14),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  AeroKeyValueRow(
                    label: 'Scheduled arrival',
                    value: t.scheduledArrival,
                  ),
                  const Divider(height: 1),
                  AeroKeyValueRow(
                    label: 'Official arrival',
                    value: t.actualArrival,
                  ),
                  const Divider(height: 1),
                  AeroKeyValueRow(label: 'Status', value: t.status),
                ],
              ),
            ),
            const AeroSectionHeader(title: 'Flight history'),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: widget.history.isEmpty
                  ? const Text(
                      'No schedule revisions recorded.',
                      style: TextStyle(color: AppColors.textSecondary),
                    )
                  : Column(
                      children: [
                        for (int i = 0; i < widget.history.length; i++) ...[
                          if (i > 0) const Divider(height: 20),
                          Row(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              SizedBox(
                                width: 50,
                                child: Text(
                                  widget.history[i].timeLabel,
                                  style: const TextStyle(
                                    fontSize: 13,
                                    fontWeight: FontWeight.w700,
                                    color: AppColors.cobalt,
                                  ),
                                ),
                              ),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      widget.history[i].title,
                                      style: const TextStyle(
                                        fontSize: 14.5,
                                        fontWeight: FontWeight.w700,
                                        color: AppColors.textPrimary,
                                      ),
                                    ),
                                    const SizedBox(height: 3),
                                    Text(
                                      widget.history[i].subtitle,
                                      style: const TextStyle(
                                        fontSize: 13,
                                        color: AppColors.textSecondary,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],
                          ),
                        ],
                      ],
                    ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 11 Delay Outlook Screen
class DelayOutlookPage extends StatelessWidget {
  final TripEntity trip;
  final DelayPredictionEntity? prediction;
  final List<WeatherReportEntity> weather;

  const DelayOutlookPage({
    super.key,
    required this.trip,
    required this.prediction,
    required this.weather,
  });

  @override
  Widget build(BuildContext context) {
    final est = prediction?.estimatedDelayMinutes ?? 40;
    final prob = prediction?.delayProbability ?? 80;
    final cancelProb = prediction?.cancellationProbability ?? 10;

    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Delay outlook'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  '${trip.flightNumber} · ${trip.originCode} → ${trip.destinationCode}',
                  style: const TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                AeroPillBadge(
                  label: '$prob% risk',
                  tone: prob >= 50 ? AeroPillTone.wait : AeroPillTone.ok,
                ),
              ],
            ),
            const SizedBox(height: 14),
            LiquidGlassContainer(
              borderRadius: 28,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  Row(
                    children: [
                      AeroDelayRing(percentage: prob, size: 96),
                      const SizedBox(width: 18),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              '$est min',
                              style: const TextStyle(
                                fontSize: 30,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            const Text(
                              'Estimated arrival delay',
                              style: TextStyle(
                                fontSize: 13.5,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 16),
                  const Divider(height: 1),
                  AeroKeyValueRow(label: 'Delay >= 15 min', value: '$prob%'),
                  const Divider(height: 1),
                  AeroKeyValueRow(
                    label: 'Cancellation risk',
                    value: '$cancelProb%',
                  ),
                  const Divider(height: 1),
                  AeroKeyValueRow(
                    label: 'Updated',
                    value: prediction?.updatedAt ?? '25 Dec, 09:45',
                  ),
                ],
              ),
            ),
            const AeroSectionHeader(title: 'Airport weather'),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 6),
              child: Column(
                children: [
                  for (int i = 0; i < weather.length; i++) ...[
                    if (i > 0) const Divider(height: 1),
                    AeroListRow(
                      icon: weather[i].condition.toLowerCase().contains('rain')
                          ? Icons.water_drop_rounded
                          : Icons.wb_sunny_rounded,
                      title:
                          '${weather[i].airportCode} · ${weather[i].temperatureC}°C',
                      subtitle:
                          '${weather[i].condition} · ${weather[i].windowLabel}',
                      showChevron: true,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                AirportWeatherPage(weather: weather),
                          ),
                        );
                      },
                    ),
                  ],
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 11B Airport Weather Screen
class AirportWeatherPage extends StatelessWidget {
  final List<WeatherReportEntity> weather;
  const AirportWeatherPage({super.key, required this.weather});

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Airport weather'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Along your route',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 4),
            const Text(
              '25 December · Local airport times',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 16),
            for (final w in weather) ...[
              LiquidGlassContainer(
                borderRadius: 26,
                padding: const EdgeInsets.all(18),
                margin: const EdgeInsets.only(bottom: 14),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              w.airportCode,
                              style: const TextStyle(
                                fontSize: 22,
                                fontWeight: FontWeight.w800,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              w.airportName,
                              style: const TextStyle(
                                fontSize: 13,
                                color: AppColors.textSecondary,
                              ),
                            ),
                          ],
                        ),
                        Text(
                          '${w.temperatureC}°',
                          style: const TextStyle(
                            fontSize: 32,
                            fontWeight: FontWeight.w800,
                            color: AppColors.cobalt,
                          ),
                        ),
                      ],
                    ),
                    const Divider(height: 20),
                    AeroKeyValueRow(label: 'Condition', value: w.condition),
                    const Divider(height: 1),
                    AeroKeyValueRow(label: 'Window', value: w.windowLabel),
                    const Divider(height: 1),
                    AeroKeyValueRow(
                      label: 'Visibility',
                      value: '${w.visibilityM} m',
                    ),
                    const Divider(height: 1),
                    AeroKeyValueRow(label: 'Wind', value: '${w.windMs} m/s'),
                    const Divider(height: 1),
                    AeroKeyValueRow(label: 'Report', value: w.issuedLabel),
                  ],
                ),
              ),
            ],
          ],
        ),
      ),
    );
  }
}

/// 07 Link Booking -> 07B Verify Booking -> 07C Review Booking -> 07D Linked
class LinkBookingPage extends StatefulWidget {
  const LinkBookingPage({super.key});

  @override
  State<LinkBookingPage> createState() => _LinkBookingPageState();
}

class _LinkBookingPageState extends State<LinkBookingPage> {
  final _airlineCtrl = TextEditingController(text: 'Journey Air');
  final _refCtrl = TextEditingController(text: 'ABC720');
  final _nameCtrl = TextEditingController(text: 'Mira Saleh');
  String? _error;

  @override
  void dispose() {
    _airlineCtrl.dispose();
    _refCtrl.dispose();
    _nameCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Link a booking'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Add your flight',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Enter the details exactly as they appear on your airline ticket.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  AeroGlassTextField(
                    label: 'Airline',
                    controller: _airlineCtrl,
                  ),
                  const SizedBox(height: 14),
                  AeroGlassTextField(
                    label: 'Booking reference',
                    controller: _refCtrl,
                  ),
                  const SizedBox(height: 14),
                  AeroGlassTextField(
                    label: 'Passenger name',
                    controller: _nameCtrl,
                    errorText: _error,
                  ),
                  const SizedBox(height: 20),
                  AeroPrimaryButton(
                    label: 'Find booking',
                    onPressed: () {
                      if (_airlineCtrl.text.trim().isEmpty ||
                          _refCtrl.text.trim().length < 5 ||
                          _nameCtrl.text.trim().isEmpty) {
                        setState(() => _error = 'Complete all booking fields.');
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => VerifyBookingPage(
                            airline: _airlineCtrl.text.trim(),
                            bookingRef: _refCtrl.text.trim().toUpperCase(),
                            passengerName: _nameCtrl.text.trim(),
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

/// 07B Verify Booking Code Screen
class VerifyBookingPage extends StatefulWidget {
  final String airline;
  final String bookingRef;
  final String passengerName;

  const VerifyBookingPage({
    super.key,
    required this.airline,
    required this.bookingRef,
    required this.passengerName,
  });

  @override
  State<VerifyBookingPage> createState() => _VerifyBookingPageState();
}

class _VerifyBookingPageState extends State<VerifyBookingPage> {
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
      topBar: const AeroGlassBackBar(title: 'Booking verification'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Confirm it’s you',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            Text(
              'Enter the 6-digit code sent to the contact email on ${widget.bookingRef}.',
              style: const TextStyle(
                fontSize: 14,
                color: AppColors.textSecondary,
              ),
            ),
            const SizedBox(height: 18),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  AeroGlassTextField(
                    label: 'Airline code',
                    controller: _codeCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    errorText: _error,
                  ),
                  const SizedBox(height: 18),
                  AeroPrimaryButton(
                    label: 'Verify booking',
                    onPressed: () {
                      if (_codeCtrl.text.trim().length != 6) {
                        setState(
                          () => _error = 'Enter the 6-digit airline code.',
                        );
                        return;
                      }
                      Navigator.of(context).pushReplacement(
                        MaterialPageRoute(
                          builder: (_) => PreviewBookingPage(
                            airline: widget.airline,
                            bookingRef: widget.bookingRef,
                            passengerName: widget.passengerName,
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

/// 07C Review Booking & 07D Flight Linked Screen
class PreviewBookingPage extends StatefulWidget {
  final String airline;
  final String bookingRef;
  final String passengerName;

  const PreviewBookingPage({
    super.key,
    required this.airline,
    required this.bookingRef,
    required this.passengerName,
  });

  @override
  State<PreviewBookingPage> createState() => _PreviewBookingPageState();
}

class _PreviewBookingPageState extends State<PreviewBookingPage> {
  bool _linked = false;

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: AeroGlassBackBar(
        title: _linked ? 'Flight linked' : 'Review booking',
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          children: [
            AeroServiceHeader(
              icon: Icons.confirmation_number_outlined,
              iconColor: _linked ? AppColors.success : AppColors.cobalt,
              title: _linked ? 'JY 221 linked' : 'JY 221 · DAM → IST',
              subtitle: '29 Dec · 08:00 – 10:00 · ${widget.airline}',
              badge: AeroPillBadge(
                label: _linked ? 'Active' : 'Ready to link',
                tone: _linked ? AeroPillTone.ok : AeroPillTone.info,
              ),
            ),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  AeroKeyValueRow(
                    label: 'Passenger',
                    value: widget.passengerName,
                  ),
                  const Divider(height: 1),
                  AeroKeyValueRow(
                    label: 'Booking ref',
                    value: widget.bookingRef,
                  ),
                  const Divider(height: 1),
                  const AeroKeyValueRow(
                    label: 'Route',
                    value: 'Damascus → Istanbul',
                  ),
                  const Divider(height: 1),
                  const AeroKeyValueRow(
                    label: 'Schedule',
                    value: '29 Dec · 08:00 – 10:00',
                  ),
                ],
              ),
            ),
            const SizedBox(height: 20),
            if (!_linked)
              AeroPrimaryButton(
                label: 'Add to my trips',
                onPressed: () {
                  context.read<TripsBloc>().add(
                    TripLinkSubmitted(
                      airline: widget.airline,
                      bookingRef: widget.bookingRef,
                      passengerName: widget.passengerName,
                    ),
                  );
                  setState(() => _linked = true);
                  showAeroToast(context, 'JY 221 saved to SQLite.');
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
