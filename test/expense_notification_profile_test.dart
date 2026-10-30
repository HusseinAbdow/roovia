// Phase 2D.13H.5 expense notification public-profile tests.
//
// Proof approval/rejection notifications resolve participant display names
// from user_profiles/{uid} only; the private users/{uid} document is never
// read on those paths. The current-user read in submitPaymentProof (self)
// is intentionally preserved.
//
// Run: flutter test test/expense_notification_profile_test.dart

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:roovia/services/expense_service.dart';

int _countOf(String source, String needle) => source.split(needle).length - 1;

void main() {
  group('ExpenseService.resolveNotificationDisplayName', () {
    test('valid public-profile name is returned trimmed', () {
      expect(ExpenseService.resolveNotificationDisplayName({'name': 'Amina'}), 'Amina');
      expect(ExpenseService.resolveNotificationDisplayName({'name': '  Amina  '}), 'Amina');
    });

    test('missing profile or blank/malformed name falls back to Member', () {
      expect(ExpenseService.resolveNotificationDisplayName(null), 'Member');
      expect(ExpenseService.resolveNotificationDisplayName(const {}), 'Member');
      expect(ExpenseService.resolveNotificationDisplayName({'name': ''}), 'Member');
      expect(ExpenseService.resolveNotificationDisplayName({'name': '   '}), 'Member');
      expect(ExpenseService.resolveNotificationDisplayName({'name': 42}), 'Member');
      expect(ExpenseService.resolveNotificationDisplayName({'name': null}), 'Member');
    });

    test('never derives a name from email or fabricates a username', () {
      expect(ExpenseService.resolveNotificationDisplayName({'email': 'amina@mail.com'}), 'Member');
      expect(
        ExpenseService.resolveNotificationDisplayName({'email': 'amina@mail.com', 'username': 'amina'}),
        'Member',
      );
      expect(
        ExpenseService.resolveNotificationDisplayName({'username': 'amina'}),
        'Member',
      );
    });
  });

  group('source guard (approve/reject use user_profiles; self-read intact)', () {
    test('expense_service.dart migrates both cross-user paths and keeps one self-read', () {
      final source = File('lib/services/expense_service.dart').readAsStringSync();

      expect(
        _countOf(source, "collection('users')"),
        1,
        reason: 'exactly one users/{uid} read remains: the current-user self-read in submitPaymentProof',
      );
      expect(
        source.contains("'A member'"),
        isTrue,
        reason: 'the current-user self-read fallback must be preserved',
      );
      expect(
        _countOf(source, "collection('user_profiles')"),
        2,
        reason: 'approve and reject notification paths must each read user_profiles/{uid}',
      );
      expect(
        _countOf(source, 'resolveNotificationDisplayName'),
        greaterThanOrEqualTo(3),
        reason: 'helper must be defined once and used by both approve and reject paths',
      );
      expect(
        source.contains("'Your'"),
        isFalse,
        reason: "the legacy 'Your' cross-user fallback must be gone",
      );
      expect(
        source.contains("collection('users').doc(trimmedUserId).get()"),
        isTrue,
        reason: 'the preserved current-user read must remain a trimmedUserId self-read',
      );
    });
  });
}
