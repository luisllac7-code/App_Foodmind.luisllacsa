import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:firebase_analytics/firebase_analytics.dart';
import 'package:firebase_analytics/observer.dart';
import 'package:provider/provider.dart';
import 'firebase_options.dart';
import 'config/orders_manager.dart';
import 'paginas/login_pag.dart';
import 'paginas/register_pag.dart';
import 'paginas/home_pag.dart';
import 'paginas/membresia_pag.dart';
import 'paginas/perfil_pag.dart';


void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );


  FirebaseAnalytics.instance.logEvent(name: "app_open_manual");

  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    
    final FirebaseAnalytics analytics = FirebaseAnalytics.instance;

    return ChangeNotifierProvider(
      create: (_) => OrdersManager(),
      child: MaterialApp(
        debugShowCheckedModeBanner: false,
        title: 'FoodMind',
        theme: ThemeData(
          colorScheme: ColorScheme.fromSeed(seedColor: Colors.teal),
          useMaterial3: true,
        ),

        navigatorObservers: [
          FirebaseAnalyticsObserver(analytics: analytics),
        ],


        home: const LoginPage(),

        routes: {
          '/register': (context) => const RegisterPage(),
          '/home': (context) => const HomePage(),
          '/perfil': (context) => const PerfilPage(),
          '/membresia': (context) => const MembresiaPage(),
        },
      ),
    );
  }
}
