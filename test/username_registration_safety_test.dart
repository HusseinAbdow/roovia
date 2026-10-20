import 'package:flutter_test/flutter_test.dart';

import 'package:roovia/models/user_model.dart';
import 'package:roovia/services/username_service.dart';

void main() {
  group('RooviaUser serialization with unclaimed sentinel', () {
    test('keeps the empty sentinel instead of fabricating an email prefix (items 1+6+9)', () {
      final user = RooviaUser.fromMap({'uid': 'u1', 'name': 'Amina', 'email': 'amina@mail.com'});

      expect(user.username, '');
      expect(user.toMap()['username'], '');
    });

    test('preserves an explicit empty username exactly (item 1)', () {
      final user = RooviaUser.fromMap({
        'uid': 'u1',
        'name': 'Amina',
        'email': 'amina@mail.com',
        'username': '',
      });

      expect(user.username, '');

      final roundTrip = RooviaUser.fromMap(user.toMap());
      expect(roundTrip.username, '');
    });

    test('normalizes trusted usernames but never invents one (item 6)', () {
      final claimed = RooviaUser.fromMap({
        'uid': 'u1',
        'name': 'Amina',
        'email': 'x@mail.com',
        'username': '  Alice_X1 ',
      });

      expect(claimed.username, 'alice_x1');
    });

    test('registration payload shape has only the empty username key', () {
      final payload = RooviaUser(
        uid: 'u1',
        name: 'Amina',
        email: 'amina@mail.com',
        username: '',
      ).toMap();

      expect(payload['username'], '');
      expect(payload.length, 6);
    });
  });

  group('empty-username display fallback', () {
    test('badge renders @ for claimed usernames only (item 7)', () {
      expect(usernameBadge('alice_x1'), '@alice_x1');
      expect(usernameBadge('  Alice_X1 '), '@alice_x1');
    });

    test('empty sentinel renders nothing, never an isolated @ (items 7+8)', () {
      expect(usernameBadge(''), '');
      expect(usernameBadge('   '), '');
      expect(usernameBadge('').contains('@'), isFalse);
    });

    test('existing user model keeps name fallback for avatars (item 9)', () {
      final unclaimed = RooviaUser.fromMap({
        'uid': 'u1',
        'name': 'Amina',
        'email': 'amina@mail.com',
        'username': '',
      });

      expect(unclaimed.name, 'Amina');
      expect(unclaimed.email, 'amina@mail.com');
    });
  });
}
