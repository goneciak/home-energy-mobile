/// What a home endpoint answers: a `status` and a `body`, or an error `code`
/// that the caller wraps in the GI Core error envelope.
typedef DemoHomeReply = ({int status, Object? body, String? code});

/// The memberships of the demo homes, kept in memory.
///
/// The demo user ([selfId]) owns [firstHomeId] and the empty
/// [workshopHomeId], only looks at
/// [secondHomeId] and has not joined [invitedHomeId] until the demo
/// invitation ([invitationToken]) is accepted. The answers follow GI Core:
/// only an owner reads the members, every change is the owner's, anyone may
/// leave, and a home keeps at least one owner.
final class DemoHomes {
  new({
    required this.selfId,
    required this.firstHomeId,
    required this.secondHomeId,
    required this.invitedHomeId,
    required this.workshopHomeId,
  }) {
    _members = {
      firstHomeId: [
        _member(selfId, 'OWNER', 'demo@gi-home.invalid', 'Demo', 'GI Home'),
        _member(
          'demo-member',
          'MEMBER',
          'anna@gi-home.invalid',
          'Anna',
          'Kowalska',
        ),
        _member('demo-viewer', 'VIEWER', 'jan@gi-home.invalid', null, null),
      ],
      secondHomeId: [
        _member(
          'demo-other-owner',
          'OWNER',
          'wlasciciel@gi-home.invalid',
          'Ewa',
          'Nowak',
        ),
        _member(selfId, 'VIEWER', 'demo@gi-home.invalid', 'Demo', 'GI Home'),
      ],
      workshopHomeId: [
        _member(selfId, 'OWNER', 'demo@gi-home.invalid', 'Demo', 'GI Home'),
      ],
      invitedHomeId: [
        _member(
          'demo-parent',
          'OWNER',
          'rodzice@gi-home.invalid',
          'Maria',
          'Demo',
        ),
      ],
    };
  }

  /// The one invitation token of the demo; it is used up when accepted.
  static const invitationToken = 'DEMO-INVITATION';

  final String selfId;
  final String firstHomeId;
  final String secondHomeId;
  final String invitedHomeId;
  final String workshopHomeId;

  late final Map<String, String> _names = {
    firstHomeId: 'Mój dom',
    secondHomeId: 'Domek letniskowy',
    invitedHomeId: 'Dom rodziców',
    workshopHomeId: 'Warsztat',
  };

  late final Map<String, List<Map<String, Object?>>> _members;
  bool _invitationUsed = false;

  static Map<String, Object?> _member(
    String userId,
    String role,
    String email,
    String? firstName,
    String? lastName,
  ) => {
    'userId': userId,
    'role': role,
    'email': email,
    'firstName': firstName,
    'lastName': lastName,
  };

  Map<String, Object?>? _self(String homeId) {
    for (final member in _members[homeId] ?? const <Map<String, Object?>>[]) {
      if (member['userId'] == selfId) return member;
    }
    return null;
  }

  /// `GET /homes`: the homes the user belongs to, sorted by name.
  List<Map<String, Object?>> homes() {
    final rows = [
      for (final id in _names.keys)
        if (_self(id) case final self?)
          {'id': id, 'name': _names[id], 'role': self['role']},
    ]..sort((a, b) => '${a['name']}'.compareTo('${b['name']}'));
    return rows;
  }

  static const DemoHomeReply _noContent = (status: 204, body: null, code: null);

  static DemoHomeReply _error(int status, String code) =>
      (status: status, body: null, code: code);

  /// `GET /homes/:homeId/members`: owners only.
  DemoHomeReply members(String homeId) {
    final self = _self(homeId);
    if (!_members.containsKey(homeId) || self == null) {
      return _error(404, 'HOME_NOT_FOUND');
    }
    if (self['role'] != 'OWNER') return _error(403, 'HOME_FORBIDDEN');
    return (status: 200, body: _members[homeId], code: null);
  }

  /// `PATCH /homes/:homeId`: owners only.
  DemoHomeReply rename(String homeId, Object? body) {
    final name = body is Map<String, Object?> ? body['name'] : null;
    if (name is! String || name.isEmpty || name.runes.length > 80) {
      return _error(400, 'VALIDATION_FAILED');
    }
    final denied = _ownerOnly(homeId);
    if (denied != null) return denied;
    _names[homeId] = name.trim();
    return (
      status: 200,
      body: {'id': homeId, 'name': _names[homeId]},
      code: null,
    );
  }

  /// Whether the device of [fromHomeId] may be moved to [targetHomeId]: the
  /// user must own both (`PUT /homes/devices/:deviceId/home`).
  DemoHomeReply move(String fromHomeId, String targetHomeId) {
    if (_self(fromHomeId) == null) return _error(404, 'DEVICE_NOT_FOUND');
    return _ownerOnly(fromHomeId) ?? _ownerOnly(targetHomeId) ?? _noContent;
  }

  /// `PUT /homes/:homeId/members/:userId/role`.
  DemoHomeReply changeRole(String homeId, String userId, Object? body) {
    final denied = _ownerOnly(homeId);
    if (denied != null) return denied;
    final role = body is Map<String, Object?> ? body['role'] : null;
    if (role != 'OWNER' && role != 'MEMBER' && role != 'VIEWER') {
      return _error(400, 'VALIDATION_FAILED');
    }
    final target = _find(homeId, userId);
    if (target == null) return _error(404, 'MEMBER_NOT_FOUND');
    if (target['role'] == 'OWNER' && role != 'OWNER' && _owners(homeId) <= 1) {
      return _error(409, 'LAST_OWNER');
    }
    target['role'] = role;
    return _noContent;
  }

  /// `DELETE /homes/:homeId/members/:userId`: an owner removes anyone, anyone
  /// may remove themselves.
  DemoHomeReply remove(String homeId, String userId) {
    if (userId != selfId) {
      final denied = _ownerOnly(homeId);
      if (denied != null) return denied;
    } else if (_self(homeId) == null) {
      return _error(404, 'HOME_NOT_FOUND');
    }
    final target = _find(homeId, userId);
    if (target == null) return _error(404, 'MEMBER_NOT_FOUND');
    if (target['role'] == 'OWNER' && _owners(homeId) <= 1) {
      return _error(409, 'LAST_OWNER');
    }
    _members[homeId]!.remove(target);
    return _noContent;
  }

  /// `POST /homes/invitations/accept`: the demo token joins
  /// [invitedHomeId] as a member, once.
  DemoHomeReply accept(Object? body) {
    final token = body is Map<String, Object?> ? body['token'] : null;
    if (token != invitationToken || _invitationUsed) {
      return _error(404, 'INVITE_INVALID');
    }
    _invitationUsed = true;
    _members[invitedHomeId]!.add(
      _member(selfId, 'MEMBER', 'demo@gi-home.invalid', 'Demo', 'GI Home'),
    );
    return (
      status: 200,
      body: {'homeId': invitedHomeId, 'role': 'MEMBER'},
      code: null,
    );
  }

  DemoHomeReply? _ownerOnly(String homeId) {
    final self = _self(homeId);
    if (self == null) return _error(404, 'HOME_NOT_FOUND');
    return self['role'] == 'OWNER' ? null : _error(403, 'HOME_FORBIDDEN');
  }

  Map<String, Object?>? _find(String homeId, String userId) {
    for (final member in _members[homeId] ?? const <Map<String, Object?>>[]) {
      if (member['userId'] == userId) return member;
    }
    return null;
  }

  int _owners(String homeId) => [
    for (final member in _members[homeId]!)
      if (member['role'] == 'OWNER') member,
  ].length;
}
