import 'package:flutter/material.dart';

import 'core/state/skillher_app_state.dart';
import 'core/theme/skillher_theme.dart';
import 'features/administrator/screens/admin_portal_shell.dart';
import 'features/administrator/services/admin_controller.dart';
import 'features/auth/login_page.dart';
import 'widgets/skillher_scope.dart';

/// Direct launch entrypoint for the SkillHer Administrator Portal:
/// `flutter run -d chrome -t lib/main_admin.dart`.
void main() {
  runApp(const AdminPortalApp());
}

class AdminPortalApp extends StatefulWidget {
  const AdminPortalApp({
    super.key,
    this.startSignedInAsAdmin = true,
    this.preloadSampleData = false,
  });

  final bool startSignedInAsAdmin;
  final bool preloadSampleData;

  @override
  State<AdminPortalApp> createState() => _AdminPortalAppState();
}

class _AdminPortalAppState extends State<AdminPortalApp> {
  late final SkillHerAppState _appState;
  late final AdminController _adminController;

  @override
  void initState() {
    super.initState();
    _appState = SkillHerAppState(preloadSampleData: widget.preloadSampleData);
    if (widget.startSignedInAsAdmin) {
      _appState.signInWithEmail('admin@skillher.pk');
    }
    _adminController = AdminController(appState: _appState);
  }

  @override
  void dispose() {
    _adminController.dispose();
    _appState.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return SkillHerScope(
      state: _appState,
      child: AnimatedBuilder(
        animation: _appState,
        builder: (context, _) {
          return MaterialApp(
            title: 'SkillHer - Admin Portal',
            debugShowCheckedModeBanner: false,
            theme: SkillHerTheme.lightTheme,
            home: !_appState.isLoggedIn
                ? LoginPage(
                    onLoginSuccess: (email) {
                      _appState.signInWithEmail(email);
                    },
                  )
                : AdminPortalShell(
                    controller: _adminController,
                    onLogout: () => _adminController.signOutAdmin(),
                  ),
          );
        },
      ),
    );
  }
}
