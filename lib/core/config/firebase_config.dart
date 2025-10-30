import 'package:firebase_core/firebase_core.dart';

class FirebaseConfig {
  static const String _projectId = String.fromEnvironment('FIREBASE_PROJECT_ID', defaultValue: 'medbill-2e458');
  static const String _apiKey = String.fromEnvironment('FIREBASE_API_KEY', defaultValue: 'AIzaSyDNvYYnx6RwI4CqXCYHD0Wu-md7PBkr6cM');
  static const String _appId = String.fromEnvironment('FIREBASE_APP_ID', defaultValue: '1:895001608573:web:d82b1acb51e8047a9c4c14');
  static const String _storageBucket = String.fromEnvironment('STORAGE_BUCKET', defaultValue: 'medbill-2e458.firebasestorage.app');

  static FirebaseOptions get currentPlatform {
    // Return platform-specific Firebase options
    return const FirebaseOptions(
      apiKey: _apiKey,
      appId: _appId,
      messagingSenderId: '895001608573',
      projectId: _projectId,
      storageBucket: _storageBucket,
    );
  }

  static Future<void> initialize() async {
    await Firebase.initializeApp(
      options: currentPlatform,
    );
  }
}
