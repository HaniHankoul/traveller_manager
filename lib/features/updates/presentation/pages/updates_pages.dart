import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:traveller_manager/core/theme/app_colors.dart';
import 'package:traveller_manager/core/widgets/aero_widgets.dart';
import 'package:traveller_manager/core/widgets/liquid_glass_container.dart';
import 'package:traveller_manager/features/updates/domain/entities/update_message_entity.dart';
import 'package:traveller_manager/features/updates/presentation/bloc/updates_bloc.dart';

/// 18 Updates Feed Tab
class UpdatesPage extends StatelessWidget {
  const UpdatesPage({super.key});

  IconData _iconFor(String type) {
    return switch (type) {
      'hotel' => Icons.bed_rounded,
      'transfer' => Icons.directions_car_filled_rounded,
      'clock' => Icons.schedule_rounded,
      _ => Icons.notifications_active_rounded,
    };
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<UpdatesBloc, UpdatesState>(
      builder: (context, state) {
        final items = state.filteredMessages;
        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Updates',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 12),
              Row(
                children: [
                  AeroFilterChip(
                    label: 'All trips',
                    selected: state.filter == 'All trips',
                    onTap: () => context.read<UpdatesBloc>().add(
                      const UpdatesFilterChanged('All trips'),
                    ),
                  ),
                  const SizedBox(width: 8),
                  AeroFilterChip(
                    label: 'JY 214',
                    selected: state.filter == 'JY 214',
                    onTap: () => context.read<UpdatesBloc>().add(
                      const UpdatesFilterChanged('JY 214'),
                    ),
                  ),
                ],
              ),
              const AeroSectionHeader(title: 'Today · 25 Dec'),
              if (items.isEmpty)
                const AeroEmptyStateCard(
                  icon: Icons.notifications_none_rounded,
                  title: 'All caught up',
                  subtitle: 'Flight and partner updates will appear here.',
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
                      for (int i = 0; i < items.length; i++) ...[
                        if (i > 0) const Divider(height: 1),
                        AeroListRow(
                          icon: _iconFor(items[i].iconType),
                          title: items[i].title,
                          subtitle:
                              '${items[i].flightNumber} · ${items[i].timestampLabel}',
                          trailing: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              if (!items[i].isRead)
                                Container(
                                  width: 8,
                                  height: 8,
                                  margin: const EdgeInsets.only(right: 6),
                                  decoration: const BoxDecoration(
                                    color: AppColors.cobalt,
                                    shape: BoxShape.circle,
                                  ),
                                ),
                              const Icon(
                                Icons.chevron_right_rounded,
                                size: 20,
                                color: AppColors.textMuted,
                              ),
                            ],
                          ),
                          onTap: () {
                            context.read<UpdatesBloc>().add(
                              UpdateMarkedRead(items[i].id),
                            );
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) =>
                                    MessageDetailPage(message: items[i]),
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
    );
  }
}

/// 19 / 19B / 19C / 19D Update Message Detail Screen
class MessageDetailPage extends StatelessWidget {
  final UpdateMessageEntity message;

  const MessageDetailPage({super.key, required this.message});

  @override
  Widget build(BuildContext context) {
    final icon = switch (message.iconType) {
      'hotel' => Icons.bed_rounded,
      'transfer' => Icons.directions_car_filled_rounded,
      'clock' => Icons.schedule_rounded,
      _ => Icons.notifications_active_rounded,
    };

    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Update'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
        child: Column(
          children: [
            AeroServiceHeader(
              icon: icon,
              title: message.title,
              subtitle: '${message.timestampLabel} · ${message.channelLabel}',
              badge: AeroPillBadge(label: message.category),
            ),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(20),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  AeroKeyValueRow(label: 'Flight', value: message.flightNumber),
                  const Divider(height: 1),
                  AeroKeyValueRow(
                    label: 'Channel',
                    value: message.channelLabel,
                  ),
                  const Divider(height: 18),
                  Text(
                    message.body,
                    style: const TextStyle(
                      fontSize: 15,
                      color: AppColors.textPrimary,
                      height: 1.5,
                    ),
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
