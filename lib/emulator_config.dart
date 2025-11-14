// Removed unused import

class EmulatorConfig {
  static bool get useEmulator {
    // Enable by running flutter with --dart-define=USE_FIREBASE_EMULATOR=true
    const env = String.fromEnvironment('USE_FIREBASE_EMULATOR', defaultValue: 'false');
    return env.toLowerCase() == 'true';
  }

  static String get firestoreHost => 'localhost';
  static int get firestorePort => 8080;

  static String get authHost => 'localhost';
  static int get authPort => 9099;
}
