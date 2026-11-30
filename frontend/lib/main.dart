import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:provider/provider.dart';
import 'services/auth_service.dart';
import 'services/api_service.dart';
import 'screens/login_screen.dart';
import 'screens/chat_feed_screen.dart';
import 'screens/feed_screen.dart';
import 'screens/main_nav_screen.dart';
import 'package:google_fonts/google_fonts.dart';
import 'l10n/app_localizations.dart';

import 'package:flutter_dotenv/flutter_dotenv.dart';

Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await dotenv.load(fileName: ".env");
  runApp(const CivicWorksApp());
}

class CivicWorksApp extends StatelessWidget {
  const CivicWorksApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => AuthService()),
        ChangeNotifierProxyProvider<AuthService, ApiService>(
          create: (_) => ApiService(),
          update: (_, auth, api) => api!..updateAuth(auth.currentUser, auth.token),
        ),
      ],
      child: MaterialApp(
        title: 'Civic Works Argentina',
        debugShowCheckedModeBanner: false,
        theme: ThemeData(
          useMaterial3: true,
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.indigo),
          textTheme: GoogleFonts.latoTextTheme(),
          inputDecorationTheme: const InputDecorationTheme(border: OutlineInputBorder()),
          appBarTheme: const AppBarTheme(
            backgroundColor: Colors.indigo,
            foregroundColor: Colors.white,
            centerTitle: true,
          ),
        ),
        localizationsDelegates: const [
          AppLocalizations.delegate,
          GlobalMaterialLocalizations.delegate,
          GlobalWidgetsLocalizations.delegate,
          GlobalCupertinoLocalizations.delegate,
        ],
        supportedLocales: const [
          Locale('es', ''), // Spanish
          Locale('en', ''), // English
        ],
        locale: const Locale('es', ''), // default to Spanish
        routes: {
          '/chat': (context) => const ChatFeedScreen(),
          '/feed': (context) => const FeedScreen(),
        },
        onGenerateRoute: (settings) {
          switch (settings.name) {
            case '/chat':
              return MaterialPageRoute(
                builder: (_) => const ChatFeedScreen(),
                settings: settings,
              );
            case '/feed':
              return MaterialPageRoute(
                builder: (_) => const FeedScreen(),
                settings: settings,
              );
            default:
              return null;
          }
        },
        home: const AuthWrapper(),
      ),
    );
  }
}

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});
  @override
  Widget build(BuildContext context) {
    final auth = Provider.of<AuthService>(context);
    if (auth.isAuthenticated) {
      return const MainNavScreen();
    }
    return const LoginScreen();
  }
}
