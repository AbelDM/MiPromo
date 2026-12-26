import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import 'core/constants/app_constants.dart';
import 'core/theme/app_theme.dart';
import 'screens/admin/admin_screen.dart';
import 'screens/auth/auth_screen.dart';
import 'screens/home/main_shell.dart';
import 'screens/onboarding/onboarding_screen.dart';
import 'screens/onboarding/pending_approval_screen.dart';
import 'services/app_state.dart';
import 'services/supabase_service.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await SupabaseService.initialize();
  runApp(const MiPromoApp());
}

class MiPromoApp extends StatelessWidget {
  const MiPromoApp({super.key});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider<AppState>(
      create: (_) => AppState()..initializeSession(),
      child: MaterialApp(
        title: AppConstants.appName,
        debugShowCheckedModeBanner: false,
        theme: AppTheme.lightTheme,
        home: const _AppRouter(),
      ),
    );
  }
}

class _AppRouter extends StatelessWidget {
  const _AppRouter();

  @override
  Widget build(BuildContext context) {
    final state = context.watch<AppState>();

    if (state.isInitializing) {
      return const Scaffold(
        body: Center(
          child: CircularProgressIndicator(),
        ),
      );
    }

    if (!state.isAuthenticated) {
      return const AuthScreen();
    }
    if (state.esAdmin && state.needsOnboarding) {
      return const AdminScreen(isStandalone: true);
    }
    if (state.needsOnboarding) {
      return const OnboardingScreen();
    }
    if (!state.esAdmin && (state.isPendingApproval || state.isRejected)) {
      return const PendingApprovalScreen();
    }
    return const MainShell();
  }
}
