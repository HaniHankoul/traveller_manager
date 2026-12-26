import 'package:material_ui/material_ui.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:traveller_manager/core/theme/app_colors.dart';
import 'package:traveller_manager/core/widgets/aero_widgets.dart';
import 'package:traveller_manager/core/widgets/liquid_glass_container.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_bloc.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_event.dart';
import 'package:traveller_manager/features/auth/presentation/bloc/auth_state.dart';

/// 01 Welcome / Launch Screen
class LaunchPage extends StatelessWidget {
  const LaunchPage({super.key});

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      body: Padding(
        padding: const EdgeInsets.fromLTRB(20, 32, 20, 28),
        child: Column(
          children: [
            const Spacer(),
            Row(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Container(
                  width: 58,
                  height: 58,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(20),
                    gradient: AppColors.primaryButtonGradient,
                    boxShadow: [
                      BoxShadow(
                        color: AppColors.cobalt.op(0.28),
                        blurRadius: 20,
                        offset: const Offset(0, 8),
                      ),
                    ],
                  ),
                  child: const Icon(
                    Icons.flight_takeoff_rounded,
                    color: AppColors.pureWhite,
                    size: 30,
                  ),
                ),
                const SizedBox(width: 14),
                const Text(
                  'AeroLink',
                  style: TextStyle(
                    fontSize: 34,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -1.0,
                  ),
                ),
              ],
            ),
            const SizedBox(height: 28),
            LiquidGlassContainer(
              borderRadius: 30,
              padding: const EdgeInsets.all(24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'From the runway to your room.',
                    style: TextStyle(
                      fontSize: 25,
                      fontWeight: FontWeight.w800,
                      color: AppColors.textPrimary,
                      letterSpacing: -0.6,
                      height: 1.15,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Follow flight changes, delay forecasts, hotel check-in, and airport pickup in one calm place.',
                    style: TextStyle(
                      fontSize: 14.5,
                      color: AppColors.textSecondary,
                      height: 1.45,
                    ),
                  ),
                  const SizedBox(height: 22),
                  AeroPrimaryButton(
                    label: 'Sign in',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SignInPage()),
                      );
                    },
                  ),
                  const SizedBox(height: 12),
                  AeroSecondaryButton(
                    label: 'Create account',
                    onPressed: () {
                      Navigator.of(context).push(
                        MaterialPageRoute(builder: (_) => const SignUpPage()),
                      );
                    },
                  ),
                ],
              ),
            ),
            const Spacer(),
            const Text(
              'Demo account: mira@example.com · Journey!2026',
              style: TextStyle(
                fontSize: 12,
                color: AppColors.textSecondary,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 02 Sign In Screen
class SignInPage extends StatefulWidget {
  const SignInPage({super.key});

  @override
  State<SignInPage> createState() => _SignInPageState();
}

class _SignInPageState extends State<SignInPage> {
  final _emailCtrl = TextEditingController(text: 'mira@example.com');
  final _passwordCtrl = TextEditingController(text: 'Journey!2026');
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    _passwordCtrl.dispose();
    super.dispose();
  }

  void _submit() {
    setState(() => _error = null);
    context.read<AuthBloc>().add(
      AuthSignInRequested(
        email: _emailCtrl.text.trim(),
        password: _passwordCtrl.text,
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return BlocConsumer<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.error && state.errorMessage != null) {
          setState(() => _error = state.errorMessage);
        } else if (state.status == AuthStatus.authenticated) {
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      builder: (context, state) {
        return AeroScaffold(
          topBar: const AeroGlassBackBar(title: 'AeroLink'),
          body: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Welcome back',
                  style: TextStyle(
                    fontSize: 28,
                    fontWeight: FontWeight.w800,
                    color: AppColors.textPrimary,
                    letterSpacing: -0.6,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Sign in to follow your flights, hotel stays, and airport transfers.',
                  style: TextStyle(
                    fontSize: 14.5,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 22),
                LiquidGlassContainer(
                  borderRadius: 28,
                  padding: const EdgeInsets.all(20),
                  child: Column(
                    children: [
                      AeroGlassTextField(
                        label: 'Email',
                        controller: _emailCtrl,
                        keyboardType: TextInputType.emailAddress,
                      ),
                      const SizedBox(height: 16),
                      AeroGlassTextField(
                        label: 'Password',
                        controller: _passwordCtrl,
                        obscureText: true,
                        errorText: _error,
                      ),
                      const SizedBox(height: 10),
                      Align(
                        alignment: Alignment.centerRight,
                        child: TextButton(
                          onPressed: () {
                            Navigator.of(context).push(
                              MaterialPageRoute(
                                builder: (_) => const ForgotPasswordPage(),
                              ),
                            );
                          },
                          child: const Text(
                            'Forgot password?',
                            style: TextStyle(
                              color: AppColors.cobalt,
                              fontWeight: FontWeight.w700,
                            ),
                          ),
                        ),
                      ),
                      const SizedBox(height: 8),
                      AeroPrimaryButton(
                        label: 'Sign in',
                        isLoading: state.status == AuthStatus.loading,
                        onPressed: _submit,
                      ),
                    ],
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }
}

/// 03 Create Account Screen
class SignUpPage extends StatefulWidget {
  const SignUpPage({super.key});

  @override
  State<SignUpPage> createState() => _SignUpPageState();
}

class _SignUpPageState extends State<SignUpPage> {
  final _nameCtrl = TextEditingController();
  final _emailCtrl = TextEditingController();
  final _passCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _nameCtrl.dispose();
    _emailCtrl.dispose();
    _passCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  void _continue() {
    if (_nameCtrl.text.trim().length < 2) {
      setState(
        () =>
            _error = 'Enter your full name as shown on your travel documents.',
      );
      return;
    }
    if (!_emailCtrl.text.contains('@')) {
      setState(() => _error = 'Enter a valid email address.');
      return;
    }
    if (_passCtrl.text.length < 8) {
      setState(() => _error = 'Password must be at least 8 characters.');
      return;
    }
    if (_passCtrl.text != _confirmCtrl.text) {
      setState(() => _error = 'Passwords do not match.');
      return;
    }
    setState(() => _error = null);
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => VerifyEmailPage(
          email: _emailCtrl.text.trim(),
          isPasswordReset: false,
          onVerified: () {
            context.read<AuthBloc>().add(
              AuthSignUpRequested(
                fullName: _nameCtrl.text.trim(),
                email: _emailCtrl.text.trim(),
                password: _passCtrl.text,
              ),
            );
            Navigator.of(context).popUntil((route) => route.isFirst);
          },
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'AeroLink'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const Text(
              'Create account',
              style: TextStyle(
                fontSize: 28,
                fontWeight: FontWeight.w800,
                color: AppColors.textPrimary,
                letterSpacing: -0.6,
              ),
            ),
            const SizedBox(height: 6),
            const Text(
              'Use the full name on your travel documents.',
              style: TextStyle(fontSize: 14.5, color: AppColors.textSecondary),
            ),
            const SizedBox(height: 20),
            LiquidGlassContainer(
              borderRadius: 28,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  AeroGlassTextField(
                    label: 'Full name',
                    controller: _nameCtrl,
                    hint: 'Mira Saleh',
                  ),
                  const SizedBox(height: 14),
                  AeroGlassTextField(
                    label: 'Email',
                    controller: _emailCtrl,
                    hint: 'mira@example.com',
                    keyboardType: TextInputType.emailAddress,
                  ),
                  const SizedBox(height: 14),
                  AeroGlassTextField(
                    label: 'Password (8+ characters)',
                    controller: _passCtrl,
                    obscureText: true,
                  ),
                  const SizedBox(height: 14),
                  AeroGlassTextField(
                    label: 'Confirm password',
                    controller: _confirmCtrl,
                    obscureText: true,
                    errorText: _error,
                  ),
                  const SizedBox(height: 20),
                  AeroPrimaryButton(label: 'Continue', onPressed: _continue),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}

/// 04 Recover Account Screen
class ForgotPasswordPage extends StatefulWidget {
  const ForgotPasswordPage({super.key});

  @override
  State<ForgotPasswordPage> createState() => _ForgotPasswordPageState();
}

class _ForgotPasswordPageState extends State<ForgotPasswordPage> {
  final _emailCtrl = TextEditingController(text: 'mira@example.com');
  String? _error;

  @override
  void dispose() {
    _emailCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Account recovery'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          children: [
            const AeroServiceHeader(
              icon: Icons.vpn_key_rounded,
              title: 'Reset your password',
              subtitle:
                  'We’ll send a 6-digit verification code to your login email.',
            ),
            LiquidGlassContainer(
              borderRadius: 28,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  AeroGlassTextField(
                    label: 'Login email',
                    controller: _emailCtrl,
                    keyboardType: TextInputType.emailAddress,
                    errorText: _error,
                  ),
                  const SizedBox(height: 20),
                  AeroPrimaryButton(
                    label: 'Send code',
                    onPressed: () {
                      if (!_emailCtrl.text.contains('@')) {
                        setState(() => _error = 'Enter a valid email address.');
                        return;
                      }
                      Navigator.of(context).push(
                        MaterialPageRoute(
                          builder: (_) => VerifyEmailPage(
                            email: _emailCtrl.text.trim(),
                            isPasswordReset: true,
                            onVerified: () {
                              Navigator.of(context).pushReplacement(
                                MaterialPageRoute(
                                  builder: (_) => ResetPasswordPage(
                                    email: _emailCtrl.text.trim(),
                                  ),
                                ),
                              );
                            },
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

/// 04B Verify Email Screen
class VerifyEmailPage extends StatefulWidget {
  final String email;
  final bool isPasswordReset;
  final VoidCallback onVerified;

  const VerifyEmailPage({
    super.key,
    required this.email,
    required this.isPasswordReset,
    required this.onVerified,
  });

  @override
  State<VerifyEmailPage> createState() => _VerifyEmailPageState();
}

class _VerifyEmailPageState extends State<VerifyEmailPage> {
  final _codeCtrl = TextEditingController(text: '042916');
  String? _error;

  @override
  void dispose() {
    _codeCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final masked = widget.email.contains('@')
        ? '${widget.email[0]}•••@${widget.email.split('@').last}'
        : widget.email;

    return AeroScaffold(
      topBar: const AeroGlassBackBar(title: 'Verify email'),
      body: SingleChildScrollView(
        padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
        child: Column(
          children: [
            AeroServiceHeader(
              icon: Icons.mark_email_read_outlined,
              title: 'Check your inbox',
              subtitle: 'Enter the six-digit code for $masked',
            ),
            LiquidGlassContainer(
              borderRadius: 28,
              padding: const EdgeInsets.all(20),
              child: Column(
                children: [
                  AeroGlassTextField(
                    label: 'Verification code',
                    controller: _codeCtrl,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    errorText: _error,
                  ),
                  const SizedBox(height: 18),
                  AeroPrimaryButton(
                    label: 'Verify',
                    onPressed: () {
                      final code = _codeCtrl.text.trim();
                      if (code.length != 6 || int.tryParse(code) == null) {
                        setState(() => _error = 'Enter a valid 6-digit code.');
                        return;
                      }
                      widget.onVerified();
                    },
                  ),
                  const SizedBox(height: 12),
                  AeroSecondaryButton(
                    label: 'Resend code',
                    onPressed: () {
                      _codeCtrl.text = '042916';
                      setState(() => _error = null);
                      showAeroToast(context, 'Demo code 042916 sent.');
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

/// 04C New Password Screen
class ResetPasswordPage extends StatefulWidget {
  final String email;
  const ResetPasswordPage({super.key, required this.email});

  @override
  State<ResetPasswordPage> createState() => _ResetPasswordPageState();
}

class _ResetPasswordPageState extends State<ResetPasswordPage> {
  final _newPassCtrl = TextEditingController();
  final _confirmCtrl = TextEditingController();
  String? _error;

  @override
  void dispose() {
    _newPassCtrl.dispose();
    _confirmCtrl.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return BlocListener<AuthBloc, AuthState>(
      listener: (context, state) {
        if (state.status == AuthStatus.passwordResetDone) {
          showAeroToast(context, 'Password updated. Please sign in.');
          Navigator.of(context).popUntil((route) => route.isFirst);
        }
      },
      child: AeroScaffold(
        topBar: const AeroGlassBackBar(title: 'Recovery'),
        body: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 12, 20, 28),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Change password',
                style: TextStyle(
                  fontSize: 28,
                  fontWeight: FontWeight.w800,
                  color: AppColors.textPrimary,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Choose a password with at least 8 characters.',
                style: TextStyle(
                  fontSize: 14.5,
                  color: AppColors.textSecondary,
                ),
              ),
              const SizedBox(height: 20),
              LiquidGlassContainer(
                borderRadius: 28,
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    AeroGlassTextField(
                      label: 'New password',
                      controller: _newPassCtrl,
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
                      label: 'Save new password',
                      onPressed: () {
                        if (_newPassCtrl.text.length < 8) {
                          setState(
                            () => _error =
                                'Password must be at least 8 characters.',
                          );
                          return;
                        }
                        if (_newPassCtrl.text != _confirmCtrl.text) {
                          setState(() => _error = 'Passwords do not match.');
                          return;
                        }
                        context.read<AuthBloc>().add(
                          AuthResetPasswordRequested(
                            email: widget.email,
                            newPassword: _newPassCtrl.text,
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
