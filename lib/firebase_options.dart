import 'package:firebase_core/firebase_core.dart' show FirebaseOptions;
import 'package:flutter/foundation.dart' show defaultTargetPlatform, kIsWeb, TargetPlatform;

class DefaultFirebaseOptions {
  static FirebaseOptions get currentPlatform {
    if (kIsWeb) {
      throw UnsupportedError(
        'Web platform is not supported on Flutter 3.38.5. '
        'Use Android, iOS, Windows, macOS, or Linux instead.'
      );
    }
    switch (defaultTargetPlatform) {
      case TargetPlatform.android:
        return android;
      case TargetPlatform.iOS:
        return ios;
      case TargetPlatform.macOS:
        return macos;
      case TargetPlatform.windows:
        return windows;
      case TargetPlatform.linux:
        return linux;
      default:
        throw UnsupportedError('DefaultFirebaseOptions are not supported for this platform.');
    }
  }

  static const FirebaseOptions web = FirebaseOptions(
    apiKey: 'AIzaSyDEgK1wPYsdswQD_eKOO9G3H3P1gB7RFvU',
    appId: '1:1023339346439:web:6740084a6e854aeb8508a2',
    messagingSenderId: '1023339346439',
    projectId: 'farm-equipment-app-47298',
    authDomain: 'farm-equipment-app-47298.firebaseapp.com',
    storageBucket: 'farm-equipment-app-47298.firebasestorage.app',
    measurementId: 'G-BE4JS2H947',
  );

  static const FirebaseOptions android = FirebaseOptions(
    apiKey: 'AIzaSyC8mFldXUpCXQw543uUnsVqivVI7eemlgw',
    appId: '1:1023339346439:android:23114aca8d2dfb3a8508a2',
    messagingSenderId: '1023339346439',
    projectId: 'farm-equipment-app-47298',
    storageBucket: 'farm-equipment-app-47298.firebasestorage.app',
  );

  static const FirebaseOptions ios = FirebaseOptions(
    apiKey: 'AIzaSyCSBylkqwhfsXr6Ol5_0ysMI2yZBBWdF7E',
    appId: '1:1023339346439:ios:40637924a0e5c1f48508a2',
    messagingSenderId: '1023339346439',
    projectId: 'farm-equipment-app-47298',
    storageBucket: 'farm-equipment-app-47298.firebasestorage.app',
    iosBundleId: 'com.example.farmEquipmentApp',
  );

  static const FirebaseOptions macos = FirebaseOptions(
    apiKey: 'AIzaSyCSBylkqwhfsXr6Ol5_0ysMI2yZBBWdF7E',
    appId: '1:1023339346439:ios:40637924a0e5c1f48508a2',
    messagingSenderId: '1023339346439',
    projectId: 'farm-equipment-app-47298',
    storageBucket: 'farm-equipment-app-47298.firebasestorage.app',
    iosBundleId: 'com.example.farmEquipmentApp',
  );

  static const FirebaseOptions windows = FirebaseOptions(
    apiKey: 'AIzaSyDEgK1wPYsdswQD_eKOO9G3H3P1gB7RFvU',
    appId: '1:1023339346439:web:e5ebdbd3880a1f3c8508a2',
    messagingSenderId: '1023339346439',
    projectId: 'farm-equipment-app-47298',
    authDomain: 'farm-equipment-app-47298.firebaseapp.com',
    storageBucket: 'farm-equipment-app-47298.firebasestorage.app',
    measurementId: 'G-HT5W3PV63T',
  );

  static const FirebaseOptions linux = FirebaseOptions(
    apiKey: 'YOUR_LINUX_API_KEY',
    appId: 'YOUR_LINUX_APP_ID',
    messagingSenderId: 'YOUR_MESSAGING_SENDER_ID',
    projectId: 'YOUR_PROJECT_ID',
    storageBucket: 'YOUR_PROJECT.appspot.com',
  );
}