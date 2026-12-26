import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:material_ui/material_ui.dart';
import 'package:traveller_manager/core/theme/app_colors.dart';
import 'package:traveller_manager/core/widgets/aero_widgets.dart';
import 'package:traveller_manager/core/widgets/liquid_glass_container.dart';
import 'package:traveller_manager/features/account/domain/entities/account_entities.dart';
import 'package:traveller_manager/features/account/presentation/bloc/account_bloc.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_event.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_state.dart';

/// 22 Account Tab
class AccountPage extends StatelessWidget {
  const AccountPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<AuthBloc, AuthState>(
      builder: (context, authState) {
        final user = authState.user;
        final initials = user?.initials ?? 'MS';
        final fullName = user?.fullName ?? 'Mira Saleh';
        final email = user?.email ?? 'mira@example.com';
        final contactEmail = user?.contactEmail ?? email;
        final userId = user?.id ?? 'user_mira';

        return SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 12, 18, 110),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Account',
                style: TextStyle(
                  fontSize: 30,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                  letterSpacing: -0.7,
                ),
              ),
              const SizedBox(height: 14),
              LiquidGlassContainer(
                borderRadius: 28,
                padding: const EdgeInsets.all(18),
                child: Row(
                  children: [
                    Container(
                      width: 56,
                      height: 56,
                      decoration: const BoxDecoration(
                        shape: BoxShape.circle,
                        gradient: AppColors.primaryButtonGradient,
                      ),
                      child: Center(
                        child: Text(
                          initials,
                          style: const TextStyle(
                            color: AppColors.pureWhite,
                            fontSize: 20,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            fullName,
                            style: const TextStyle(
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              color: AppColors.textPrimary,
                            ),
                          ),
                          const SizedBox(height: 2),
                          Text(
                            email,
                            style: const TextStyle(
                              fontSize: 13.5,
                              color: AppColors.textSecondary,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const AeroSectionHeader(title: 'Preferences & access'),
              LiquidGlassContainer(
                borderRadius: 26,
                padding: const EdgeInsets.symmetric(
                  horizontal: 16,
                  vertical: 6,
                ),
                child: Column(
                  children: [
                    AeroListRow(
                      icon: Icons.mail_outline_rounded,
                      title: 'Contact email',
                      subtitle: contactEmail,
                      showChevron: true,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => EditContactPage(
                              userId: userId,
                              initialEmail: contactEmail,
                            ),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    AeroListRow(
                      icon: Icons.people_outline_rounded,
                      title: 'Booking access',
                      subtitle: 'Shared trips and permissions',
                      showChevron: true,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => const BookingAccessPage(),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    AeroListRow(
                      icon: Icons.notifications_none_rounded,
                      title: 'Notifications',
                      subtitle: 'Flight changes, assistance & predictions',
                      showChevron: true,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) =>
                                NotificationsPrefsPage(userId: userId),
                          ),
                        );
                      },
                    ),
                    const Divider(height: 1),
                    AeroListRow(
                      icon: Icons.lock_outline_rounded,
                      title: 'Change password',
                      subtitle: 'Update your sign-in password',
                      showChevron: true,
                      onTap: () {
                        Navigator.of(context).push(
                          MaterialPageRoute(
                            builder: (_) => ChangePasswordPage(userId: userId),
                          ),
                        );
                      },
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 18),
              AeroDangerButton(
                label: 'Sign out',
                onPressed: () {
                  Navigator.of(context).push(
                    MaterialPageRoute(
                      builder: (_) => SignOutConfirmPage(email: email),
                    ),
                  );
                },
              ),
            ],
          ),
        );
      },
    );
  }
}

/// 23 Edit Contact Email Screen
class EditContactPage extends StatefulWidget {
  final String userId;
  final String initialEmail;

  const EditContactPage({
    super.key,
    required this.userId,
    required this.initialEmail,
  });

  @override
  State<EditContactPage> createState() => _EditContactPageState();
}

class _EditContactPageState extends State<EditContactPage> {
  late final TextEditingController _ctrl;
  String? _error;

  @override
  void initState() {
    super.initState();
    _ctrl = TextEditingController(text: widget.initialEmail);
  }

  @override
  void dispose() {
    _ctrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Contact details'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Edit contact',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'This address can be shared with hotels, transfer providers, and co-travelers.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  AeroGlassTextField(
                    label: 'Contact email',
                    controller: _ctrl,
                    keyboardType: TextInputType.emailAddress,
                    errorText: _error,
                  ),
                  const SizedBox(height: 18),
                  AeroPrimaryButton(
                    label: 'Save changes',
                    onPressed: () {
                      final email = _ctrl.text.trim();
                      if (!email.contains('@')) {
                        setState(() => _error = 'Enter a valid email address.');
                        return;
                      }
                      context.read<AccountBloc>().add(
                        AccountContactEmailSaved(
                          userId: widget.userId,
                          contactEmail: email,
                        ),
                      );
                      context.read<AuthBloc>().add(AuthUserUpdated(email));
                      showAeroToast(context, 'Contact email saved.');
                      Navigator.of(context).pop();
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

/// 23B Change Password Screen
class ChangePasswordPage extends StatefulWidget {
  final String userId;
  const ChangePasswordPage({super.key, required this.userId});

  @override
  State<ChangePasswordPage> createState() => _ChangePasswordPageState();
}

class _ChangePasswordPageState extends State<ChangePasswordPage> {
  final _currentCtrl = TextEditingController();
  final _newCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _currentCtrl.dispose();
    _newCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AccountBloc, AccountState>(
      listener: (context, state) {
        if (state.errorMessage != null) {
          setState(() => _error = state.errorMessage);
        } else if (state.feedbackMessage == 'Password updated.') {
          showAeroToast(context, 'Password updated.');
          Navigator.of(context).pop();
        }
      },
      child: AeroScaffold(
        topBar: const AeroGlassBackBar(title: 'Account'),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Change password',
                style: TextStyle(
                  fontSize: 26,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Choose a strong password with at least 8 characters.',
                style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
              ),
              const SizedBox(height: 18),
              LiquidGlassContainer(
                borderRadius: 26,
                padding: const EdgeInsets.all(18),
                child: Column(
                  children: [
                    AeroGlassTextField(
                      label: 'Current password',
                      controller: _currentCtrl,
                      obscureText: true,
                    ),
                    const SizedBox(height: 14),
                    AeroGlassTextField(
                      label: 'New password',
                      controller: _newCtrl,
                      obscureText: true,
                    ),
                    const SizedBox(height: 14),
                    AeroGlassTextField(
                      label: 'Confirm new password',
                      controller: _confirmCtrl,
                      obscureText: true,
                      errorText: _error,
                    ),
                    const SizedBox(height: 20),
                    AeroPrimaryButton(
                      label: 'Update password',
                      onPressed: () {
                        if (_newCtrl.text.length < 8) {
                          setState(() => _error = 'Use at least 8 characters.');
                          return;
                        }
                        if (_newCtrl.text != _confirmCtrl.text) {
                          setState(
                            () => _error = 'New passwords do not match.',
                          );
                          return;
                        }
                        setState(() => _error = null);
                        context.read<AccountBloc>().add(
                          AccountPasswordChanged(
                            userId: widget.userId,
                            currentPassword: _currentCtrl.text,
                            newPassword: _newCtrl.text,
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
      ),
    );
  }
}

/// 24 Notifications Preferences Screen (4 SQLite-persisted toggles)
class NotificationsPrefsPage extends StatefulWidget {
  final String userId;
  const NotificationsPrefsPage({super.key, required this.userId});

  @override
  State<NotificationsPrefsPage> createState() => _NotificationsPrefsPageState();
}

class _NotificationsPrefsPageState extends State<NotificationsPrefsPage> {
  @override
  void initState() {
    super.initState();
    context.read<AccountBloc>().add(AccountLoadRequested(widget.userId));
  }

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Notifications'),
      body: BlocBuilder<AccountBloc, AccountState>(
        builder: (context, state) {
          final prefs =
              state.prefs ??
              NotificationPrefsEntity(
                userId: widget.userId,
                pushEnabled: true,
                flightChanges: true,
                assistanceUpdates: true,
                delayPredictions: true,
              );

          void update(NotificationPrefsEntity next) {
            context.read<AccountBloc>().add(AccountPrefsUpdated(next));
          }

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Travel alerts',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Choose which trip updates you want to receive.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 18),
                LiquidGlassContainer(
                  borderRadius: 26,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      _PrefSwitchRow(
                        title: 'Push notifications',
                        subtitle: 'Receive real-time alerts on this device',
                        value: prefs.pushEnabled,
                        onChanged: (v) =>
                            update(prefs.copyWith(pushEnabled: v)),
                      ),
                      const Divider(height: 1),
                      _PrefSwitchRow(
                        title: 'Flight changes',
                        subtitle: 'Gate, departure, arrival, and cancellations',
                        value: prefs.flightChanges,
                        onChanged: (v) =>
                            update(prefs.copyWith(flightChanges: v)),
                      ),
                      const Divider(height: 1),
                      _PrefSwitchRow(
                        title: 'Assistance',
                        subtitle: 'Hotel and airport pickup partner updates',
                        value: prefs.assistanceUpdates,
                        onChanged: (v) =>
                            update(prefs.copyWith(assistanceUpdates: v)),
                      ),
                      const Divider(height: 1),
                      _PrefSwitchRow(
                        title: 'Predictions',
                        subtitle: 'Early delay outlook and weather warnings',
                        value: prefs.delayPredictions,
                        onChanged: (v) =>
                            update(prefs.copyWith(delayPredictions: v)),
                      ),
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

class _PrefSwitchRow extends StatelessWidget {
  final String title;
  final String subtitle;
  final bool value;
  final ValueChanged<bool> onChanged;

  const _PrefSwitchRow({
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 10),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 15,
                    fontWeight: FontWeight.w700,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 2),
                Text(
                  subtitle,
                  style: const TextStyle(
                    fontSize: 12.5,
                    color: AppColors.textSecondary,
                  ),
                ),
              ],
            ),
          ),
          Switch.adaptive(
            value: value,
            activeTrackColor: AppColors.cobalt,
            onChanged: onChanged,
          ),
        ],
      ),
    );
  }
}

/// 22B Sign Out Confirmation Screen
class SignOutConfirmPage extends StatelessWidget {
  final String email;
  const SignOutConfirmPage({super.key, required this.email});

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Account'),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 12, 18, 28),
        child: Column(
          children: [
            AeroServiceHeader(
              icon: Icons.logout_rounded,
              iconColor: AppColors.danger,
              title: 'Sign out of AeroLink?',
              subtitle: email,
            ),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: const Text(
                'Your saved trips and preferences remain stored locally on this device until you sign back in.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 20),
            AeroDangerButton(
              label: 'Sign out',
              onPressed: () {
                context.read<AuthBloc>().add(const AuthSignOutRequested());
                Navigator.of(context).popUntil((route) => route.isFirst);
              },
            ),
            const SizedBox(height: 10),
            AeroSecondaryButton(
              label: 'Stay signed in',
              onPressed: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}

/// 20 Booking Access Screen (Shared by me & Managing for others)
class BookingAccessPage extends StatelessWidget {
  const BookingAccessPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Booking access'),
      body: BlocBuilder<AccountBloc, AccountState>(
        builder: (context, state) {
          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(18, 8, 18, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Shared trips',
                  style: TextStyle(
                    fontSize: 26,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                  ),
                ),
                const SizedBox(height: 4),
                const Text(
                  'Control who can view and manage each booking.',
                  style: TextStyle(
                    fontSize: 14,
                    color: AppColors.textSecondary,
                  ),
                ),
                const AeroSectionHeader(title: 'Shared by me'),
                LiquidGlassContainer(
                  borderRadius: 26,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: state.sharedByMe.isEmpty
                      ? const Padding(
                          padding: EdgeInsets.all(14),
                          child: Text(
                            'No active shared access.',
                            style: TextStyle(color: AppColors.textSecondary),
                          ),
                        )
                      : Column(
                          children: [
                            for (
                              int i = 0;
                              i < state.sharedByMe.length;
                              i++
                            ) ...[
                              if (i > 0) const Divider(height: 1),
                              AeroListRow(
                                icon: Icons.verified_user_outlined,
                                title: state.sharedByMe[i].maskedEmail,
                                subtitle:
                                    '${state.sharedByMe[i].flightNumber} · ${state.sharedByMe[i].travelerName}',
                                trailing: TextButton(
                                  onPressed: () {
                                    Navigator.of(context).push(
                                      MaterialPageRoute(
                                        builder: (_) => RevokeAccessConfirmPage(
                                          access: state.sharedByMe[i],
                                        ),
                                      ),
                                    );
                                  },
                                  child: const Text(
                                    'Revoke',
                                    style: TextStyle(
                                      color: AppColors.danger,
                                      fontWeight: FontWeight.w700,
                                    ),
                                  ),
                                ),
                              ),
                            ],
                          ],
                        ),
                ),
                const SizedBox(height: 14),
                AeroPrimaryButton(
                  label: 'Grant access',
                  icon: Icons.person_add_alt_1_rounded,
                  onPressed: () {
                    Navigator.of(context).push(
                      MaterialPageRoute(
                        builder: (_) => const GrantAccessPage(),
                      ),
                    );
                  },
                ),
                const AeroSectionHeader(title: 'Managing for others'),
                LiquidGlassContainer(
                  borderRadius: 26,
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 6,
                  ),
                  child: Column(
                    children: [
                      for (
                        int i = 0;
                        i < state.managingForOthers.length;
                        i++
                      ) ...[
                        if (i > 0) const Divider(height: 1),
                        AeroListRow(
                          icon: Icons.luggage_rounded,
                          title: state.managingForOthers[i].travelerName,
                          subtitle:
                              '${state.managingForOthers[i].flightNumber} · 25 Dec',
                          showChevron: true,
                          onTap: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => SharedPermissionsInfoPage(
                                  access: state.managingForOthers[i],
                                  isRevoked: false,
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

/// 21 Grant Access -> 21B Confirm Access
class GrantAccessPage extends StatefulWidget {
  const GrantAccessPage({super.key});

  @override
  State<GrantAccessPage> createState() => _GrantAccessPageState();
}

class _GrantAccessPageState extends State<GrantAccessPage> {
  final _emailCtrl = TextEditingController(text: 'hani@example.com');
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Grant access'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Share one booking',
              style: TextStyle(
                fontSize: 26,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Only the selected traveler’s booking (JY 214) will be shared.',
              style: TextStyle(fontSize: 14, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 18),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: Column(
                children: [
                  const AeroKeyValueRow(
                    label: 'Booking',
                    value: 'JY 214 · 25 Dec',
                  ),
                  const Divider(height: 20),
                  AeroGlassTextField(
                    label: 'Recipient login email',
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    errorText: _error,
                  ),
                  const SizedBox(height: 20),
                  AeroPrimaryButton(
                    label: 'Review access',
                    onPressed: () {
                      final email = _emailCtrl.text.trim();
                      if (!email.contains('@')) {
                        setState(() => _error = 'Enter a valid email address.');
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) =>
                              GrantAccessConfirmPage(recipientEmail: email),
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

/// 21B Confirm Access Screen
class GrantAccessConfirmPage extends StatelessWidget {
  final String recipientEmail;
  const GrantAccessConfirmPage({super.key, required this.recipientEmail});

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Booking access'),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        child: Column(
          children: [
            AeroServiceHeader(
              icon: Icons.verified_user_rounded,
              title: 'Confirm access',
              subtitle: 'Share JY 214 with $recipientEmail',
            ),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: const Text(
                'They will be able to view flight status, delay outlook, hotel details, and airport pickup updates for JY 214. You can revoke access anytime.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 20),
            AeroPrimaryButton(
              label: 'Grant access',
              onPressed: () {
                context.read<AccountBloc>().add(
                  AccountGrantAccessSubmitted(
                    tripId: 'trip_jy214_mira',
                    flightNumber: 'JY 214',
                    recipientEmail: recipientEmail,
                  ),
                );
                showAeroToast(context, 'Access granted to $recipientEmail.');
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

/// 20B Revoke Access Confirmation Screen
class RevokeAccessConfirmPage extends StatelessWidget {
  final BookingAccessEntity access;
  const RevokeAccessConfirmPage({super.key, required this.access});

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Booking access'),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 10, 18, 28),
        child: Column(
          children: [
            AeroServiceHeader(
              icon: Icons.shield_outlined,
              iconColor: AppColors.danger,
              title: 'Revoke access?',
              subtitle: '${access.maskedEmail} · ${access.flightNumber}',
            ),
            LiquidGlassContainer(
              borderRadius: 26,
              padding: const EdgeInsets.all(18),
              child: const Text(
                'They will immediately lose access to your flight, hotel, and transfer details for this booking.',
                style: TextStyle(
                  fontSize: 14,
                  color: AppColors.textSecondary,
                  height: 1.45,
                ),
              ),
            ),
            const SizedBox(height: 20),
            AeroDangerButton(
              label: 'Revoke access',
              onPressed: () {
                context.read<AccountBloc>().add(
                  AccountRevokeAccessSubmitted(access.id),
                );
                Navigator.of(context).pushReplacement(
                  MaterialPageRoute(
                    builder: (_) => SharedPermissionsInfoPage(
                      access: access,
                      isRevoked: true,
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

/// 20C Access Revoked & 20D Shared Permissions Screen
class SharedPermissionsInfoPage extends StatelessWidget {
  final BookingAccessEntity access;
  final bool isRevoked;

  const SharedPermissionsInfoPage({
    super.key,
    required this.access,
    required this.isRevoked,
  });

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Shared trip'),
      body: Padding(
        padding: const EdgeInsets.fromLTRB(18, 24, 18, 28),
        child: Column(
          children: [
            AeroEmptyStateCard(
              icon: isRevoked
                  ? Icons.block_rounded
                  : Icons.verified_user_rounded,
              title: isRevoked ? 'Access has ended' : 'Shared permissions',
              subtitle: isRevoked
                  ? '${access.maskedEmail} can no longer view or manage ${access.flightNumber}.'
                  : access.permissionsSummary,
              primaryLabel: 'Back to booking access',
              onPrimary: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
