import 'package:flutter/material.dart';

import '../../../core/models/skillher_models.dart';
import '../services/provider_controller.dart';
import '../services/provider_repository.dart';
import '../widgets/provider_theme.dart';
import 'provider_chat_screens.dart';
import 'provider_home_screen.dart';
import 'provider_profile_screen.dart';
import 'provider_requests_screen.dart';
import 'provider_services_screen.dart';

/// Main 5-Tab Service Provider Module Host:
/// Bottom Navigation: Home, My Services, Requests, Chat, Profile.
/// Strictly enforces that only Women (or Admin preview) can access Service Provider mode.
class ServiceProviderShellScreen extends StatefulWidget {
  const ServiceProviderShellScreen({
    super.key,
    this.providerId = 'u_ayesha01',
    this.providerName = 'Ayesha Younas',
    this.providerEmail = 'ayesha@skillher.pk',
    this.providerPhone = '+92 300 1234567',
    this.gender = UserGender.female,
    this.isAdminPreview = false,
    this.repository,
    this.onSwitchToClient,
    this.onSignOut,
  });

  final String providerId;
  final String providerName;
  final String providerEmail;
  final String providerPhone;
  final UserGender gender;
  final bool isAdminPreview;
  final ServiceProviderRepository? repository;
  final VoidCallback? onSwitchToClient;
  final VoidCallback? onSignOut;

  @override
  State<ServiceProviderShellScreen> createState() =>
      _ServiceProviderShellScreenState();
}

class _ServiceProviderShellScreenState
    extends State<ServiceProviderShellScreen> {
  late final ServiceProviderController _controller;
  int _selectedIndex = 0;

  @override
  void initState() {
    super.initState();
    _controller = ServiceProviderController(
      repository: widget.repository ??
          SampleServiceProviderRepository(
            initialProviderId: widget.providerId,
            initialName: widget.providerName,
            initialEmail: widget.providerEmail,
            initialPhone: widget.providerPhone,
          ),
      providerId: widget.providerId,
      initialName: widget.providerName,
      initialEmail: widget.providerEmail,
      initialPhone: widget.providerPhone,
    );
    if (widget.gender == UserGender.female || widget.isAdminPreview) {
      _controller.initialize();
    }
  }

  @override
  void dispose() {
    _controller.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    // Enforce "Only women can register as a Service Provider. Males cannot become a Service Provider."
    if (widget.gender != UserGender.female && !widget.isAdminPreview) {
      return Scaffold(
        body: Container(
          decoration:
              const BoxDecoration(gradient: ProviderTheme.screenGradient),
          child: Center(
            child: Padding(
              padding: const EdgeInsets.all(24),
              child: Container(
                constraints: const BoxConstraints(maxWidth: 420),
                padding: const EdgeInsets.all(24),
                decoration: ProviderTheme.cardDecoration(radius: 22),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const CircleAvatar(
                      radius: 28,
                      backgroundColor: ProviderTheme.roseTint,
                      child: Icon(
                        Icons.lock_outline_rounded,
                        color: ProviderTheme.berry,
                        size: 28,
                      ),
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Women-Only Service Provider Access',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ProviderTheme.ink,
                        fontSize: 18,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 8),
                    const Text(
                      'Only registered women accounts can open the Service Provider dashboard. Male accounts use Customer mode.',
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        color: ProviderTheme.muted,
                        fontSize: 13,
                        height: 1.45,
                      ),
                    ),
                    const SizedBox(height: 18),
                    if (widget.onSwitchToClient != null)
                      FilledButton(
                        onPressed: widget.onSwitchToClient,
                        style: FilledButton.styleFrom(
                          backgroundColor: ProviderTheme.berry,
                          minimumSize: const Size(double.infinity, 46),
                        ),
                        child: const Text('Switch to Customer Mode'),
                      ),
                  ],
                ),
              ),
            ),
          ),
        ),
      );
    }

    final providerTheme = Theme.of(context).copyWith(
      colorScheme: Theme.of(context).colorScheme.copyWith(
            primary: ProviderTheme.berry,
            secondary: ProviderTheme.orchid,
          ),
      filledButtonTheme: FilledButtonThemeData(
        style: FilledButton.styleFrom(
          backgroundColor: ProviderTheme.berry,
          foregroundColor: Colors.white,
          minimumSize: const Size(0, 44),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
      outlinedButtonTheme: OutlinedButtonThemeData(
        style: OutlinedButton.styleFrom(
          foregroundColor: ProviderTheme.ink,
          minimumSize: const Size(0, 42),
          side: const BorderSide(color: ProviderTheme.border),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
      ),
    );

    return Theme(
      data: providerTheme,
      child: AnimatedBuilder(
        animation: _controller,
        builder: (context, _) {
        final pendingBadgeCount = _controller.pendingRequestsCount;

        return Scaffold(
          appBar: AppBar(
            backgroundColor: Colors.white,
            elevation: 0,
            automaticallyImplyLeading: widget.isAdminPreview,
            title: Row(
              children: [
                Container(
                  width: 30,
                  height: 30,
                  decoration: BoxDecoration(
                    color: ProviderTheme.primary,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: const Icon(
                    Icons.auto_awesome,
                    color: Colors.white,
                    size: 16,
                  ),
                ),
                const SizedBox(width: 10),
                const Expanded(
                  child: Text(
                    'SkillHer • Freelancer',
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(
                      color: ProviderTheme.ink,
                      fontSize: 17,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                ),
              ],
            ),
            actions: [
              if (widget.onSwitchToClient != null)
                TextButton.icon(
                  onPressed: widget.onSwitchToClient,
                  icon: const Icon(Icons.swap_horiz_rounded, size: 18),
                  label: const Text('Client View'),
                ),
              if (widget.onSignOut != null)
                IconButton(
                  tooltip: 'Sign Out',
                  onPressed: widget.onSignOut,
                  icon: const Icon(
                    Icons.logout_rounded,
                    color: ProviderTheme.muted,
                  ),
                ),
            ],
            bottom: _controller.isBusy
                ? const PreferredSize(
                    preferredSize: Size.fromHeight(3),
                    child: LinearProgressIndicator(
                      color: ProviderTheme.berry,
                      backgroundColor: ProviderTheme.roseTint,
                    ),
                  )
                : PreferredSize(
                    preferredSize: const Size.fromHeight(1),
                    child: Container(height: 1, color: ProviderTheme.border),
                  ),
          ),
          body: Container(
            decoration:
                const BoxDecoration(gradient: ProviderTheme.screenGradient),
            child: _buildBody(),
          ),
          bottomNavigationBar: Container(
            decoration: const BoxDecoration(
              color: Colors.white,
              border: Border(top: BorderSide(color: ProviderTheme.border)),
            ),
            child: Center(
              heightFactor: 1,
              child: ConstrainedBox(
                constraints: const BoxConstraints(maxWidth: 700),
                child: NavigationBar(
                  backgroundColor: Colors.white,
                  elevation: 0,
                  selectedIndex: _selectedIndex,
                  indicatorColor: ProviderTheme.roseTint,
                  onDestinationSelected: (idx) =>
                      setState(() => _selectedIndex = idx),
                  destinations: <NavigationDestination>[
                    const NavigationDestination(
                      icon: Icon(Icons.home_outlined),
                      selectedIcon: Icon(
                        Icons.home_rounded,
                        color: ProviderTheme.berry,
                      ),
                      label: 'Home',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.design_services_outlined),
                      selectedIcon: Icon(
                        Icons.design_services_rounded,
                        color: ProviderTheme.berry,
                      ),
                      label: 'My Services',
                    ),
                    NavigationDestination(
                      icon: Badge(
                        isLabelVisible: pendingBadgeCount > 0,
                        label: Text('$pendingBadgeCount'),
                        backgroundColor: ProviderTheme.berry,
                        child: const Icon(Icons.inbox_outlined),
                      ),
                      selectedIcon: Badge(
                        isLabelVisible: pendingBadgeCount > 0,
                        label: Text('$pendingBadgeCount'),
                        backgroundColor: ProviderTheme.berry,
                        child: const Icon(
                          Icons.inbox_rounded,
                          color: ProviderTheme.berry,
                        ),
                      ),
                      label: 'Requests',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.chat_bubble_outline_rounded),
                      selectedIcon: Icon(
                        Icons.chat_bubble_rounded,
                        color: ProviderTheme.berry,
                      ),
                      label: 'Chat',
                    ),
                    const NavigationDestination(
                      icon: Icon(Icons.person_outline_rounded),
                      selectedIcon: Icon(
                        Icons.person_rounded,
                        color: ProviderTheme.berry,
                      ),
                      label: 'Profile',
                    ),
                  ],
                ),
              ),
            ),
          ),
        );
      },
      ),
    );
  }

  Widget _buildBody() {
    if (_controller.isInitialLoading) {
      return const Center(
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            CircularProgressIndicator(color: ProviderTheme.berry),
            SizedBox(height: 12),
            Text(
              'Loading Service Provider Dashboard...',
              style: TextStyle(
                color: ProviderTheme.muted,
                fontWeight: FontWeight.w600,
              ),
            ),
          ],
        ),
      );
    }

    if (_controller.loadError != null) {
      return Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: ProviderTheme.crimson,
                size: 40,
              ),
              const SizedBox(height: 10),
              Text(
                _controller.loadError!,
                textAlign: TextAlign.center,
                style: const TextStyle(color: ProviderTheme.ink),
              ),
              const SizedBox(height: 14),
              FilledButton(
                onPressed: _controller.initialize,
                style: FilledButton.styleFrom(
                  backgroundColor: ProviderTheme.berry,
                ),
                child: const Text('Retry'),
              ),
            ],
          ),
        ),
      );
    }

    return IndexedStack(
      index: _selectedIndex,
      children: <Widget>[
        ProviderHomeScreen(
          controller: _controller,
          onNavigateTab: (index) => setState(() => _selectedIndex = index),
          onOpenEditProfile: () => setState(() => _selectedIndex = 4),
        ),
        ProviderServicesScreen(controller: _controller),
        ProviderRequestsScreen(controller: _controller),
        ProviderChatListScreen(controller: _controller),
        ProviderProfileScreen(controller: _controller),
      ],
    );
  }
}
