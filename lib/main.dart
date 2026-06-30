import 'package:flutter/material.dart';
import 'package:veior_apps/colors.dart';
import 'package:veior_apps/config/size_config.dart';
import 'package:veior_apps/routes/app_routes.dart';
import 'package:veior_apps/splash_screen.dart';

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return MaterialApp(
      routes: routes,
      debugShowCheckedModeBanner: false,
      initialRoute: SplashScreen.routeName,
      theme: ThemeData(
        useMaterial3: true,
        fontFamily: 'Nunito',
        scaffoldBackgroundColor: white,
      ),
    );
  }
}
