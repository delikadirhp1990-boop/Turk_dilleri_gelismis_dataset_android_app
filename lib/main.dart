import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_crashlytics/firebase_crashlytics.dart';
import 'package:provider/provider.dart';
import 'theme.dart';
import 'screens/login_screen.dart';
import 'screens/home_screen.dart';
import 'services/auth_service.dart';
import 'providers/theme_provider.dart';
import 'services/log_service.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();

  // Manuel başlatma: google-services.json içindeki değerlerle
  await Firebase.initializeApp(
    options: const FirebaseOptions(
      apiKey: 'AIzaSyCHgfn4Ux2BqRBHWyGGtpwlJCEMs4K9kK8',
      appId: '1:490480629851:android:715434d33e99c4574b677e',
      messagingSenderId: '490480629851', // project_number
      projectId: 'tdvys-725f1',
      storageBucket: 'tdvys-725f1.firebasestorage.app',
    ),
  );

  // Crashlytics hata yakalamayı başlat
  FlutterError.onError = FirebaseCrashlytics.instance.recordFlutterFatalError;

  runApp(MyApp());
}

class MyApp extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => ThemeProvider()),
        ChangeNotifierProvider(create: (_) => LogService()),
      ],
      child: Consumer<ThemeProvider>(
        builder: (context, themeProvider, _) {
          return MaterialApp(
            title: 'Türk Dilleri Sistemi',
            debugShowCheckedModeBanner: false,
            themeMode: themeProvider.themeMode,
            theme: AppTheme.lightTheme,
            darkTheme: AppTheme.darkTheme,
            home: AuthGate(),
          );
        },
      ),
    );
  }
}

class AuthGate extends StatelessWidget {
  @override
  Widget build(BuildContext context) {
    final auth = AuthService();
    return StreamBuilder(
      stream: auth.userStream,
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting)
          return Scaffold(body: Center(child: CircularProgressIndicator()));
        if (snapshot.hasData) return HomeScreen();
        return LoginScreen();
      },
    );
  }
}