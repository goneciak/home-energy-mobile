import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/features/pairing/domain/pairing_flow.dart';

String pairingProblemText(AppLocalizations l10n, PairingProblem problem) =>
    switch (problem) {
      PairingProblem.codeInvalid => l10n.pairingErrorCode,
      PairingProblem.tooManyAttempts => l10n.pairingErrorTooMany,
      PairingProblem.notLinked => l10n.pairingErrorNotLinked,
      PairingProblem.cloudUnreachable => l10n.pairingErrorCloud,
      PairingProblem.pairedElsewhere => l10n.pairingErrorElsewhere,
      PairingProblem.unsupportedType => l10n.pairingErrorType,
      PairingProblem.roomInvalid => l10n.pairingErrorRoom,
      PairingProblem.nameInvalid => l10n.pairingErrorName,
      PairingProblem.forbidden => l10n.pairingErrorForbidden,
      PairingProblem.coreTooOld => l10n.pairingErrorCoreTooOld,
      PairingProblem.unreachable => l10n.pairingErrorUnreachable,
      PairingProblem.outcomeUnknown => l10n.pairingErrorUnknown,
      PairingProblem.otherHome => l10n.pairingErrorOtherHome,
      PairingProblem.generic => l10n.pairingErrorGeneric,
    };

String pairingEndText(AppLocalizations l10n, PairingEnd end) => switch (end) {
  PairingEnd.expired => l10n.pairingEndExpired,
  PairingEnd.refusedOnDevice => l10n.pairingEndRefused,
  PairingEnd.cancelled => l10n.pairingEndCancelled,
  PairingEnd.gone => l10n.pairingEndGone,
  PairingEnd.forbidden => l10n.pairingErrorForbidden,
  PairingEnd.coreTooOld => l10n.pairingErrorCoreTooOld,
  PairingEnd.generic => l10n.pairingErrorGeneric,
};
