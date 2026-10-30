// Phase 2D.13H.4 public user-profile screen tests.
//
// user_profile_screen now reads display data from user_profiles/{uid} only:
// name -> 'Member' fallback, username badge hidden when absent (no @unknown),
// avatar/bio fallbacks, no rating card, no private users read, no email
// derivation.
//
// Run: flutter test test/user_profile_public_test.dart

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:roovia/screens/user_profile_screen.dart';

void main() {
  group('UserProfileScreen.resolveDisplayName', () {
    test('valid public-profile name is returned trimmed', () {
      expect(UserProfileScreen.resolveDisplayName({'name': 'Amina'}), 'Amina');
      expect(UserProfileScreen.resolveDisplayName({'name': '  Amina  '}), 'Amina');
    });

    test('missing profile or blank/malformed name falls back to Member', () {
      expect(UserProfileScreen.resolveDisplayName(null), 'Member');
      expect(UserProfileScreen.resolveDisplayName(const {}), 'Member');
      expect(UserProfileScreen.resolveDisplayName({'name': ''}), 'Member');
      expect(UserProfileScreen.resolveDisplayName({'name': '   '}), 'Member');
      expect(UserProfileScreen.resolveDisplayName({'name': 42}), 'Member');
      expect(UserProfileScreen.resolveDisplayName({'name': null}), 'Member');
    });

    test('never derives a display name from email', () {
      expect(UserProfileScreen.resolveDisplayName({'email': 'amina@mail.com'}), 'Member');
      expect(
        UserProfileScreen.resolveDisplayName({'email': 'amina@mail.com', 'username': 'amina'}),
        'Member',
      );
    });
  });

  group('UserProfileScreen.resolveUsernameBadge', () {
    test('valid username renders as a single @badge', () {
      expect(UserProfileScreen.resolveUsernameBadge({'username': 'amina'}), '@amina');
      expect(UserProfileScreen.resolveUsernameBadge({'username': '  amina  '}), '@amina');
    });

    test('empty or missing username hides the badge entirely', () {
      expect(UserProfileScreen.resolveUsernameBadge(null), '');
      expect(UserProfileScreen.resolveUsernameBadge(const {}), '');
      expect(UserProfileScreen.resolveUsernameBadge({'username': ''}), '');
      expect(UserProfileScreen.resolveUsernameBadge({'username': '   '}), '');
      expect(UserProfileScreen.resolveUsernameBadge({'username': null}), '');
    });

    test('malformed usernames are never rendered or fabricated', () {
      expect(UserProfileScreen.resolveUsernameBadge({'username': 42}), '');
      expect(UserProfileScreen.resolveUsernameBadge({'username': 'has space'}), '');
      expect(UserProfileScreen.resolveUsernameBadge({'username': '@amina'}), '');
      expect(UserProfileScreen.resolveUsernameBadge({'email': 'amina@mail.com'}), '');
      expect(UserProfileScreen.resolveUsernameBadge({'username': 'amina'}), isNot('@unknown'));
    });
  });

  group('UserProfileScreen.resolveAvatarUrl', () {
    test('valid profileImageUrl is used trimmed', () {
      expect(
        UserProfileScreen.resolveAvatarUrl({'profileImageUrl': '  https://cdn.example/a.jpg  '}),
        'https://cdn.example/a.jpg',
      );
    });

    test('missing or malformed image falls back to the empty placeholder', () {
      expect(UserProfileScreen.resolveAvatarUrl(null), '');
      expect(UserProfileScreen.resolveAvatarUrl(const {}), '');
      expect(UserProfileScreen.resolveAvatarUrl({'profileImageUrl': ''}), '');
      expect(UserProfileScreen.resolveAvatarUrl({'profileImageUrl': '   '}), '');
      expect(UserProfileScreen.resolveAvatarUrl({'profileImageUrl': 7}), '');
      expect(UserProfileScreen.resolveAvatarUrl({'profileImageUrl': null}), '');
    });
  });

  group('UserProfileScreen.resolveBio', () {
    test('valid bio is used trimmed', () {
      expect(UserProfileScreen.resolveBio({'bio': '  Hello neighbors  '}), 'Hello neighbors');
    });

    test('missing or malformed bio falls back to the empty state', () {
      expect(UserProfileScreen.resolveBio(null), '');
      expect(UserProfileScreen.resolveBio(const {}), '');
      expect(UserProfileScreen.resolveBio({'bio': ''}), '');
      expect(UserProfileScreen.resolveBio({'bio': '   '}), '');
      expect(UserProfileScreen.resolveBio({'bio': 7}), '');
      expect(UserProfileScreen.resolveBio({'bio': null}), '');
    });
  });

  group('source guard (public profile only, no rating, no private reads)', () {
    test('screen reads user_profiles only, with no rating or email dependency', () {
      final source = File('lib/screens/user_profile_screen.dart').readAsStringSync();
      expect(
        source.contains("collection('users')"),
        isFalse,
        reason: 'cross-user display reads must not touch users/{uid}',
      );
      expect(
        source.contains("collection('user_profiles')"),
        isTrue,
        reason: 'display data must come from user_profiles/{uid}',
      );
      expect(
        source.contains("'email'"),
        isFalse,
        reason: 'names must never be derived from emails',
      );
      expect(
        source.toLowerCase().contains('rating'),
        isFalse,
        reason: 'public profiles carry no rating; the rating card must be gone',
      );
      expect(
        source.contains('star_rounded'),
        isFalse,
        reason: 'the rating card icon must be gone',
      );
      expect(
        source.contains('@unknown'),
        isFalse,
        reason: '@unknown must never be displayed',
      );
    });
  });
}
