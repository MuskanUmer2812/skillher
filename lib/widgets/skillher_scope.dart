import 'package:flutter/material.dart';

import '../core/state/skillher_app_state.dart';

/// InheritedNotifier providing [SkillHerAppState] to all screens without
/// third-party state packages.
class SkillHerScope extends InheritedNotifier<SkillHerAppState> {
  const SkillHerScope({
    super.key,
    required SkillHerAppState state,
    required super.child,
  }) : super(notifier: state);

  /// Returns the ancestor [SkillHerAppState], or `null` when rendered standalone.
  static SkillHerAppState? maybeOf(BuildContext context) {
    return context
        .dependOnInheritedWidgetOfExactType<SkillHerScope>()
        ?.notifier;
  }

  /// Returns the ancestor [SkillHerAppState] (throws if missing).
  static SkillHerAppState of(BuildContext context) {
    final state = maybeOf(context);
    assert(state != null, 'No SkillHerScope found in widget tree.');
    return state!;
  }
}
