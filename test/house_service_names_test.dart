// Phase 2D.13H.2 public-profile name-resolution tests.
//
// getUserNamesByIds now reads ONLY user_profiles/{uid}; these tests drive the
// pure static helpers with an injected fetch, so no Firestore dependency or
// mocking package is needed. A source guard proves the private users/{uid}
// collection is never touched and no email fallback remains.
//
// Run: flutter test test/house_service_names_test.dart

import 'dart:io';

import 'package:flutter_test/flutter_test.dart';

import 'package:roovia/services/house_service.dart';

void main() {
  group('HouseService.resolveProfileDisplayName', () {
    test('valid profile name is returned trimmed', () {
      expect(HouseService.resolveProfileDisplayName({'name': 'Amina'}), 'Amina');
      expect(HouseService.resolveProfileDisplayName({'name': '  Amina  '}), 'Amina');
    });

    test('blank, missing, or malformed names fall back to Member', () {
      expect(HouseService.resolveProfileDisplayName({'name': '   '}), 'Member');
      expect(HouseService.resolveProfileDisplayName({'name': ''}), 'Member');
      expect(HouseService.resolveProfileDisplayName({'name': 42}), 'Member');
      expect(HouseService.resolveProfileDisplayName({'name': null}), 'Member');
      expect(HouseService.resolveProfileDisplayName(const {}), 'Member');
      expect(HouseService.resolveProfileDisplayName(null), 'Member');
    });

    test('never derives a name from email or username (no fabrication)', () {
      expect(
        HouseService.resolveProfileDisplayName({'email': 'amina@mail.com'}),
        'Member',
      );
      expect(
        HouseService.resolveProfileDisplayName({
          'email': 'amina@mail.com',
          'username': 'amina',
        }),
        'Member',
      );
    });
  });

  group('HouseService name lookup id helpers', () {
    test('normalize trims, drops empties, and dedupes', () {
      expect(
        HouseService.normalizeNameLookupIds([' u1 ', '', 'u2', 'u1', '   ']),
        ['u1', 'u2'],
      );
    });

    test('empty or whitespace-only input yields no ids', () {
      expect(HouseService.normalizeNameLookupIds(['', '  ']), isEmpty);
      expect(HouseService.normalizeNameLookupIds(const []), isEmpty);
    });

    test('chunks preserve order and respect the Firestore whereIn limit', () {
      final ids = List.generate(25, (i) => 'u$i');
      final chunks = HouseService.chunkNameLookupIds(ids);
      expect(chunks.length, 3);
      expect(chunks[0].length, 10);
      expect(chunks[1].length, 10);
      expect(chunks[2].length, 5);
      expect(chunks.expand((c) => c).toList(), ids);
    });
  });

  group('HouseService.resolveNamesForIds (injected fetch)', () {
    test('valid name plus missing profile yields a caller-compatible map', () async {
      final calls = <List<String>>[];
      final names = await HouseService.resolveNamesForIds(
        ['u1', 'u2'],
        fetchProfiles: (chunk) async {
          calls.add(chunk);
          return {
            'u1': {'name': 'Amina'},
            // u2: no profile document.
          };
        },
      );

      expect(names, {'u1': 'Amina', 'u2': 'Member'});
      expect(calls.length, 1);
    });

    test('duplicate ids are queried once', () async {
      final calls = <List<String>>[];
      final names = await HouseService.resolveNamesForIds(
        ['u1', ' u1 ', 'u1'],
        fetchProfiles: (chunk) async {
          calls.add(chunk);
          return {
            'u1': {'name': 'Amina'},
          };
        },
      );

      expect(names, {'u1': 'Amina'});
      expect(calls, [
        ['u1'],
      ]);
    });

    test('empty input short-circuits without a fetch', () async {
      var fetchCalled = false;
      final names = await HouseService.resolveNamesForIds(
        ['', '   '],
        fetchProfiles: (chunk) async {
          fetchCalled = true;
          return {};
        },
      );

      expect(names, isEmpty);
      expect(fetchCalled, isFalse);
    });

    test('ids beyond the chunk limit trigger multiple batches', () async {
      final ids = List.generate(25, (i) => 'u$i');
      final calls = <List<String>>[];
      final names = await HouseService.resolveNamesForIds(
        ids,
        fetchProfiles: (chunk) async {
          calls.add(chunk);
          return {for (final id in chunk) id: {'name': 'Member $id'}};
        },
      );

      expect(calls.length, 3);
      expect(calls[0].length, 10);
      expect(calls[1].length, 10);
      expect(calls[2].length, 5);
      expect(names.length, 25);
      expect(names['u24'], 'Member u24');
    });

    test('blank name inside an existing profile resolves to the fallback', () async {
      final names = await HouseService.resolveNamesForIds(
        ['u1'],
        fetchProfiles: (chunk) async => {
          'u1': {'name': '  '},
        },
      );
      expect(names, {'u1': 'Member'});
    });
  });

  group('source guard (no private users fallback, no email derivation)', () {
    test('house_service.dart never queries users or derives names from email', () {
      final source = File('lib/services/house_service.dart').readAsStringSync();
      expect(
        source.contains("collection('users')"),
        isFalse,
        reason: 'cross-user display reads must not touch users/{uid}',
      );
      expect(
        source.contains("'email'"),
        isFalse,
        reason: 'names must never be derived from emails',
      );
    });
  });
}
