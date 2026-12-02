import 'dart:async';

import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/features/auth/application/auth_session_notifier.dart';
import 'package:gi_home/src/features/homes/application/data_scope.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'command_guard.g.dart';

/// Where a command stands, as far as changing the home is concerned.
enum CommandStanding {
  /// Sent and still waited for: the home should not be changed.
  pending,

  /// Ended without knowing whether it was carried out.
  unknown,

  /// Nothing the user could lose.
  settled,
}

/// Whether [failure] leaves it open that a command was carried out.
bool leavesOutcomeUnknown(ApiFailure failure) => switch (failure) {
  UnreachableFailure() ||
  TimeoutFailure() ||
  ServerFailure() ||
  UnexpectedResponseFailure() ||
  UnexpectedShapeFailure() => true,
  _ => false,
};

/// How many commands are in flight, and how often the home changed
/// under a command without a known outcome, which the user is
/// then told about.
typedef CommandGuardState = ({int pending, int abandoned});

/// Keeps the user from losing sight of a command when the home changes. It
/// never cancels, repeats or moves a command.
@Riverpod(keepAlive: true)
class CommandGuard extends _$CommandGuard {
  final _commands = <Object, CommandStanding>{};

  @override
  CommandGuardState build() {
    _commands.clear();
    ref.listen(dataScopeProvider.select((scope) => scope.key?.home), (
      previous,
      next,
    ) {
      if (previous == null || previous == next || _commands.isEmpty) return;
      // Signing out ends everything; there is no other home to move to.
      if (ref.read(currentUserProvider) == null) return;
      _commands.clear();
      state = (pending: 0, abandoned: state.abandoned + 1);
    });
    return (pending: 0, abandoned: 0);
  }

  /// Records where the command [id] stands.
  void report(Object id, CommandStanding standing) {
    if (standing == CommandStanding.settled) {
      if (_commands.remove(id) == null) return;
    } else {
      _commands[id] = standing;
    }
    final pending = _commands.values
        .where((standing) => standing == CommandStanding.pending)
        .length;
    if (pending != state.pending) {
      state = (pending: pending, abandoned: state.abandoned);
    }
  }

  /// Marks a request as in flight until the returned call, whatever happens
  /// to the screen that sent it.
  void Function() hold() {
    final id = Object();
    report(id, CommandStanding.pending);
    return () {
      if (ref.mounted) report(id, CommandStanding.settled);
    };
  }
}

extension CommandGuarding on Ref {
  /// The guard a command controller reports the command [id] to; the command
  /// is forgotten with the controller.
  CommandGuard guardCommands(Object id) {
    final guard = read(commandGuardProvider.notifier);
    onDispose(
      () => scheduleMicrotask(() {
        try {
          guard.report(id, CommandStanding.settled);
        } on Object {
          // The whole app is going away.
        }
      }),
    );
    return guard;
  }
}
