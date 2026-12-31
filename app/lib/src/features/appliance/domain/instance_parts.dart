import 'package:gi_core_api/gi_core_api.dart';
import 'package:meta/meta.dart';

/// Which GI Home a saved instance is, however the phone reaches it: its
/// stable local id (scoping everything stored for it, the selected home
/// included), the fingerprint, the names and the remembered user.
@immutable
final class InstanceIdentity {
  const new({
    required this.profileId,
    required this.label,
    this.customLabel,
    this.deviceName,
    this.initializedAt,
    this.lastUserEmail,
    this.lastUserId,
  });

  /// Throws on anything that is not a stored identity.
  factory fromJson(Map<String, Object?> json) {
    final profileId = json['profileId']! as String;
    if (profileId.isEmpty) throw const FormatException('empty profile id');
    final initializedAt = json['initializedAt'] as String?;
    return InstanceIdentity(
      profileId: profileId,
      label: json['label']! as String,
      customLabel: json['customLabel'] as String?,
      deviceName: json['deviceName'] as String?,
      initializedAt: initializedAt == null
          ? null
          : DateTime.parse(initializedAt),
      lastUserEmail: json['lastUserEmail'] as String?,
      lastUserId: json['lastUserId'] as String?,
    );
  }

  final String profileId;

  /// The appliance's own name, or its address.
  final String label;

  /// The name the user gave it on this phone.
  final String? customLabel;
  final String? deviceName;

  /// The fingerprint; `null` until the appliance is set up.
  final DateTime? initializedAt;
  final String? lastUserEmail;
  final String? lastUserId;

  Map<String, Object?> toJson() => {
    'profileId': profileId,
    'label': label,
    'customLabel': ?customLabel,
    'deviceName': ?deviceName,
    'initializedAt': ?initializedAt?.toUtc().toIso8601String(),
    'lastUserEmail': ?lastUserEmail,
    'lastUserId': ?lastUserId,
  };
}

/// How the phone reaches an instance: directly in the home network
/// ([LanPath]) or through GI Cloud ([RemotePath]).
sealed class ConnectionPath {
  const new();

  /// Throws on anything that is not a stored path of a known kind.
  factory fromJson(Map<String, Object?> json) => switch (json['type']) {
    LanPath.type => LanPath.fromJson(json),
    RemotePath.type => RemotePath.fromJson(json),
    final other => throw FormatException('unknown path type $other'),
  };

  Map<String, Object?> toJson();
}

/// A direct connection in the home network.
@immutable
final class LanPath extends ConnectionPath {
  const new({
    required this.baseUrl,
    required this.hosts,
    this.cleartextNoticeShown = false,
    this.relay,
  });

  factory fromJson(Map<String, Object?> json) {
    final baseUrl = json['baseUrl']! as String;
    // An address that no longer parses cannot be connected to.
    ApplianceAddress.parse(baseUrl);
    return LanPath(
      baseUrl: baseUrl,
      hosts: [
        if (json['hosts'] case final List<Object?> hosts)
          ...hosts.whereType<String>(),
      ],
      cleartextNoticeShown: json['cleartextNoticeShown'] == true,
      relay: _relayFrom(json['relay']),
    );
  }

  /// A link that does not validate is dropped; the home address stays.
  static RemotePath? _relayFrom(Object? json) {
    if (json is! Map<String, Object?>) return null;
    try {
      return RemotePath.fromJson(json);
    } on Object {
      return null;
    }
  }

  static const type = 'lan';

  /// The active origin.
  final String baseUrl;

  /// Origins the instance has answered on, most recent first.
  final List<String> hosts;

  /// Whether the "not encrypted" notice was acknowledged.
  final bool cleartextNoticeShown;

  /// The way through GI Cloud, used when this one does not answer.
  final RemotePath? relay;

  @override
  Map<String, Object?> toJson() => {
    'type': type,
    'baseUrl': baseUrl,
    'hosts': hosts,
    'cleartextNoticeShown': cleartextNoticeShown,
    if (relay case final relay?)
      'relay': {...relay.link.toJson(), 'baseUrl': relay.baseUrl},
  };
}

/// Which appliance of which GI Cloud console a remote instance is. Holds no
/// secrets; the cloud token lives in secure storage.
@immutable
final class RemoteLink {
  const new({required this.cloudOrigin, required this.applianceId});

  /// Throws on anything that is not a stored link.
  factory fromJson(Map<String, Object?> json) {
    final cloudOrigin = json['cloudOrigin']! as String;
    final applianceId = json['applianceId']! as String;
    parseCloudOrigin(cloudOrigin);
    if (!applianceIdPattern.hasMatch(applianceId)) {
      throw const FormatException('not an appliance id');
    }
    return RemoteLink(cloudOrigin: cloudOrigin, applianceId: applianceId);
  }

  /// The console address, `https`.
  final String cloudOrigin;
  final String applianceId;

  Map<String, Object?> toJson() => {
    'cloudOrigin': cloudOrigin,
    'applianceId': applianceId,
  };

  @override
  bool operator ==(Object other) =>
      other is RemoteLink &&
      other.cloudOrigin == cloudOrigin &&
      other.applianceId == applianceId;

  @override
  int get hashCode => Object.hash(cloudOrigin, applianceId);
}

/// A connection through the GI Cloud gateway.
@immutable
final class RemotePath extends ConnectionPath {
  const new({
    required this.link,
    required this.baseUrl,
    this.cleartextNoticeShown = false,
  });

  /// Rejects an address that is not the linked appliance's own: the gateway
  /// cookie goes to [baseUrl].
  factory fromJson(Map<String, Object?> json) {
    final link = RemoteLink.fromJson(json);
    final baseUrl = json['baseUrl']! as String;
    if (!isRemoteOrigin(
      Uri.parse(baseUrl),
      Uri.parse(link.cloudOrigin),
      link.applianceId,
    )) {
      throw const FormatException('not a remote address of this appliance');
    }
    return RemotePath(
      link: link,
      baseUrl: baseUrl,
      cleartextNoticeShown: json['cleartextNoticeShown'] == true,
    );
  }

  static const type = 'remote';

  final RemoteLink link;

  /// `https://<applianceId>.<remote domain>`.
  final String baseUrl;

  /// Whether the "not encrypted" notice was acknowledged while no address at
  /// home was known yet; only then is one looked for without asking.
  final bool cleartextNoticeShown;

  @override
  Map<String, Object?> toJson() => {
    'type': type,
    ...link.toJson(),
    'baseUrl': baseUrl,
    if (cleartextNoticeShown) 'cleartextNoticeShown': true,
  };
}
