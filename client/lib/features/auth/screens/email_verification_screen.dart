import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/core/widgets/app_button.dart';
import 'package:client/core/widgets/app_snackbar.dart';
import 'package:client/features/auth/providers/auth_provider.dart';
import 'package:provider/provider.dart';

/// Email verification screen.
///
/// The backend is responsible for verifying email addresses; this screen
/// reflects the verification state and offers a resend action. If the
/// backend does not require verification, tapping "Continue" proceeds to
/// the home dashboard.
class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  bool _isResending = false;

  Future<void> _resend() async {
    setState(() => _isResending = true);
    final email = context.read<AuthProvider>().user?.email;
    try {
      if (email == null || email.isEmpty) {
        throw StateError('Email address is unavailable.');
      }
      await context.read<AuthProvider>().authService.resendOtp(email: email);
      if (mounted) {
        AppSnackBar.show(context, message: 'A new verification code was sent.');
      }
    } catch (_) {
      if (mounted) {
        AppSnackBar.show(
          context,
          message: 'Could not resend the verification code. Please try again.',
          isError: true,
        );
      }
    } finally {
      if (mounted) setState(() => _isResending = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    final auth = context.watch<AuthProvider>();
    final isVerified = auth.user?.emailVerified ?? false;

    if (isVerified) {
      WidgetsBinding.instance.addPostFrameCallback((_) {
        if (mounted) context.go('/home');
      });
    }

    return Scaffold(
      body: SafeArea(
        child: Center(
          child: SingleChildScrollView(
            padding: const EdgeInsets.all(24),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  Icons.email_outlined,
                  size: 72,
                  color: Theme.of(context).colorScheme.primary,
                ),
                const SizedBox(height: 24),
                Text(
                  'Verify your email',
                  style: AppTextStyles.headlineLarge(context),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 12),
                Text(
                  'We sent a verification link to ${auth.user?.email ?? ''}',
                  style: AppTextStyles.bodyMedium(context).copyWith(
                    color: Theme.of(context).colorScheme.onSurfaceVariant,
                  ),
                  textAlign: TextAlign.center,
                ),
                const SizedBox(height: 32),
                AppButton(
                  text: 'Resend verification email',
                  onPressed: _isResending ? null : _resend,
                  isLoading: _isResending,
                  variant: AppButtonVariant.outlined,
                  fullWidth: true,
                ),
                const SizedBox(height: 16),
                AppButton(
                  text: 'Continue',
                  onPressed: () => context.go('/home'),
                  fullWidth: true,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}
