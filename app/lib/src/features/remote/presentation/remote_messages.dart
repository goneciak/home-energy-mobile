import 'package:gi_core_api/gi_core_api.dart';
import 'package:gi_home/src/core/errors/failure_messages.dart';
import 'package:gi_home/src/core/l10n/l10n.dart';
import 'package:gi_home/src/features/remote/application/remote_connect_controller.dart';

/// Text for anything the remote sign-in screens can fail with.
String remoteErrorMessage(AppLocalizations l10n, Object error) =>
    switch (error) {
      FormatException() => l10n.remoteErrorAddress,
      RemoteConnectException(:final problem) => switch (problem) {
        RemoteProblem.noAppliances => l10n.remoteErrorNoAppliances,
        RemoteProblem.offline => l10n.remoteStateOffline,
        RemoteProblem.accessDenied => l10n.remoteStateAccessDenied,
        RemoteProblem.notSetUp => l10n.remoteErrorNotSetUp,
      },
      CloudFailure(:final kind) => switch (kind) {
        CloudFailureKind.invalidCredentials => l10n.remoteErrorCredentials,
        CloudFailureKind.rateLimited => l10n.errorRateLimited,
        CloudFailureKind.signInRequired => l10n.remoteErrorSignInRequired,
        CloudFailureKind.notAuthorized => l10n.remoteStateAccessDenied,
        CloudFailureKind.unreachable => l10n.remoteErrorCloudUnreachable,
        CloudFailureKind.tls => l10n.errorTlsUntrusted,
        CloudFailureKind.unexpected => l10n.remoteErrorUnexpected,
      },
      // 503 of the gateway: the appliance did not answer.
      ServerFailure(statusCode: 503) => l10n.remoteStateOffline,
      _ => failureMessage(l10n, error),
    };
