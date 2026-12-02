import 'package:gi_core_api/gi_core_api.dart';
import 'package:riverpod_annotation/riverpod_annotation.dart';

part 'home_access_doubts.g.dart';

/// A refusal that may mean the user's access to a home changed.
typedef AccessDoubt = ({int sequence, String code});

/// Collects refusals that call for reading the homes again: `HOME_FORBIDDEN`,
/// `HOME_NOT_FOUND`, `HTTP_403` and `DEVICE_NOT_FOUND` (for the open
/// device). It only records them; `HomeContextNotifier` decides when to ask.
@Riverpod(keepAlive: true)
class HomeAccessDoubts extends _$HomeAccessDoubts {
  @override
  AccessDoubt? build() => null;

  /// Records [error] if it is such a refusal.
  void report(Object error) {
    if (error is! ApiFailure) return;
    if (error.isHomeAccessFailure ||
        error.code == GiErrorCodes.forbidden ||
        error.code == GiErrorCodes.deviceNotFound) {
      state = (sequence: (state?.sequence ?? 0) + 1, code: error.code);
    }
  }
}
