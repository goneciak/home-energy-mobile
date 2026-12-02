// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'command_guard.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// Keeps the user from losing sight of a command when the home changes. It
/// never cancels, repeats or moves a command.

@ProviderFor(CommandGuard)
final commandGuardProvider = CommandGuardProvider._();

/// Keeps the user from losing sight of a command when the home changes. It
/// never cancels, repeats or moves a command.
final class CommandGuardProvider
    extends $NotifierProvider<CommandGuard, CommandGuardState> {
  /// Keeps the user from losing sight of a command when the home changes. It
  /// never cancels, repeats or moves a command.
  CommandGuardProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'commandGuardProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$commandGuardHash();

  @$internal
  @override
  CommandGuard create() => CommandGuard();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(CommandGuardState value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<CommandGuardState>(value),
    );
  }
}

String _$commandGuardHash() => r'2dbbd36aef0a6908b54c063f7423998bec84da92';

/// Keeps the user from losing sight of a command when the home changes. It
/// never cancels, repeats or moves a command.

abstract class _$CommandGuard extends $Notifier<CommandGuardState> {
  CommandGuardState build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<CommandGuardState, CommandGuardState>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<CommandGuardState, CommandGuardState>,
              CommandGuardState,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
