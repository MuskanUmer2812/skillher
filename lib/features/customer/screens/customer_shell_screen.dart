import 'package:flutter/material.dart';

import '../../learn/learn_page.dart';
import '../../service_provider/widgets/provider_theme.dart';
import '../models/customer_models.dart';
import '../services/customer_controller.dart';
import '../services/customer_repository.dart';
import 'customer_auth_screen.dart';
import 'customer_chat_screens.dart';
import 'customer_home_screen.dart';
import 'customer_profile_screen.dart';
import 'customer_requests_screens.dart';
import 'customer_services_screen.dart';

/// Main 5-Tab Customer Module Host:
/// Bottom Navigation: Home, Services, My Requests, Chat, Profile.
/// Starts in Guest Mode without requiring login. Enforces Login/Register when
/// Guest tries to open My Requests, Chat, Profile, Request Service, Chat, or Learn.
class CustomerShellScreen extends StatefulWidget {
  const CustomerShellScreen({
    super.key,
    this.repository,
    this.initialSession,
    this.onFreelancerOrAdminAuthenticated,
  });

  final CustomerRepository? repository;
  final CustomerUserSession? initialSession;
  final VoidCallback? onFreelancerOrAdminAuthenticated;

  @override
  State<CustomerShellScreen> createState() => _CustomerShellScreenState();
}

class _CustomerShellScreenState extends State<CustomerShellScreen> {
  late final CustomerController _controller;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = CustomerController(
      repository: widget.repository ?? SampleCustomerRepository(),
      initialSession: widget.initialSession,
    );
    _controller.initialize();
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  Future<bool> _requireAuthentication(
    String promptMessage, {
    bool initialRegisterTab = true,
  }) async {
    if (_controller.isLoggedIn) return true;
    final result = await Navigator.of(context).push<bool>(
      MaterialPageRoute<bool>(
        builder: (_) => CustomerAuthScreen(
          controller: _controller,
          promptMessage: promptMessage,
          initialRegisterTab: initialRegisterTab,
          onFreelancerOrAdminAuthenticated:
              widget.onFreelancerOrAdminAuthenticated,
        ),
      ),
    );
    return result == true && _controller.isLoggedIn;
  }

  Future<void> _onTabSelected(int index) async {
    if (index == 0 || index == 1) {
      setState(() => _selectedIndex = index);
      return;
    }

    if (!_controller.isLoggedIn) {
      final prompt = switch (index) {
        2 => 'Apni service requests dekhne ke liye pehle Register ya Login karein.',
        3 => 'Service provider se chat karne ke liye pehle Register ya Login karein.',
        4 => 'Apna Customer profile dekhne ke liye pehle Register ya Login karein.',
        _ => 'Is feature ke liye pehle Register ya Login karein.',
      };
      final authenticated = await _requireAuthentication(prompt);
      if (!authenticated || !mounted) return;
    }

    setState(() => _selectedIndex = index);
  }

  void _openLearnCourses() {
    Navigator.of(context).push(
      MaterialPageRoute<void>(
        builder: (_) => Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            foregroundColor: ProviderTheme.ink,
            elevation: 0,
            title: const Text(
              'Learn Women Skills',
              style: TextStyle(fontWeight: FontWeight.w800, fontSize: 17),
            ),
          ),
          body: const LearnPage(),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final baseTheme = Theme.of(context);
    final customerTheme = baseTheme.copyWith(
      scaffoldBackgroundColor: ProviderTheme.bgTop,
      colorScheme: ColorScheme.fromSeed(
        seedColor: ProviderTheme.primary,
        primary: ProviderTheme.primary,
        surface: Colors.white,
      ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ProviderTheme.primary,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ProviderTheme.primary,
          minimumSize: const Size(0, 44),
        ),
      ),
    );

    return Theme(
      data: customerTheme,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
          final session = _controller.session;
          final pages = <Widget>[
            CustomerHomeScreen(
              controller: _controller,
              onOpenServicesTab: () => setState(() => _selectedIndex = 1),
              onRequireAuth: _requireAuthentication,
              onOpenLearnCourses: _openLearnCourses,
            ),
            CustomerServicesScreen(
              controller: _controller,
              onRequireAuth: _requireAuthentication,
            ),
            CustomerRequestsScreen(
              controller: _controller,
              onBrowseServices: () => setState(() => _selectedIndex = 1),
            ),
            CustomerChatListScreen(
              controller: _controller,
              onViewRequests: () => setState(() => _selectedIndex = 2),
            ),
            CustomerProfileScreen(
              controller: _controller,
              onOpenRequestsTab: () => setState(() => _selectedIndex = 2),
              onOpenLearnCourses: _openLearnCourses,
              onSignedOutToGuest: () => setState(() => _selectedIndex = 0),
            ),
          ];

          return Scaffold(
            backgroundColor: ProviderTheme.bgTop,
            appBar: AppBar(
              backgroundColor: Colors.white,
              foregroundColor: ProviderTheme.ink,
              elevation: 0,
              surfaceTintColor: Colors.transparent,
              title: Row(
                children: [
                  Container(
                    width: 34,
                    height: 34,
                    decoration: BoxDecoration(
                      color: ProviderTheme.primary,
                      borderRadius: BorderRadius.circular(10),
                    ),
                    child: const Icon(
                      Icons.auto_awesome_rounded,
                      color: Colors.white,
                      size: 18,
                    ),
                  ),
                  const SizedBox(width: 10),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'SkillHer',
                        style: TextStyle(
                          fontSize: 16,
                          fontWeight: FontWeight.w800,
                          color: ProviderTheme.ink,
                        ),
                      ),
                      Text(
                        session == null
                            ? 'Guest Mode'
                            : 'Customer • ${session.fullName}',
                        style: const TextStyle(
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                          color: ProviderTheme.muted,
                        ),
                      ),
                    ],
                  ),
                ],
              ),
              actions: [
                if (session == null)
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: FilledButton(
                      onPressed: () => _requireAuthentication(
                        'Register ya Login karein services book aur chat karne ke liye.',
                        initialRegisterTab: false,
                      ),
                      style: FilledButton.styleFrom(
                        backgroundColor: ProviderTheme.primary,
                        minimumSize: const Size(0, 36),
                        padding: const EdgeInsets.symmetric(horizontal: 14),
                      ),
                      child: const Text(
                        'Sign In',
                        style: TextStyle(
                          fontSize: 12.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                  )
                else
                  Padding(
                    padding: const EdgeInsets.only(right: 12),
                    child: ActionChip(
                      avatar: CircleAvatar(
                        backgroundColor: ProviderTheme.primary,
                        child: Text(
                          session.initials,
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 10,
                            fontWeight: FontWeight.w800,
                          ),
                        ),
                      ),
                      label: Text(
                        session.genderLabel,
                        style: const TextStyle(
                          fontSize: 11.5,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      onPressed: () => setState(() => _selectedIndex = 4),
                    ),
                  ),
              ],
            ),
            body: Container(
              decoration: const BoxDecoration(
                gradient: ProviderTheme.screenGradient,
              ),
              child: IndexedStack(
                index: _selectedIndex,
                children: pages,
              ),
            ),
            bottomNavigationBar: NavigationBar(
              backgroundColor: Colors.white,
              indicatorColor: ProviderTheme.primaryTint,
              selectedIndex: _selectedIndex,
              onDestinationSelected: _onTabSelected,
              destinations: const <NavigationDestination>[
                NavigationDestination(
                  icon: Icon(Icons.home_outlined),
                  selectedIcon:
                      Icon(Icons.home_rounded, color: ProviderTheme.primary),
                  label: 'Home',
                ),
                NavigationDestination(
                  icon: Icon(Icons.design_services_outlined),
                  selectedIcon: Icon(
                    Icons.design_services_rounded,
                    color: ProviderTheme.primary,
                  ),
                  label: 'Services',
                ),
                NavigationDestination(
                  icon: Icon(Icons.assignment_outlined),
                  selectedIcon: Icon(
                    Icons.assignment_rounded,
                    color: ProviderTheme.primary,
                  ),
                  label: 'My Requests',
                ),
                NavigationDestination(
                  icon: Icon(Icons.chat_bubble_outline_rounded),
                  selectedIcon: Icon(
                    Icons.chat_bubble_rounded,
                    color: ProviderTheme.primary,
                  ),
                  label: 'Chat',
                ),
                NavigationDestination(
                  icon: Icon(Icons.person_outline_rounded),
                  selectedIcon: Icon(
                    Icons.person_rounded,
                    color: ProviderTheme.primary,
                  ),
                  label: 'Profile',
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
