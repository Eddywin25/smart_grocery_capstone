import 'dart:async';

import 'package:flutter/foundation.dart';
import 'package:material_ui/material_ui.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_app_check/firebase_app_check.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:hive_flutter/hive_flutter.dart';

import 'package:smart_grocery/firebase_options.dart';
import 'package:smart_grocery/services/auth/auth_service.dart';
import 'package:smart_grocery/shared/routing/router.dart';
import 'package:smart_grocery/features/inventory/domain/models/inventory_item.dart';
import 'package:smart_grocery/features/inventory/domain/models/food_removal_event.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Set up Firebase (barcode lookup, Gemini and the backend API need it)
  await Firebase.initializeApp(options: DefaultFirebaseOptions.currentPlatform);
  debugPrint('✅ Firebase Core initialized!');

  // A sideloaded APK on an emulator can't pass Play Integrity, so builds for
  // graders pass a registered App Check debug token at build time:
  //   flutter build apk --release --dart-define=APP_CHECK_DEBUG_TOKEN=<token>
  // The token is never committed; delete it in the Firebase Console after
  // grading. Without it, debug builds use a per-install debug token and
  // release builds use Play Integrity, as before.
  const demoAppCheckToken = String.fromEnvironment('APP_CHECK_DEBUG_TOKEN');

  // todo (milestone-3): Replace web ReCaptchaV3Provider key via
  // String.fromEnvironment before production web release.
  await FirebaseAppCheck.instance.activate(
    providerAndroid: demoAppCheckToken.isNotEmpty
        ? const AndroidDebugProvider(debugToken: demoAppCheckToken)
        : kDebugMode
        ? const AndroidDebugProvider()
        : const AndroidPlayIntegrityProvider(),
    providerWeb: kDebugMode
        ? WebDebugProvider()
        : ReCaptchaV3Provider(
            const String.fromEnvironment(
              'RECAPTCHA_V3_SITE_KEY',
              defaultValue: 'debug-placeholder-site-key',
            ),
          ),
  );
  debugPrint('🛡️ Firebase App Check activated!');

  // Cloud Functions need a signed-in user. Sign in anonymously in the
  // background so the app opens instantly even offline; the barcode lookup
  // calls ensureSignedIn() again before every request.
  unawaited(
    AuthService().ensureSignedIn().then(
      (_) => debugPrint('🔑 Signed in anonymously.'),
      onError: (Object e) => debugPrint(
        '🔑 Anonymous sign-in deferred: '
        '${e is FirebaseAuthException ? explainSignInError(e.code) : e}',
      ),
    ),
  );

  // Set up Hive
  await Hive.initFlutter();

  Hive.registerAdapter(InventoryItemAdapter());
  Hive.registerAdapter(StorageLocationAdapter());
  Hive.registerAdapter(PackageAdapter());
  Hive.registerAdapter(FoodItemOutcomeAdapter());
  Hive.registerAdapter(FoodRemovalEventAdapter());

  await Hive.openBox<InventoryItem>('inventory');
  await Hive.openBox<FoodRemovalEvent>('food_history');

  // Run App
  runApp(const ProviderScope(child: MyApp()));
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  // Widget at root of application
  @override
  Widget build(BuildContext context) {
    return MaterialApp.router(
      routerConfig: router, // Uses go_router for navigation
    );
  }
}
