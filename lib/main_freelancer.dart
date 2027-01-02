import 'package:flutter/material.dart';

import 'core/state/skillher_app_state.dart';
import 'core/theme/skillher_theme.dart';
import 'features/customer/screens/customer_shell_screen.dart';
import 'features/service_provider/screens/provider_shell_screen.dart';
import 'widgets/skillher_scope.dart';

/// Direct launch entrypoint for the SkillHer Freelancer (Service Provider)
/// 5-tab Dashboard: `flutter run -d chrome -t lib/main_freelancer.dart`.
void main() {
  runApp(const _FreelancerDashboardApp());
}

class _FreelancerDashboardApp extends StatefulWidget {
  const _FreelancerDashboardApp();

  @override
  State<_FreelancerDashboardApp> createState() =>
      _FreelancerDashboardAppState();
}

class _FreelancerDashboardAppState extends State<_FreelancerDashboardApp> {
  final SkillHerAppState _appState = SkillHerAppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SkillHerScope(
      state: _appState,
      child: MaterialApp(
        title: 'SkillHer - Service Provider',
        debugShowCheckedModeBanner: false,
        theme: SkillHerTheme.lightTheme,
        home: Builder(
          builder: (navContext) => ServiceProviderShellScreen(
            onSignOut: () {
              Navigator.of(navContext).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (_) => const CustomerShellScreen(),
                ),
              );
            },
          ),
        ),
      ),
    );
  }
}
