import 'dart:async';

import 'package:cloud_functions/cloud_functions.dart';
import 'package:flutter_test/flutter_test.dart';

import 'package:roovia/services/user_service.dart';
import 'package:roovia/services/username_service.dart';

class InvokedCall {
  final UsernameCallableEndpoint endpoint;
  final String username;

  const InvokedCall(this.endpoint, this.username);
}

class RecordingBackend {
  final List<InvokedCall> calls = [];

  Map<String, Object?> success;
  Object? successError; // thrown instead of resolving success when set

  RecordingBackend(this.success);

  UsernameCallable get callable => (endpoint, username) async {
    calls.add(InvokedCall(endpoint, username));
    final error = successError;
    if (error != null) {
      throw error;
    }
    return success;
  };

  UsernameCallable failing(Object Function(InvokedCall) errorFor) {
    return (endpoint, username) async {
      final call = InvokedCall(endpoint, username);
      calls.add(call);
      throw errorFor(call);
    };
  }
}

Future<void> neverSaveDetails() {
  fail('Details must not be saved');
}

FirebaseFunctionsException backendError(String code, [String message = '']) {
  return FirebaseFunctionsException(code: code, message: message);
}

void main() {
  group('usernameChanged', () {
    test('trims and lowercases both sides before comparing', () {
      expect(usernameChanged(' Alice_X1 ', 'alice_x1'), isFalse);
      expect(usernameChanged('alice_x1', 'Alice_X2'), isTrue);
      expect(usernameChanged('', ''), isFalse);
      expect(usernameChanged('alice_x1', ''), isTrue);
    });
  });

  group('parseUsernameResult', () {
    test('parses every documented backend status', () {
      expect(
        parseUsernameResult({'username': 'alice_x1', 'status': 'claimed'}).status,
        UsernameReservationStatus.claimed,
      );
      expect(
        parseUsernameResult({'username': 'alice_x1', 'status': 'renamed'}).status,
        UsernameReservationStatus.renamed,
      );
      expect(
        parseUsernameResult({'username': 'alice_x1', 'status': 'already-owned'}).status,
        UsernameReservationStatus.alreadyOwned,
      );
    });

    test('rejects malformed payloads without leaking details', () {
      for (final payload in <Object?>[
        null,
        <String, dynamic>{},
        {'username': 'alice_x1'},
        {'status': 'claimed'},
        {'username': 'alice_x1', 'status': 'unknown-status'},
        {'username': 'TOOLONG!', 'status': 'claimed'},
      ]) {
        expect(
          () => parseUsernameResult(payload),
          throwsA(isA<StateError>().having((e) => e.message, 'message', kGenericUsernameMessage)),
        );
      }
    });
  });

  group('mapUsernameCallError', () {
    test('maps curated backend states to fixed app messages', () {
      expect(
        mapUsernameCallError(backendError('invalid-argument', ' anything ')).message,
        kUsernameFormatMessage,
      );
      expect(
        mapUsernameCallError(backendError('unauthenticated', 'x')).message,
        'You need to sign in again.',
      );
      expect(
        mapUsernameCallError(backendError('already-exists', 'x')).message,
        'That username is already taken.',
      );
    });

    test('maps gate-off failed-precondition without backend wording', () {
      final mapped = mapUsernameCallError(
        backendError(
          'failed-precondition',
          'Username service is disabled until the existing-user migration completes.',
        ),
      );
      expect(mapped.message, kGateOffMessage);
      expect(mapped.message, isNot(contains('migration')));
    });

    test('maps crowded legacy and foreign-prior usernames', () {
      expect(
        mapUsernameCallError(
          backendError(
            'failed-precondition',
            'That username needs manual migration review before it can be claimed.',
          ),
        ).message,
        contains('manual review'),
      );
      expect(
        mapUsernameCallError(
          backendError(
            'failed-precondition',
            'Current username is owned by another account; contact support.',
          ),
        ).message,
        contains('contact support'),
      );
    });

    test('never leaks unknown backend payloads', () {
      expect(
        mapUsernameCallError(backendError('failed-precondition', 'internal:secret')).message,
        kGenericUsernameMessage,
      );
      expect(
        mapUsernameCallError(backendError('internal', 'boom:secret')).message,
        kGenericUsernameMessage,
      );
      expect(
        mapUsernameCallError(backendError('unavailable', '')).message,
        contains('not reachable'),
      );
      expect(mapUsernameCallError(TimeoutException('t')).message, contains('timed out'));
      expect(mapUsernameCallError(Exception('raw')).message, kGenericUsernameMessage);
    });
  });

  group('UsernameService', () {
    test('valid username reaches the changeUsername endpoint normalized (item 1)', () async {
      final backend = RecordingBackend({'username': 'alice_x1', 'status': 'renamed'});
      final service = UsernameService(callableForTest: backend.callable);

      final result = await service.changeUsername('  Alice_X1 ');

      expect(result.username, 'alice_x1');
      expect(result.status, UsernameReservationStatus.renamed);
      expect(backend.calls, hasLength(1));
      expect(backend.calls.single.endpoint, UsernameCallableEndpoint.changeUsername);
      expect(backend.calls.single.username, 'alice_x1');
    });

    test('claim username reaches the claimUsername endpoint (item 1)', () async {
      final backend = RecordingBackend({'username': 'bob_2', 'status': 'claimed'});
      final service = UsernameService(callableForTest: backend.callable);

      final result = await service.claimUsername(' Bob_2 ');

      expect(result.status, UsernameReservationStatus.claimed);
      expect(backend.calls.single.endpoint, UsernameCallableEndpoint.claimUsername);
    });

    test('locally rejects invalid usernames without calling backend (item 2)', () async {
      final backend = RecordingBackend({'username': 'x', 'status': 'claimed'});
      final service = UsernameService(callableForTest: backend.callable);

      for (final bad in <String>['', '   ', 'ab', 'a' * 21, 'Bad Name', 'bad-name!', '¡ok']) {
        await expectLater(
          service.changeUsername(bad),
          throwsA(
            isA<UserServiceException>().having((e) => e.message, 'message', kUsernameFormatMessage),
          ),
        );
      }
      expect(backend.calls, isEmpty);
    });

    test('already-exists maps to the taken message (item 3)', () async {
      final backend = RecordingBackend({'username': 'x', 'status': 'claimed'});
      backend.successError = backendError('already-exists', 'overridden');
      final service = UsernameService(callableForTest: backend.callable);

      await expectLater(
        service.changeUsername('taken_1'),
        throwsA(
          isA<UserServiceException>().having(
            (e) => e.message,
            'message',
            'That username is already taken.',
          ),
        ),
      );
    });

    test('gate-off failed-precondition maps to the preserved-username message (item 4)', () async {
      final backend = RecordingBackend({'username': 'x', 'status': 'claimed'});
      backend.successError = backendError(
        'failed-precondition',
        'Username service is disabled until the existing-user migration completes.',
      );
      final service = UsernameService(callableForTest: backend.callable);

      await expectLater(
        service.changeUsername('alice_x1'),
        throwsA(
          isA<UserServiceException>().having(
            (e) => e.message,
            'message',
            'Username changes are temporarily unavailable while we finish maintenance. Your username is unchanged.',
          ),
        ),
      );
    });

    test('unauthenticated maps to a sign-in prompt (item 5)', () async {
      final backend = RecordingBackend({'username': 'x', 'status': 'claimed'});
      backend.successError = backendError('unauthenticated', '');
      final service = UsernameService(callableForTest: backend.callable);

      await expectLater(
        service.claimUsername('alice_x1'),
        throwsA(
          isA<UserServiceException>().having(
            (e) => e.message,
            'message',
            'You need to sign in again.',
          ),
        ),
      );
    });

    test('unavailable, timeout, and unknown failures are safe (item 6)', () async {
      final backend = RecordingBackend({'username': 'x', 'status': 'claimed'});

      backend.successError = backendError('unavailable', 'n detail');
      final unreachable = UsernameService(callableForTest: backend.callable);
      await expectLater(
        unreachable.changeUsername('alice_x1'),
        throwsA(
          isA<UserServiceException>().having(
            (e) => e.message,
            'message',
            contains('not reachable'),
          ),
        ),
      );

      backend.successError = TimeoutException('t');
      final timedOut = UsernameService(callableForTest: backend.callable);
      await expectLater(
        timedOut.changeUsername('alice_x1'),
        throwsA(
          isA<UserServiceException>().having((e) => e.message, 'message', contains('timed out')),
        ),
      );

      backend.successError = Exception('raw');
      final unknown = UsernameService(callableForTest: backend.callable);
      await expectLater(
        unknown.changeUsername('alice_x1'),
        throwsA(
          isA<UserServiceException>().having((e) => e.message, 'message', kGenericUsernameMessage),
        ),
      );

      final malformed = UsernameService(callableForTest: (_, _) async => null);
      await expectLater(
        malformed.changeUsername('alice_x1'),
        throwsA(
          isA<UserServiceException>().having((e) => e.message, 'message', kGenericUsernameMessage),
        ),
      );
    });
  });

  group('saveProfileEdit', () {
    Future<UsernameChangeResult> Function(String) changeUsernameFor(RecordingBackend backend) {
      final service = UsernameService(callableForTest: backend.callable);
      return service.changeUsername;
    }

    test('successful change saves details after the Callable confirmed (item 10)', () async {
      final backend = RecordingBackend({'username': 'alice_x1', 'status': 'renamed'});
      final details = <String>[];
      var callableCalls = 0;

      final outcome = await saveProfileEdit(
        currentUsername: 'old_name9',
        requestedUsername: 'Alice_X1',
        detailsDirty: true,
        changeUsername: (next) {
          callableCalls++;
          return changeUsernameFor(backend)(next);
        },
        saveDetails: () async => details.add('saved'),
      );

      expect(callableCalls, 1);
      expect(backend.calls.single.endpoint, UsernameCallableEndpoint.changeUsername);
      expect(details, ['saved']);
      expect(outcome.success, isTrue);
      expect(outcome.usernameCommitted, isTrue);
      expect(outcome.detailsCommitted, isTrue);
    });

    test('unchanged username skips the Callable and still saves details (items 8+9)', () async {
      final backend = RecordingBackend({'username': 'x', 'status': 'claimed'});
      final details = <String>[];

      final outcome = await saveProfileEdit(
        currentUsername: 'alice_x1',
        requestedUsername: '  ALICE_X1 ',
        detailsDirty: true,
        changeUsername: changeUsernameFor(backend),
        saveDetails: () async => details.add('saved'),
      );

      expect(backend.calls, isEmpty);
      expect(details, ['saved']);
      expect(outcome.success, isTrue);
      expect(outcome.usernameCommitted, isFalse);
    });

    test('Callable failure preserves username, saves nothing, maps the message (item 7)', () async {
      final backend = RecordingBackend({'username': 'x', 'status': 'claimed'});
      backend.successError = backendError(
        'failed-precondition',
        'Username service is disabled until the existing-user migration completes.',
      );
      final invokedDetails = <String>[];

      final outcome = await saveProfileEdit(
        currentUsername: 'old_name9',
        requestedUsername: 'alice_x1',
        detailsDirty: true,
        changeUsername: changeUsernameFor(backend),
        saveDetails: () async {
          invokedDetails.add('legacy-write');
        },
      );

      expect(outcome.success, isFalse);
      expect(outcome.userMessage, kGateOffMessage);
      expect(outcome.usernameCommitted, isFalse);
      expect(invokedDetails, isEmpty, reason: 'no details/legacy write after Callable failure');
      expect(backend.calls, hasLength(1));
    });

    test('invalid username change blocks everything and keeps details pending', () async {
      final backend = RecordingBackend({'username': 'x', 'status': 'claimed'});
      final invokedDetails = <String>[];

      final outcome = await saveProfileEdit(
        currentUsername: 'old_name9',
        requestedUsername: 'bad name!',
        detailsDirty: true,
        changeUsername: changeUsernameFor(backend),
        saveDetails: () async => invokedDetails.add('saved'),
      );

      expect(outcome.userMessage, kUsernameFormatMessage);
      expect(outcome.usernameCommitted, isFalse);
      expect(invokedDetails, isEmpty);
      expect(backend.calls, isEmpty);
    });

    test('details failure after committed username reports it without losing the change', () async {
      final backend = RecordingBackend({'username': 'alice_x1', 'status': 'claimed'});
      final invokedDetails = <String>[];

      final outcome = await saveProfileEdit(
        currentUsername: 'old_name9',
        requestedUsername: 'alice_x1',
        detailsDirty: true,
        changeUsername: changeUsernameFor(backend),
        saveDetails: () async => throw Exception('details boom'),
      );

      expect(outcome.usernameCommitted, isTrue);
      expect(outcome.detailsCommitted, isFalse);
      expect(outcome.success, isFalse);
      expect(outcome.userMessage, kGenericUsernameMessage);
      expect(invokedDetails, isEmpty);
    });

    test('details-only failure keeps username untouched', () async {
      final backend = RecordingBackend({'username': 'x', 'status': 'claimed'});
      final service = UsernameService(callableForTest: backend.callable);

      final outcome = await saveProfileEdit(
        currentUsername: 'old_name9',
        requestedUsername: 'old_name9',
        detailsDirty: true,
        changeUsername: service.changeUsername,
        saveDetails: () async => throw const UserServiceException('Display name cannot be empty.'),
      );

      expect(backend.calls, isEmpty);
      expect(outcome.usernameCommitted, isFalse);
      expect(outcome.detailsCommitted, isFalse);
      expect(outcome.userMessage, 'Display name cannot be empty.');
    });

    test('nothing to do succeeds without calls', () async {
      final backend = RecordingBackend({'username': 'x', 'status': 'claimed'});

      final outcome = await saveProfileEdit(
        currentUsername: 'old_name9',
        requestedUsername: 'old_name9',
        detailsDirty: false,
        changeUsername: changeUsernameFor(backend),
        saveDetails: neverSaveDetails,
      );

      expect(outcome.success, isTrue);
      expect(backend.calls, isEmpty);
    });
  });
}
