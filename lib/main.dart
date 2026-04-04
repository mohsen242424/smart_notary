import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/foundation.dart';
import 'package:intl/date_symbol_data_local.dart';

import 'screens/main_nav_shell.dart';
import 'screens/start/start_shell_screen.dart';
import 'theme/app_theme.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await initializeDateFormatting('ar', null);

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

  runApp(const ChildHealthApp());
}

class ChildHealthApp extends StatelessWidget {
  const ChildHealthApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'مناعة',
      locale: const Locale('ar', 'JO'),
      supportedLocales: const [Locale('ar', 'JO')],
      localizationsDelegates: const [
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: buildManaaTheme(),
      home: const _AppEntry(),
    );
  }
}

class _AppEntry extends StatefulWidget {
  const _AppEntry();

  @override
  State<_AppEntry> createState() => _AppEntryState();
}

class _AppEntryState extends State<_AppEntry> {
  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: TextDirection.rtl,
      child: StreamBuilder<User?>(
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
      ),
    );
  }
}
