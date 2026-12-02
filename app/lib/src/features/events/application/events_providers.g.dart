// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'events_providers.dart';

// **************************************************************************
// RiverpodGenerator
// **************************************************************************

// GENERATED CODE - DO NOT MODIFY BY HAND
// ignore_for_file: type=lint, type=warning
/// The events endpoint of the saved appliance; only read once signed in,
/// i.e. when a client exists.

@ProviderFor(deviceEventsReadSource)
final deviceEventsReadSourceProvider = DeviceEventsReadSourceProvider._();

/// The events endpoint of the saved appliance; only read once signed in,
/// i.e. when a client exists.

final class DeviceEventsReadSourceProvider
    extends
        $FunctionalProvider<
          DeviceEventsReadSource,
          DeviceEventsReadSource,
          DeviceEventsReadSource
        >
    with $Provider<DeviceEventsReadSource> {
  /// The events endpoint of the saved appliance; only read once signed in,
  /// i.e. when a client exists.
  DeviceEventsReadSourceProvider._()
    : super(
        from: null,
        argument: null,
        retry: null,
        name: r'deviceEventsReadSourceProvider',
        isAutoDispose: false,
        dependencies: null,
        $allTransitiveDependencies: null,
      );

  @override
  String debugGetCreateSourceHash() => _$deviceEventsReadSourceHash();

  @$internal
  @override
  $ProviderElement<DeviceEventsReadSource> $createElement(
    $ProviderPointer pointer,
  ) => $ProviderElement(pointer);

  @override
  DeviceEventsReadSource create(Ref ref) {
    return deviceEventsReadSource(ref);
  }

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(DeviceEventsReadSource value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<DeviceEventsReadSource>(value),
    );
  }
}

String _$deviceEventsReadSourceHash() =>
    r'81ff3ca5338a0d083eadf5be277e2c50de43ac77';

/// `GET /devices/:id/events`, polled every [FreshnessPolicy.deviceEvents]
/// while the events screen is visible and the app is in the foreground.
///
/// The limit starts at [DeviceEventsPaging.defaultLimit] and only grows, by
/// [loadMore], up to what GI Core allows; there is no cursor, so "more" asks
/// for the newest events again with a larger limit. A route this GI Core
/// lacks (`HTTP_404`), a missing device (404) or a refusal (403) stop the
/// polling; only an explicit [refresh] asks again.

@ProviderFor(DeviceEventsNotifier)
final deviceEventsProvider = DeviceEventsNotifierFamily._();

/// `GET /devices/:id/events`, polled every [FreshnessPolicy.deviceEvents]
/// while the events screen is visible and the app is in the foreground.
///
/// The limit starts at [DeviceEventsPaging.defaultLimit] and only grows, by
/// [loadMore], up to what GI Core allows; there is no cursor, so "more" asks
/// for the newest events again with a larger limit. A route this GI Core
/// lacks (`HTTP_404`), a missing device (404) or a refusal (403) stop the
/// polling; only an explicit [refresh] asks again.
final class DeviceEventsNotifierProvider
    extends $NotifierProvider<DeviceEventsNotifier, PolledData<EventsData>> {
  /// `GET /devices/:id/events`, polled every [FreshnessPolicy.deviceEvents]
  /// while the events screen is visible and the app is in the foreground.
  ///
  /// The limit starts at [DeviceEventsPaging.defaultLimit] and only grows, by
  /// [loadMore], up to what GI Core allows; there is no cursor, so "more" asks
  /// for the newest events again with a larger limit. A route this GI Core
  /// lacks (`HTTP_404`), a missing device (404) or a refusal (403) stop the
  /// polling; only an explicit [refresh] asks again.
  DeviceEventsNotifierProvider._({
    required DeviceEventsNotifierFamily super.from,
    required String super.argument,
  }) : super(
         retry: null,
         name: r'deviceEventsProvider',
         isAutoDispose: true,
         dependencies: null,
         $allTransitiveDependencies: null,
       );

  @override
  String debugGetCreateSourceHash() => _$deviceEventsNotifierHash();

  @override
  String toString() {
    return r'deviceEventsProvider'
        ''
        '($argument)';
  }

  @$internal
  @override
  DeviceEventsNotifier create() => DeviceEventsNotifier();

  /// {@macro riverpod.override_with_value}
  Override overrideWithValue(PolledData<EventsData> value) {
    return $ProviderOverride(
      origin: this,
      providerOverride: $SyncValueProvider<PolledData<EventsData>>(value),
    );
  }

  @override
  bool operator ==(Object other) {
    return other is DeviceEventsNotifierProvider && other.argument == argument;
  }

  @override
  int get hashCode {
    return argument.hashCode;
  }
}

String _$deviceEventsNotifierHash() =>
    r'383e8759d7b773afe9e46436d5a6631047629310';

/// `GET /devices/:id/events`, polled every [FreshnessPolicy.deviceEvents]
/// while the events screen is visible and the app is in the foreground.
///
/// The limit starts at [DeviceEventsPaging.defaultLimit] and only grows, by
/// [loadMore], up to what GI Core allows; there is no cursor, so "more" asks
/// for the newest events again with a larger limit. A route this GI Core
/// lacks (`HTTP_404`), a missing device (404) or a refusal (403) stop the
/// polling; only an explicit [refresh] asks again.

final class DeviceEventsNotifierFamily extends $Family
    with
        $ClassFamilyOverride<
          DeviceEventsNotifier,
          PolledData<EventsData>,
          PolledData<EventsData>,
          PolledData<EventsData>,
          String
        > {
  DeviceEventsNotifierFamily._()
    : super(
        retry: null,
        name: r'deviceEventsProvider',
        dependencies: null,
        $allTransitiveDependencies: null,
        isAutoDispose: true,
      );

  /// `GET /devices/:id/events`, polled every [FreshnessPolicy.deviceEvents]
  /// while the events screen is visible and the app is in the foreground.
  ///
  /// The limit starts at [DeviceEventsPaging.defaultLimit] and only grows, by
  /// [loadMore], up to what GI Core allows; there is no cursor, so "more" asks
  /// for the newest events again with a larger limit. A route this GI Core
  /// lacks (`HTTP_404`), a missing device (404) or a refusal (403) stop the
  /// polling; only an explicit [refresh] asks again.

  DeviceEventsNotifierProvider call(String deviceId) =>
      DeviceEventsNotifierProvider._(argument: deviceId, from: this);

  @override
  String toString() => r'deviceEventsProvider';
}

/// `GET /devices/:id/events`, polled every [FreshnessPolicy.deviceEvents]
/// while the events screen is visible and the app is in the foreground.
///
/// The limit starts at [DeviceEventsPaging.defaultLimit] and only grows, by
/// [loadMore], up to what GI Core allows; there is no cursor, so "more" asks
/// for the newest events again with a larger limit. A route this GI Core
/// lacks (`HTTP_404`), a missing device (404) or a refusal (403) stop the
/// polling; only an explicit [refresh] asks again.

abstract class _$DeviceEventsNotifier
    extends $Notifier<PolledData<EventsData>> {
  late final _$args = ref.$arg as String;
  String get deviceId => _$args;

  PolledData<EventsData> build(String deviceId);
  @$mustCallSuper
  @override
  WhenComplete runBuild() {
    final ref =
        this.ref as $Ref<PolledData<EventsData>, PolledData<EventsData>>;
    final element =
        ref.element
            as $ClassProviderElement<
              AnyNotifier<PolledData<EventsData>, PolledData<EventsData>>,
              PolledData<EventsData>,
              Object?,
              Object?
            >;
    return element.handleCreate(ref, () => build(_$args));
  }
}
