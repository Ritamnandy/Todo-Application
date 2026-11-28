import 'package:material_ui/material_ui.dart';
import 'package:go_router/go_router.dart';
import 'package:client/core/widgets/app_loading.dart';
import 'package:client/features/auth/providers/auth_provider.dart';
import 'package:provider/provider.dart';

/// Splash screen that restores the authentication session and routes the
/// user to the home dashboard or login screen accordingly.
class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) _initialize();
    });
  }

  Future<void> _initialize() async {
    final auth = context.read<AuthProvider>();
    await auth.init();
    if (!mounted) return;

    if (auth.isAuthenticated) {
      context.go('/home');
    } else {
      context.go('/login');
    }
  }

  @override
  Widget build(BuildContext context) {
    return const AppPageLoading(message: 'Loading...');
  }
}
