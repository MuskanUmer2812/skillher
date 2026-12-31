import 'package:flutter/material.dart';

import 'core/state/skillher_app_state.dart';
import 'core/theme/skillher_theme.dart';
import 'features/admin/admin_console_page.dart';
import 'features/auth/login_page.dart';
import 'features/auth/register_page.dart';
import 'features/customer/screens/customer_shell_screen.dart';
import 'features/home/home_page.dart';
import 'features/home/models/home_models.dart';
import 'features/onboarding/onboarding_page.dart';
import 'widgets/skillher_scope.dart';

/// Application entry point for SkillHer.
void main() {
  runApp(const SkillHerApp());
}

/// Root Material 3 widget coordinating SkillHerState and WF-01..WF-15 navigation.
/// Launches directly into Customer Guest Mode (`CustomerShellScreen`) by default.
class SkillHerApp extends StatefulWidget {
  /// Creates the root [SkillHerApp] widget.
  /// Set [showOnboarding] to `false` in tests that start directly on Login,
  /// or [startInGuestMode] to `false` when launching [OnboardingPage].
  const SkillHerApp({
    super.key,
    bool? startInGuestMode,
    this.showOnboarding = true,
  }) : startInGuestMode = startInGuestMode ?? showOnboarding;

  final bool startInGuestMode;
  final bool showOnboarding;

  @override
  State<SkillHerApp> createState() => _SkillHerAppState();
}

class _SkillHerAppState extends State<SkillHerApp> {
  final SkillHerAppState _appState = SkillHerAppState();

  @override
  void dispose() {
    _appState.dispose();
    super.dispose();
  }

  Widget _buildLoginScreen(BuildContext navContext) {
    return LoginPage(
      onCreateAccountTap: () {
        Navigator.of(navContext).push(
          MaterialPageRoute<void>(
            builder: (regContext) => RegisterPage(
              onRegistered: (email) => _routeAfterAuth(regContext, email),
            ),
          ),
        );
      },
      onLoginSuccess: (email) => _routeAfterAuth(navContext, email),
    );
  }

  void _routeAfterAuth(BuildContext navContext, String email) {
    if (_appState.currentUser.isAdmin) {
      Navigator.of(navContext).pushReplacement(
        MaterialPageRoute<void>(
          builder: (adminContext) => AdminConsolePage(
            onOpenMarketplace: () {
              Navigator.of(adminContext).push(
                MaterialPageRoute<void>(
                  builder: (_) => const HomePage(
                    userEmail: 'ayesha@skillher.pk',
                    initialRole: SkillHerRole.provider,
                    forcedPortal: SkillHerPortal.freelancer,
                    isAdminPreview: true,
                  ),
                ),
              );
            },
            onOpenFreelancerHome: () {
              Navigator.of(adminContext).push(
                MaterialPageRoute<void>(
                  builder: (_) => const HomePage(
                    userEmail: 'ayesha@skillher.pk',
                    initialRole: SkillHerRole.provider,
                    forcedPortal: SkillHerPortal.freelancer,
                    isAdminPreview: true,
                  ),
                ),
              );
            },
            onOpenClientHome: () {
              Navigator.of(adminContext).push(
                MaterialPageRoute<void>(
                  builder: (_) => const HomePage(
                    userEmail: 'usman@skillher.pk',
                    initialRole: SkillHerRole.customer,
                    forcedPortal: SkillHerPortal.client,
                    isAdminPreview: true,
                  ),
                ),
              );
            },
            onSignOut: () {
              _appState.signOut();
              Navigator.of(adminContext).pushReplacement(
                MaterialPageRoute<void>(
                  builder: (nextCtx) => _buildLoginScreen(nextCtx),
                ),
              );
            },
          ),
        ),
      );
      return;
    }

    Navigator.of(navContext).pushReplacement(
      MaterialPageRoute<void>(
        builder: (_) => HomePage(
          userEmail: email,
          initialRole: _appState.activeRole,
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SkillHerScope(
      state: _appState,
      child: MaterialApp(
        title: 'SkillHer',
        debugShowCheckedModeBanner: false,
        theme: SkillHerTheme.lightTheme,
        home: Builder(
          builder: (rootContext) {
            if (widget.startInGuestMode) {
              return CustomerShellScreen(
                onFreelancerOrAdminAuthenticated: () => _routeAfterAuth(
                  rootContext,
                  _appState.currentUser.email,
                ),
              );
            }
            if (!widget.showOnboarding) {
              return _buildLoginScreen(rootContext);
            }
            return OnboardingPage(
              onGetStarted: () {
                Navigator.of(rootContext).push(
                  MaterialPageRoute<void>(
                    builder: (regContext) => RegisterPage(
                      onRegistered: (email) =>
                          _routeAfterAuth(regContext, email),
                      onBackToLogin: () {
                        Navigator.of(regContext).pushReplacement(
                          MaterialPageRoute<void>(
                            builder: (loginCtx) => _buildLoginScreen(loginCtx),
                          ),
                        );
                      },
                    ),
                  ),
                );
              },
              onLoginTap: () {
                Navigator.of(rootContext).pushReplacement(
                  MaterialPageRoute<void>(
                    builder: (loginCtx) => _buildLoginScreen(loginCtx),
                  ),
                );
              },
            );
          },
        ),
      ),
    );
  }
}
