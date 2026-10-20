import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter/foundation.dart';

import 'user_service.dart';

/// Trusted username integration (Phase 2D.13F.1).
///
/// Username ownership and uniqueness are enforced server-side by the
/// claimUsername / changeUsername Callables (functions/usernames.js): the
/// migration gate must be enabled server-side for any successful call, and
/// mirror writes (users/*, user_profiles/*) happen inside the backend
/// transaction. This client never writes usernames to Firestore and never
/// falls back to legacy mirror writes when a Callable fails;
/// failed-precondition (e.g. gate off) surfaces a user-safe explanation and
/// the username stays unchanged.
///
/// Backend contract (do not invent):
/// - request:  {username: string}
/// - response: {username: string, status: 'claimed' | 'renamed' | 'already-owned'}
/// - errors:   invalid-argument | unauthenticated | already-exists |
///             failed-precondition | (transport) availability/network
final RegExp kUsernameRule = RegExp(r'^[a-z0-9_]{3,20}$');

const String kUsernameFormatMessage =
    'Username must be 3 to 20 characters and use only lowercase letters, numbers, or underscore.';

const String kGenericUsernameMessage =
    'Could not change your username right now. Please try again.';

const String kGateOffMessage =
    'Username changes are temporarily unavailable while we finish maintenance. Your username is unchanged.';

// Backend failed-precondition bodies are curated user-facing states, but they
// are never passed through raw: matches against these fixed literals map to
// app messages; anything else degrades to the generic failure.
const String _kGateOffBackendMessage =
    'Username service is disabled until the existing-user migration completes.';
const String _kManualReviewBackendMessage =
    'That username needs manual migration review before it can be claimed.';
const String _kForeignPriorBackendMessage =
    'Current username is owned by another account; contact support.';

/// Which callable performs the transaction. Kept explicit so tests can observe
/// routing without an emulator.
enum UsernameCallableEndpoint { claimUsername, changeUsername }

enum UsernameReservationStatus { claimed, renamed, alreadyOwned }

class UsernameChangeResult {
  final String username;
  final UsernameReservationStatus status;

  const UsernameChangeResult({required this.username, required this.status});
}

/// Outcome of the edit-profile save pipeline; drives the screen shell. A
/// non-empty [userMessage] is an error the user must see; the screen stays
/// open with controllers untouched (username preserved). [usernameCommitted]
/// becomes true only after the backend confirmed the reservation, so the
/// screen can advance its baseline username even if the follow-up details
/// save then failed.
class ProfileEditSaveOutcome {
  final String userMessage;
  final bool usernameCommitted;
  final bool detailsCommitted;

  const ProfileEditSaveOutcome({
    required this.userMessage,
    required this.usernameCommitted,
    required this.detailsCommitted,
  });

  bool get success => userMessage.isEmpty;
}

String normalizeUsernameValue(String raw) => raw.trim().toLowerCase();

bool usernameRuleHasMatch(String normalized) => kUsernameRule.hasMatch(normalized);

/// Pure decision helper: whether a username edit requires the trusted Callable.
bool usernameChanged(String current, String next) {
  return normalizeUsernameValue(current) != normalizeUsernameValue(next);
}

/// Pure display helper: renders an @-badge for claimed usernames and nothing
/// for the unclaimed sentinel ''. Screens must never render an isolated '@'.
String usernameBadge(String username) {
  final normalized = normalizeUsernameValue(username);
  return normalized.isEmpty ? '' : '@$normalized';
}

/// Pure parse of the backend result. Only the documented shape and statuses
/// are accepted; anything else becomes a generic failure (never a crash and
/// never raw data surfaced to the UI).
UsernameChangeResult parseUsernameResult(Object? data) {
  if (data is! Map) {
    throw StateError(kGenericUsernameMessage);
  }
  final username = (data['username'] as String?)?.trim() ?? '';
  final status = (data['status'] as String?)?.trim() ?? '';
  final UsernameReservationStatus mapped = switch (status) {
    'claimed' => UsernameReservationStatus.claimed,
    'renamed' => UsernameReservationStatus.renamed,
    'already-owned' => UsernameReservationStatus.alreadyOwned,
    _ => throw StateError(kGenericUsernameMessage),
  };
  if (username.isEmpty || !usernameRuleHasMatch(username)) {
    throw StateError(kGenericUsernameMessage);
  }
  return UsernameChangeResult(username: username, status: mapped);
}

/// Maps a Callable failure (or timeout) to a user-safe [UserServiceException].
/// Backend details are never surfaced raw: curated states map to fixed app
/// messages; everything else falls back to the generic retry message.
UserServiceException mapUsernameCallError(Object error) {
  if (error is TimeoutException) {
    return const UserServiceException(
      'Request timed out. Please check your network and try again.',
    );
  }
  if (error is! FirebaseFunctionsException) {
    return const UserServiceException(kGenericUsernameMessage);
  }
  switch (error.code) {
    case 'invalid-argument':
      return const UserServiceException(kUsernameFormatMessage);
    case 'unauthenticated':
      return const UserServiceException('You need to sign in again.');
    case 'already-exists':
      return const UserServiceException('That username is already taken.');
    case 'failed-precondition':
      final detail = error.message ?? '';
      if (detail.contains(_kGateOffBackendMessage)) {
        return const UserServiceException(kGateOffMessage);
      }
      if (detail.contains(_kManualReviewBackendMessage)) {
        return const UserServiceException(
          'That username needs manual review before it can be claimed. Please try a different one.',
        );
      }
      if (detail.contains(_kForeignPriorBackendMessage)) {
        return const UserServiceException(
          'Your current username is owned by another account. Please contact support.',
        );
      }
      return const UserServiceException(kGenericUsernameMessage);
    case 'unavailable':
      return const UserServiceException(
        'The backend is not reachable right now. Please try again in a moment.',
      );
    default:
      return const UserServiceException(kGenericUsernameMessage);
  }
}

/// Test seam for the real Callable invocation. Implementations receive the
/// endpoint and the already-normalized username and resolve with the raw
/// backend payload (null or malformed payloads fail result parsing).
typedef UsernameCallable =
    Future<Map<String, dynamic>?> Function(
      UsernameCallableEndpoint endpoint,
      String normalizedUsername,
    );

class UsernameService {
  static final FirebaseFunctions _functions = _initFunctions();

  // The backend deploys to the default region; route to a local emulator only
  // when explicitly configured via --dart-define (no effect otherwise). This
  // mirrors the HouseService transport exactly.
  static FirebaseFunctions _initFunctions() {
    final functions = FirebaseFunctions.instance;
    const host = String.fromEnvironment('FUNCTIONS_EMULATOR_HOST', defaultValue: '');
    if (host.isNotEmpty) {
      functions.useFunctionsEmulator(
        host,
        const int.fromEnvironment('FUNCTIONS_EMULATOR_PORT', defaultValue: 5001),
      );
    }
    return functions;
  }

  final UsernameCallable _callBackend;

  UsernameService({UsernameCallable? callableForTest})
    : _callBackend = callableForTest ?? _invokeReal;

  Future<UsernameChangeResult> claimUsername(String rawUsername) {
    return _transact(UsernameCallableEndpoint.claimUsername, rawUsername);
  }

  Future<UsernameChangeResult> changeUsername(String rawUsername) {
    return _transact(UsernameCallableEndpoint.changeUsername, rawUsername);
  }

  Future<UsernameChangeResult> _transact(UsernameCallableEndpoint endpoint, String rawUsername) {
    final normalized = normalizeUsernameValue(rawUsername);
    if (!usernameRuleHasMatch(normalized)) {
      return Future.error(const UserServiceException(kUsernameFormatMessage));
    }
    return _attempt(endpoint, normalized);
  }

  Future<UsernameChangeResult> _attempt(
    UsernameCallableEndpoint endpoint,
    String normalizedUsername,
  ) async {
    try {
      final payload = await _callBackend(endpoint, normalizedUsername);
      try {
        return parseUsernameResult(payload);
      } catch (_, stackTrace) {
        debugPrintStack(stackTrace: stackTrace, label: 'UsernameService payload');
        throw const UserServiceException(kGenericUsernameMessage);
      }
    } on UserServiceException {
      rethrow;
    } on TimeoutException catch (error, stackTrace) {
      debugPrint('UsernameService.$endpoint timeout');
      debugPrintStack(stackTrace: stackTrace);
      throw mapUsernameCallError(error);
    } on FirebaseFunctionsException catch (error, stackTrace) {
      debugPrint('UsernameService.$endpoint callable error: ${error.code}');
      debugPrintStack(stackTrace: stackTrace);
      throw mapUsernameCallError(error);
    } catch (error, stackTrace) {
      debugPrint('UsernameService.$endpoint unexpected error: $error');
      debugPrintStack(stackTrace: stackTrace);
      throw const UserServiceException(kGenericUsernameMessage);
    }
  }

  static Future<Map<String, dynamic>?> _invokeReal(
    UsernameCallableEndpoint endpoint,
    String normalizedUsername,
  ) async {
    final callable = _functions.httpsCallable(endpoint.name);
    final response = await callable
        .call({'username': normalizedUsername})
        .timeout(const Duration(seconds: 15));
    final data = response.data;
    return data is Map ? Map<String, dynamic>.from(data) : null;
  }
}

/// Edit-profile save pipeline (pure orchestration; the screen is a thin shell).
///
/// Rules enforced here:
/// - An unchanged username never triggers the Callable.
/// - A username change is committed FIRST; on failure nothing else is saved
///   (no partial-save confusion, no legacy fallback, username preserved).
/// - Non-username details save separately and still work when the username is
///   unchanged (including while the migration gate is off).
Future<ProfileEditSaveOutcome> saveProfileEdit({
  required String currentUsername,
  required String requestedUsername,
  required bool detailsDirty,
  required Future<UsernameChangeResult> Function(String changedUsername) changeUsername,
  required Future<void> Function() saveDetails,
}) async {
  final next = normalizeUsernameValue(requestedUsername);
  final current = normalizeUsernameValue(currentUsername);
  var usernameCommitted = false;

  if (usernameChanged(current, next)) {
    if (!usernameRuleHasMatch(next)) {
      return const ProfileEditSaveOutcome(
        userMessage: kUsernameFormatMessage,
        usernameCommitted: false,
        detailsCommitted: false,
      );
    }
    try {
      final result = await changeUsername(next);
      assert(result.username.toLowerCase() == next);
      usernameCommitted = true;
    } on UserServiceException catch (error) {
      return ProfileEditSaveOutcome(
        userMessage: error.message,
        usernameCommitted: false,
        detailsCommitted: false,
      );
    } catch (_, stackTrace) {
      debugPrintStack(stackTrace: stackTrace, label: 'saveProfileEdit');
      return const ProfileEditSaveOutcome(
        userMessage: kGenericUsernameMessage,
        usernameCommitted: false,
        detailsCommitted: false,
      );
    }
  }

  if (detailsDirty) {
    try {
      await saveDetails();
      return ProfileEditSaveOutcome(
        userMessage: '',
        usernameCommitted: usernameCommitted,
        detailsCommitted: true,
      );
    } on UserServiceException catch (error) {
      return ProfileEditSaveOutcome(
        userMessage: error.message,
        usernameCommitted: usernameCommitted,
        detailsCommitted: false,
      );
    } catch (_, stackTrace) {
      debugPrintStack(stackTrace: stackTrace, label: 'saveProfileEdit details');
      return ProfileEditSaveOutcome(
        userMessage: kGenericUsernameMessage,
        usernameCommitted: usernameCommitted,
        detailsCommitted: false,
      );
    }
  }

  return ProfileEditSaveOutcome(
    userMessage: '',
    usernameCommitted: usernameCommitted,
    detailsCommitted: false,
  );
}
