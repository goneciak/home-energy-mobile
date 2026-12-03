/// A pairing of [DemoPairings].
final class DemoPairing {
  new(this.id, this.code, this.homeId, this.name, this.roomId, this.claimedAt);

  final String id;
  final String code;
  final String homeId;
  final String name;
  final String? roomId;
  final DateTime claimedAt;
  String state = 'AWAITING_CONFIRM';
  String? failureCode;
  String? deviceId;

  bool get isOpen => state == 'AWAITING_CONFIRM' || state == 'COMPLETING';

  Map<String, Object?> view() => {
    'pairingId': id,
    'state': state,
    'deviceId': state == 'COMPLETED' ? deviceId : null,
    'failureCode': failureCode,
    'deviceType': 'gi.boiler',
    'deviceLabel': 'GI Boiler',
    'name': name,
    'homeId': homeId,
  };
}

/// The pairings of the demo, with a device that confirms by itself: after
/// [confirmAfter] it counts as confirmed, after [completeAfter] as paired.
final class DemoPairings {
  /// The code the demo refuses, to show what a wrong one looks like.
  static const wrongCode = '0000-0000';

  static const confirmAfter = Duration(seconds: 6);
  static const completeAfter = Duration(seconds: 9);

  final _pairings = <DemoPairing>[];

  DemoPairing? byId(String id) =>
      _pairings.where((p) => p.id == id).firstOrNull;

  DemoPairing? byCode(String code) =>
      _pairings.where((p) => p.code == code).firstOrNull;

  void add(DemoPairing pairing) => _pairings.add(pairing);

  /// Moves [pairing] on as time passed; [create] makes its device.
  void advance(
    DemoPairing pairing,
    DateTime now,
    String Function(DemoPairing pairing) create,
  ) {
    if (!pairing.isOpen) return;
    final age = now.difference(pairing.claimedAt);
    if (age >= completeAfter) {
      pairing
        ..deviceId = create(pairing)
        ..state = 'COMPLETED';
    } else if (age >= confirmAfter) {
      pairing.state = 'COMPLETING';
    }
  }
}
