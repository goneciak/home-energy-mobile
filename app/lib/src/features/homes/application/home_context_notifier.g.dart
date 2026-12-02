// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'home_context_notifier.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The waits between the reads of the homes while they are unavailable.

@ProviderFor(homesRetryBackoff)
final homesRetryBackoffProvider = HomesRetryBackoffProvider._();

/// The waits between the reads of the homes while they are unavailable.

final class HomesRetryBackoffProvider
    extends $FunctionalProvider<List<Duration>, List<Duration>, List<Duration>>
    with $Provider<List<Duration>> {
  /// The waits between the reads of the homes while they are unavailable.
  HomesRetryBackoffProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homesRetryBackoffProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homesRetryBackoffHash();

  @$internal
  @override
  $ProviderElement<List<Duration>> $createElement($ProviderPointer pointer) =>
      $ProviderElement(pointer);

  @override
  List<Duration> create(Ref ref) {
    return homesRetryBackoff(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(List<Duration> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<List<Duration>>(value),
    );
  }
}

String _$homesRetryBackoffHash() => r'9e77d883228f42e8c040a02796416ff2531bb3dc';

/// The homes of the signed-in user on the connected GI Core.
///
/// `GET /homes` is read after login and restore, on every return to the
/// foreground, on pull-to-refresh ([refresh]) and when a refusal puts the
/// access in doubt. One request runs at a time. The same refusal asks again
/// at most once per [doubtCooldown], so a poller that keeps being refused
/// never turns into a loop. A new answer applies at once; a failed one keeps
/// the last confirmed homes, unless the access was in doubt. While there are
/// none to keep ([HomesUnavailable]), or an older GI Core is only remembered
/// ([HomesUnsupported] not yet answered in this session), it asks again on its
/// own in the foreground, waiting as [homesRetryBackoffProvider] says.

@ProviderFor(HomeContextNotifier)
final homeContextProvider = HomeContextNotifierProvider._();

/// The homes of the signed-in user on the connected GI Core.
///
/// `GET /homes` is read after login and restore, on every return to the
/// foreground, on pull-to-refresh ([refresh]) and when a refusal puts the
/// access in doubt. One request runs at a time. The same refusal asks again
/// at most once per [doubtCooldown], so a poller that keeps being refused
/// never turns into a loop. A new answer applies at once; a failed one keeps
/// the last confirmed homes, unless the access was in doubt. While there are
/// none to keep ([HomesUnavailable]), or an older GI Core is only remembered
/// ([HomesUnsupported] not yet answered in this session), it asks again on its
/// own in the foreground, waiting as [homesRetryBackoffProvider] says.
final class HomeContextNotifierProvider
    extends $NotifierProvider<HomeContextNotifier, HomeContext> {
  /// The homes of the signed-in user on the connected GI Core.
  ///
  /// `GET /homes` is read after login and restore, on every return to the
  /// foreground, on pull-to-refresh ([refresh]) and when a refusal puts the
  /// access in doubt. One request runs at a time. The same refusal asks again
  /// at most once per [doubtCooldown], so a poller that keeps being refused
  /// never turns into a loop. A new answer applies at once; a failed one keeps
  /// the last confirmed homes, unless the access was in doubt. While there are
  /// none to keep ([HomesUnavailable]), or an older GI Core is only remembered
  /// ([HomesUnsupported] not yet answered in this session), it asks again on its
  /// own in the foreground, waiting as [homesRetryBackoffProvider] says.
  HomeContextNotifierProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'homeContextProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$homeContextNotifierHash();

  @$internal
  @override
  HomeContextNotifier create() => HomeContextNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(HomeContext value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<HomeContext>(value),
    );
  }
}

String _$homeContextNotifierHash() =>
    r'30ccaf9d1d39d179d534bb2d26e55c22e02179ee';

/// The homes of the signed-in user on the connected GI Core.
///
/// `GET /homes` is read after login and restore, on every return to the
/// foreground, on pull-to-refresh ([refresh]) and when a refusal puts the
/// access in doubt. One request runs at a time. The same refusal asks again
/// at most once per [doubtCooldown], so a poller that keeps being refused
/// never turns into a loop. A new answer applies at once; a failed one keeps
/// the last confirmed homes, unless the access was in doubt. While there are
/// none to keep ([HomesUnavailable]), or an older GI Core is only remembered
/// ([HomesUnsupported] not yet answered in this session), it asks again on its
/// own in the foreground, waiting as [homesRetryBackoffProvider] says.

abstract class _$HomeContextNotifier extends $Notifier<HomeContext> {
  HomeContext build();
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref = this.ref as $Ref<HomeContext, HomeContext>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<HomeContext, HomeContext>,
              HomeContext,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, build);
  }
}
