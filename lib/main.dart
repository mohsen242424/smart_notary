import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:intl/date_symbol_data_local.dart';
import 'l10n/app_localizations.dart';

import 'providers/settings_providers.dart';
import 'screens/main_nav_shell.dart';
import 'screens/start/start_shell_screen.dart';
import 'screens/splash_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await bootstrapAppLocaleFromPrefs();
  await initializeDateFormatting('ar', null);
  await initializeDateFormatting('en', null);

  const firebaseOptions = FirebaseOptions(
    apiKey: 'AIzaSyDWuZ4LZ-s1AE_aGSV2TF0-G8kFp00960M',
    appId: '1:1069412004891:android:5efa8145fb681cfabe74be',
    messagingSenderId: '1069412004891',
    projectId: 'child-9babf',
    storageBucket: 'child-9babf.firebasestorage.app',
  );
  await Firebase.initializeApp(
    options: kIsWeb
        ? const FirebaseOptions(
            apiKey: 'AIzaSyDWuZ4LZ-s1AE_aGSV2TF0-G8kFp00960M',
            appId: '1:1069412004891:web:YOUR_WEB_APP_ID',
            messagingSenderId: '1069412004891',
            projectId: 'child-9babf',
            storageBucket: 'child-9babf.appspot.com',
          )
        : firebaseOptions,
  );

  runApp(const ProviderScope(child: ChildHealthApp()));
}

class ChildHealthApp extends ConsumerWidget {
  const ChildHealthApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final locale = ref.watch(localeProvider);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Manaa',
      locale: locale,
      supportedLocales: AppLocalizations.supportedLocales,
      localizationsDelegates: [
        AppLocalizations.delegate,
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      builder: (context, child) {
        final currentLocale = Localizations.localeOf(context);
        final isArabic = currentLocale.languageCode == 'ar';
        return Directionality(
          textDirection: isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: child ?? const SizedBox.shrink(),
        );
      },
      theme: buildManaaTheme(),
      themeMode: ThemeMode.light,
      home: const SplashScreen(),
    );
  }
}

class AuthGate extends StatefulWidget {
  const AuthGate({super.key});

  @override
  State<AuthGate> createState() => _AuthGateState();
}

class _AuthGateState extends State<AuthGate> {
  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            body: Center(child: CircularProgressIndicator()),
          );
        }
        final signedIn = snapshot.data != null;
        return signedIn ? const MainNavShell() : const StartShellScreen();
      },
    );
  }
}
