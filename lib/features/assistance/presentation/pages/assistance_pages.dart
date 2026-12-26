import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:traveller_manager/core/theme/app_colors.dart';
import 'package:traveller_manager/core/widgets/aero_widgets.dart';
import 'package:traveller_manager/core/widgets/liquid_glass_container.dart';
import 'package:traveller_manager/features/assistance/domain/entities/assistance_entities.dart';
import 'package:traveller_manager/features/assistance/presentation/bloc/assistance_bloc.dart';

/// 14 Assistance List Screen (Active & History)
class AssistanceListPage extends StatefulWidget {
  final String tripId;
  final String flightTitle;
  final String subtitle;

  const AssistanceListPage({
    super.key,
    required this.tripId,
    required this.flightTitle,
    required this.subtitle,
  });

  @override
  State<AssistanceListPage> createState() => _AssistanceListPageState();
}

class _AssistanceListPageState extends State<AssistanceListPage> {
  @override
  void initState() {
    super.initState();
    context.read<AssistanceBloc>().add(AssistanceLoadForTrip(widget.tripId));
  }

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Assistance'),
      body: BlocBuilder<AssistanceBloc, AssistanceState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  widget.flightTitle,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  widget.subtitle,
                  style: const TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const AeroSectionHeader(title: 'Active cases'),
                if (state.isLoading)
                  const Center(
                    child: Padding(
                      padding: EdgeInsets.all(24),
                      child: CircularProgressIndicator(),
                    ),
                  )
                else if (state.cases.isEmpty)
                  const AeroEmptyStateCard(
                    icon: Icons.support_agent_rounded,
                    title: 'No assistance cases',
                    subtitle: 'When delays or cancellations occur, AeroLink coordinates partners here.',
                  )
                else
                  LiquidGlassContainer(
                    borderRadius: 26,
                    padding: const EdgeInsets.symmetric(
                      horizontal: 16,
                      vertical: 6,
                    ),
                    child: Column(
                      children: [
                        for (int i = 0; i < state.cases.length; i++) ...[
                          if (i > 0) const Divider(height: 1),
                          AeroListRow(
                            icon: state.cases[i].isCancellation
                                ? Icons.warning_amber_rounded
                                : Icons.schedule_rounded,
                            iconBg: state.cases[i].isCancellation
                                ? AppColors.dangerBg
                                : AppColors.warningBg,
                            iconColor: state.cases[i].isCancellation
                                ? AppColors.danger
                                : AppColors.warning,
                            title: state.cases[i].title,
                            subtitle: state.cases[i].triggerSource,
                            trailing: AeroPillBadge.fromStatus(
                              state.cases[i].status,
                            ),
                            onTap: () {
                              Navigator.of(context).push(
                                MaterialPageRoute(
                                  builder: (_) => CaseDetailPage(
                                    assistanceCase: state.cases[i],
                                  ),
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
          );
        },
      ),
    );
  }
}

/// 15 Case Details & 15B Cancellation Case Screen
class CaseDetailPage extends StatefulWidget {
  final AssistanceCaseEntity assistanceCase;

  const CaseDetailPage({super.key, required this.assistanceCase});

  @override
  State<CaseDetailPage> createState() => _CaseDetailPageState();
}

class _CaseDetailPageState extends State<CaseDetailPage> {
  @override
  void initState() {
    super.initState();
    context.read<AssistanceBloc>().add(
      AssistanceLoadCaseRequests(widget.assistanceCase.id),
    );
  }

  @override
  Widget build(BuildContext context) {
    final c = widget.assistanceCase;
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Case details'),
      body: BlocBuilder<AssistanceBloc, AssistanceState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    AeroPillBadge.fromStatus(c.status),
                    Text(
                      c.createdLabel,
                      style: const TextStyle(
                        fontSize: 12.5,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Text(
                  c.title,
                  style: const TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                Text(
                  c.summary,
                  style: const TextStyle(
                    fontSize: 14.5,
                    color: AppColors.textSecondary,
                    height: 1.4,
                  ),
                ),
                const AeroSectionHeader(title: 'Partner requests'),
                LiquidGlassContainer(
                  borderRadius: 26,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: state.requests.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: Text(
                            'No partner requests recorded for this case yet.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : Column(
                          children: [
                            for (int i = 0; i < state.requests.length; i++) ...[
                              if (i > 0) const Divider(height: 1),
                              AeroListRow(
                                icon: state.requests[i].partnerType == 'Hotel'
                                    ? Icons.bed_rounded
                                    : Icons.directions_car_filled_rounded,
                                title: state.requests[i].partnerName,
                                subtitle:
                                    '${state.requests[i].title} · ${state.requests[i].originalValue} → ${state.requests[i].requestedValue}',
                                trailing: AeroPillBadge.fromStatus(
                                  state.requests[i].status,
                                ),
                                onTap: () {
                                  Navigator.of(context).push(
                                    MaterialPageRoute(
                                      builder: (_) => RequestDetailPage(
                                        request: state.requests[i],
                                      ),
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
          );
        },
      ),
    );
  }
}

/// 16 / 16B / 16C / 16D / 16E Partner Request Details Screen
class RequestDetailPage extends StatelessWidget {
  final PartnerRequestEntity request;

  const RequestDetailPage({super.key, required this.request});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AssistanceBloc, AssistanceState>(
      builder: (context, state) {
        final current = state.requests.firstWhere(
          (r) => r.id == request.id,
          orElse: () => request,
        );
        return AeroScaffold(
          topBar: const AeroGlassBackBar(title: 'Request details'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                AeroServiceHeader(
                  icon: current.partnerType == 'Hotel'
                      ? Icons.bed_rounded
                      : Icons.directions_car_filled_rounded,
                  title: current.title,
                  subtitle: '${current.partnerName} · ${current.referenceCode}',
                  badge: AeroPillBadge.fromStatus(current.status),
                ),
                LiquidGlassContainer(
                  borderRadius: 26,
                  padding: const EdgeInsets.all(18),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      AeroKeyValueRow(
                        label: 'Original',
                        value: current.originalValue,
                      ),
                      const Divider(height: 1),
                      AeroKeyValueRow(
                        label: 'Requested',
                        value: current.requestedValue,
                      ),
                      const Divider(height: 1),
                      AeroKeyValueRow(
                        label: 'Last update',
                        value: current.updatedLabel,
                      ),
                      const Divider(height: 16),
                      Text(
                        current.details,
                        style: const TextStyle(
                          fontSize: 14,
                          color: AppColors.textSecondary,
                          height: 1.45,
                        ),
                      ),
                    ],
                  ),
                ),
                const AeroSectionHeader(
                  title: 'Simulate partner response (local SQLite)',
                ),
                Row(
                  children: [
                    Expanded(
                      child: AeroSecondaryButton(
                        label: 'Accept',
                        textColor: AppColors.success,
                        onPressed: () {
                          context.read<AssistanceBloc>().add(
                            AssistanceUpdateRequestStatus(
                              requestId: current.id,
                              caseId: current.caseId,
                              status: 'Accepted',
                            ),
                          );
                          showAeroToast(
                            context,
                            'Marked as Accepted in SQLite.',
                          );
                        },
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: AeroDangerButton(
                        label: 'Decline',
                        onPressed: () {
                          context.read<AssistanceBloc>().add(
                            AssistanceUpdateRequestStatus(
                              requestId: current.id,
                              caseId: current.caseId,
                              status: 'Declined',
                            ),
                          );
                          showAeroToast(
                            context,
                            'Marked as Declined in SQLite.',
                          );
                        },
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}
