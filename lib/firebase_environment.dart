import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;

import 'firebase_options.dart';
import 'firebase_options_staging.dart';

enum FirebaseEnvironment { staging, production }

class FirebaseEnvironmentException implements Exception {
  const FirebaseEnvironmentException(this.message);

  final String message;

  @override
  String toString() => 'FirebaseEnvironmentException: $message';
}

const String _configuredFirebaseEnvironment = String.fromEnvironment(
  'FIREBASE_ENV',
  defaultValue: 'staging',
);

FirebaseEnvironment parseFirebaseEnvironment(String value) {
  switch (value.trim().toLowerCase()) {
    case 'staging':
      return FirebaseEnvironment.staging;
    case 'production':
      return FirebaseEnvironment.production;
    default:
      throw FirebaseEnvironmentException(
        'Unsupported FIREBASE_ENV "$value". Use "staging" or "production".',
      );
  }
}

String expectedFirebaseProjectId(FirebaseEnvironment environment) {
  switch (environment) {
    case FirebaseEnvironment.staging:
      return 'roovia-staging';
    case FirebaseEnvironment.production:
      return 'roovia-app';
  }
}

FirebaseOptions resolveFirebaseOptions(
  FirebaseEnvironment environment, {
  FirebaseOptions? stagingOptions,
  FirebaseOptions? productionOptions,
}) {
  final options = switch (environment) {
    FirebaseEnvironment.staging => stagingOptions,
    FirebaseEnvironment.production => productionOptions,
  };

  if (options == null) {
    final message = switch (environment) {
      FirebaseEnvironment.staging =>
        'Staging Firebase configuration is unavailable. Generate '
            'lib/firebase_options_staging.dart from the roovia-staging project '
            'before building.',
      FirebaseEnvironment.production => 'Production Firebase configuration is unavailable.',
    };
    throw FirebaseEnvironmentException(message);
  }

  final expectedProjectId = expectedFirebaseProjectId(environment);
  if (options.projectId != expectedProjectId) {
    throw FirebaseEnvironmentException(
      'FIREBASE_ENV=${environment.name} requires Firebase project '
      '"$expectedProjectId", but the configured project is "${options.projectId}".',
    );
  }

  return options;
}

class FirebaseEnvironmentConfig {
  FirebaseEnvironmentConfig._();

  static const String rawEnvironment = _configuredFirebaseEnvironment;

  static FirebaseEnvironment get environment => parseFirebaseEnvironment(rawEnvironment);

  static FirebaseOptions get options => resolveFirebaseOptions(
    environment,
    stagingOptions: stagingFirebaseOptions,
    productionOptions: DefaultFirebaseOptions.currentPlatform,
  );
}
