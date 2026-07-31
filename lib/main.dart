import 'package:flutter/material.dart';
import 'package:flutter_localizations/flutter_localizations.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_analytics/observer.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'firebase_options.dart';
import 'config/orders_manager.dart';
import 'paginas/splash_pag.dart';  
import 'paginas/login_pag.dart';
import 'paginas/register_pag.dart';
import 'paginas/home_pag.dart';
import 'paginas/membresia_pag.dart';
import 'paginas/perfil_pag.dart';
import 'paginas/app_localizations.dart'; 

class LocaleNotifier extends ChangeNotifier {
  Locale _locale;
  LocaleNotifier(this._locale);

  Locale get locale => _locale;

  void changeLocale(Locale newLocale) {
    _locale = newLocale;
    notifyListeners();
  }
}

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  FirebaseAnalytics.instance.logEvent(name: "app_open_manual");

  final prefs = await SharedPreferences.getInstance();
  final savedLang = prefs.getString('idioma') ?? 'es';
  final initialLocale = Locale(savedLang);

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (_) => LocaleNotifier(initialLocale)),
        ChangeNotifierProvider(create: (_) => OrdersManager()),
      ],
      child: const MyApp(),
    ),
  );
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    final FirebaseAnalytics analytics = FirebaseAnalytics.instance;
    final localeNotifier = Provider.of<LocaleNotifier>(context);

    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'FoodMind',
      locale: localeNotifier.locale,
      supportedLocales: const [
        Locale('es', 'ES'),
        Locale('en', 'US'),
        Locale('pt', 'BR'),
        Locale('fr', 'FR'),
      ],
      localizationsDelegates: const [
        AppLocalizationsDelegate(), 
        GlobalMaterialLocalizations.delegate,
        GlobalWidgetsLocalizations.delegate,
        GlobalCupertinoLocalizations.delegate,
      ],
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
        useMaterial3: true,
      ),
      navigatorObservers: [
        FirebaseAnalyticsObserver(analytics: analytics),
      ],
      home: const SplashPage(),  
      routes: {
        '/login': (context) => const LoginPage(),  
        '/register': (context) => const RegisterPage(),
        '/home': (context) => const HomePage(),
        '/perfil': (context) => const PerfilPage(),
        '/membresia': (context) => const MembresiaPage(),
      },
    );
  }
}