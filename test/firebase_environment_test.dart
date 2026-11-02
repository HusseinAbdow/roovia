import 'package:firebase_core/firebase_core.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:roovia/firebase_environment.dart';

const _stagingOptions = FirebaseOptions(
  apiKey: 'test-staging-api-key',
  appId: 'test-staging-app-id',
  messagingSenderId: 'test-staging-sender-id',
  projectId: 'roovia-staging',
  storageBucket: 'roovia-staging.firebasestorage.app',
);

const _productionOptions = FirebaseOptions(
  apiKey: 'test-production-api-key',
  appId: 'test-production-app-id',
  messagingSenderId: 'test-production-sender-id',
  projectId: 'roovia-app',
  storageBucket: 'roovia-app.firebasestorage.app',
);

Matcher _environmentError(String messagePart) {
  return isA<FirebaseEnvironmentException>().having(
    (error) => error.message,
    'message',
    contains(messagePart),
  );
}

void main() {
  group('firebase environment parsing', () {
    test('selects staging', () {
      expect(parseFirebaseEnvironment('staging'), FirebaseEnvironment.staging);
    });

    test('selects production', () {
      expect(parseFirebaseEnvironment('production'), FirebaseEnvironment.production);
    });

    test('rejects unknown environments', () {
      expect(
        () => parseFirebaseEnvironment('preview'),
        throwsA(_environmentError('Unsupported FIREBASE_ENV')),
      );
    });
  });

  group('firebase options resolution', () {
    test('resolves staging with the expected project', () {
      final options = resolveFirebaseOptions(
        FirebaseEnvironment.staging,
        stagingOptions: _stagingOptions,
        productionOptions: _productionOptions,
      );

      expect(options.projectId, 'roovia-staging');
    });

    test('resolves production with the expected project', () {
      final options = resolveFirebaseOptions(
        FirebaseEnvironment.production,
        stagingOptions: _stagingOptions,
        productionOptions: _productionOptions,
      );

      expect(options.projectId, 'roovia-app');
    });

    test('rejects a missing staging configuration', () {
      expect(
        () => resolveFirebaseOptions(
          FirebaseEnvironment.staging,
          productionOptions: _productionOptions,
        ),
        throwsA(_environmentError('Staging Firebase configuration is unavailable')),
      );
    });

    test('rejects a staging project mismatch', () {
      expect(
        () => resolveFirebaseOptions(
          FirebaseEnvironment.staging,
          stagingOptions: _productionOptions,
          productionOptions: _productionOptions,
        ),
        throwsA(_environmentError('requires Firebase project "roovia-staging"')),
      );
    });

    test('rejects a production project mismatch', () {
      expect(
        () => resolveFirebaseOptions(
          FirebaseEnvironment.production,
          stagingOptions: _stagingOptions,
          productionOptions: _stagingOptions,
        ),
        throwsA(_environmentError('requires Firebase project "roovia-app"')),
      );
    });
  });
}
