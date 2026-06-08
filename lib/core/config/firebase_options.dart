import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      return const FirebaseOptions(
        apiKey: 'AIzaSyDnKQNCcUwvVa_3Gk5Ag-pw9L6tBO9IJVw',
        appId: '1:353807317997:android:28939f941f9b2ab08245e4',
        messagingSenderId: '353807317997',
        projectId: 'fintrack-app-afa6b',
        authDomain: 'fintrack-app-afa6b.firebaseapp.com',
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return const FirebaseOptions(
          apiKey: 'AIzaSyDnKQNCcUwvVa_3Gk5Ag-pw9L6tBO9IJVw',
          appId: '1:353807317997:android:28939f941f9b2ab08245e4',
          messagingSenderId: '353807317997',
          projectId: 'fintrack-app-afa6b',
        );
      case TargetPlatform.iOS:
        return const FirebaseOptions(
          apiKey: 'AIzaSyDnKQNCcUwvVa_3Gk5Ag-pw9L6tBO9IJVw',
          appId: '1:353807317997:ios:4dfaf6c1f107e3a98245e4',
          messagingSenderId: '353807317997',
          projectId: 'fintrack-app-afa6b',
          iosBundleId: 'com.nizar.fintrack',
        );
      default:
        throw UnsupportedError(
          'DefaultFirebaseOptions are not supported for this platform: $defaultTargetPlatform',
        );
    }
  }
}
