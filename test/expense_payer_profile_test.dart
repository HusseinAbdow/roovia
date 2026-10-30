// Phase 2D.13H.3 payer-selection public-profile tests.
//
// expense_screen now reads payer display data from user_profiles/{uid} only.
// These tests drive the pure static helpers (no Firestore needed) and a
// source guard proves the private users/{uid} collection and email fallbacks
// are gone from the screen.
//
// Run: flutter test test/expense_payer_profile_test.dart

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:roovia/screens/expense_screen.dart';

void main() {
  group('ExpenseScreen.resolvePayerDisplayName', () {
    test('valid public-profile name is returned trimmed', () {
      expect(ExpenseScreen.resolvePayerDisplayName({'name': 'Amina'}), 'Amina');
      expect(ExpenseScreen.resolvePayerDisplayName({'name': '  Amina  '}), 'Amina');
    });

    test('missing or malformed name falls back to Member', () {
      expect(ExpenseScreen.resolvePayerDisplayName(null), 'Member');
      expect(ExpenseScreen.resolvePayerDisplayName(const {}), 'Member');
      expect(ExpenseScreen.resolvePayerDisplayName({'name': ''}), 'Member');
      expect(ExpenseScreen.resolvePayerDisplayName({'name': '   '}), 'Member');
      expect(ExpenseScreen.resolvePayerDisplayName({'name': 42}), 'Member');
      expect(ExpenseScreen.resolvePayerDisplayName({'name': null}), 'Member');
    });

    test('never derives a display name from email or username', () {
      expect(ExpenseScreen.resolvePayerDisplayName({'email': 'amina@mail.com'}), 'Member');
      expect(
        ExpenseScreen.resolvePayerDisplayName({'email': 'amina@mail.com', 'username': 'amina'}),
        'Member',
      );
    });
  });

  group('ExpenseScreen.resolvePayerAvatarUrl', () {
    test('valid profileImageUrl is used trimmed', () {
      expect(
        ExpenseScreen.resolvePayerAvatarUrl({'profileImageUrl': '  https://cdn.example/a.jpg  '}),
        'https://cdn.example/a.jpg',
      );
      expect(
        ExpenseScreen.resolvePayerAvatarUrl({'profileImageUrl': 'https://cdn.example/b.jpg'}),
        'https://cdn.example/b.jpg',
      );
    });

    test('missing or malformed image falls back to the empty placeholder', () {
      expect(ExpenseScreen.resolvePayerAvatarUrl(null), '');
      expect(ExpenseScreen.resolvePayerAvatarUrl(const {}), '');
      expect(ExpenseScreen.resolvePayerAvatarUrl({'profileImageUrl': ''}), '');
      expect(ExpenseScreen.resolvePayerAvatarUrl({'profileImageUrl': '   '}), '');
      expect(ExpenseScreen.resolvePayerAvatarUrl({'profileImageUrl': 7}), '');
      expect(ExpenseScreen.resolvePayerAvatarUrl({'profileImageUrl': null}), '');
    });
  });

  group('ExpenseScreen.payingMemberIdsFor (payer ID preservation)', () {
    test('excludes the current user, trims, and drops empty ids', () {
      expect(ExpenseScreen.payingMemberIdsFor([' u1 ', '', 'u2', '  ', 'me'], 'me'), ['u1', 'u2']);
    });

    test('preserves house-member order when the current user is absent', () {
      expect(ExpenseScreen.payingMemberIdsFor(['u2', 'u1', 'u3'], 'me'), ['u2', 'u1', 'u3']);
    });

    test('excludes a whitespace-padded current user id', () {
      expect(ExpenseScreen.payingMemberIdsFor(['u1', ' me '], 'me'), ['u1']);
    });

    test('empty house member list yields no payer ids', () {
      expect(ExpenseScreen.payingMemberIdsFor(const [], 'me'), isEmpty);
    });
  });

  group('source guard (no private users read, no email derivation)', () {
    test('expense_screen.dart never queries users or derives names from email', () {
      final source = File('lib/screens/expense_screen.dart').readAsStringSync();
      expect(
        source.contains("collection('users')"),
        isFalse,
        reason: 'payer display reads must not touch users/{uid}',
      );
      expect(
        source.contains("'email'"),
        isFalse,
        reason: 'payer names must never be derived from emails',
      );
      expect(
        source.contains("collection('user_profiles')"),
        isTrue,
        reason: 'payer display data must come from user_profiles/{uid}',
      );
    });
  });
}
