import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:client/app/theme/app_text_styles.dart';
import 'package:client/core/widgets/app_button.dart';
import 'package:client/core/widgets/app_snackbar.dart';
import 'package:client/features/auth/providers/auth_provider.dart';
import 'package:client/features/auth/widgets/auth_page_layout.dart';
import 'package:provider/provider.dart';

/// Email verification screen.
///
/// Completes email verification using the OTP sent during registration.
class EmailVerificationScreen extends StatefulWidget {
  const EmailVerificationScreen({super.key});

  @override
  State<EmailVerificationScreen> createState() =>
      _EmailVerificationScreenState();
}

class _EmailVerificationScreenState extends State<EmailVerificationScreen> {
  final _otpController = TextEditingController();
  bool _isResending = false;

  @override
  void dispose() {
    _otpController.dispose();
    super.dispose();
  }

  Future<void> _verify() async {
    final auth = context.read<AuthProvider>();
    final email = auth.pendingVerificationEmail;
    if (email == null || email.isEmpty) {
      AppSnackBar.show(
        context,
        message: 'No pending email verification.',
        isError: true,
      );
      return;
    }
    await auth.verifyEmail(email: email, otp: _otpController.text.trim());
    if (!mounted) return;
    if (auth.isAuthenticated) {
      context.go('/home');
    } else if (auth.error != null) {
      AppSnackBar.show(context, message: auth.error!, isError: true);
    }
  }

  Future<void> _resend() async {
    setState(() => _isResending = true);
    try {
      await context.read<AuthProvider>().resendVerificationOtp();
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
    final email = auth.pendingVerificationEmail ?? '';
    final isLoading = auth.isLoading;

    return Scaffold(
      body: AuthPageLayout(
        child: SafeArea(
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
                    'Enter the verification code sent to $email',
                    style: AppTextStyles.bodyMedium(context).copyWith(
                      color: Theme.of(context).colorScheme.onSurfaceVariant,
                    ),
                    textAlign: TextAlign.center,
                  ),
                  const SizedBox(height: 32),
                  TextField(
                    controller: _otpController,
                    keyboardType: TextInputType.number,
                    maxLength: 6,
                    textInputAction: TextInputAction.done,
                    onSubmitted: (_) => _verify(),
                    decoration: const InputDecoration(
                      labelText: 'Verification code',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    text: 'Verify email',
                    onPressed: isLoading ? null : _verify,
                    isLoading: isLoading,
                    fullWidth: true,
                  ),
                  const SizedBox(height: 16),
                  AppButton(
                    text: 'Resend verification email',
                    onPressed: _isResending || isLoading ? null : _resend,
                    isLoading: _isResending,
                    variant: AppButtonVariant.outlined,
                    fullWidth: true,
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}
