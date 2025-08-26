import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:gear_share/service/server.dart';
import 'constant/app_routes.dart';
import 'constant/color.dart';
import 'package:flutter_localizations/flutter_localizations.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp();  // تهيئة Firebase

  await Server.init();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      locale: const Locale('ar'), // لغة التطبيق عربي
      supportedLocales: const [
        Locale('ar'), // تدعم اللغة العربية فقط
      ],
      localizationsDelegates: GlobalMaterialLocalizations.delegates,
      theme: ThemeData(
          fontFamily: 'TajawalMedium'
      ),
      color: ColorConstant.white,
      debugShowCheckedModeBanner: false,
      initialRoute: AppRoutes.splashScreen,
      onGenerateRoute: AppRoutes.generateRoute,
    );
  }
}
