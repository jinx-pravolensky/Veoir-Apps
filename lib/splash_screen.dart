import 'package:flutter/material.dart';
// import 'package:veior_apps/colors.dart';
import 'package:veior_apps/home_screen.dart';
import 'package:veior_apps/config/size_config.dart';
import 'package:animated_splash_screen/animated_splash_screen.dart';

class SplashScreen extends StatefulWidget {
  const SplashScreen({super.key});
  static String routeName = '/splash-screen';

  @override
  State<SplashScreen> createState() => _SplashScreenState();
}

class _SplashScreenState extends State<SplashScreen> {
  @override
  Widget build(BuildContext context) {
    SizeConfig().init(context);
    return AnimatedSplashScreen(
      duration: 3000,
      splashIconSize: double.infinity,
      backgroundColor: Colors.white,
      splashTransition: SplashTransition.fadeTransition,
      splash: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          // const Text(
          //   'Welcome to Veoir 👋',
          //   style: TextStyle(
          //     color: dark,
          //     fontSize: 18,
          //     fontWeight: FontWeight.bold,
          //   ),
          // ),
          Container(
            alignment: Alignment.center,
            child: Image.asset('assets/images/logo/Full Logo.png', width: 250),
          ),
          // const Text(
          //   'Copyright© 2026 Veoir',
          //   style: TextStyle(color: dark, fontSize: 12),
          // ),
        ],
      ),
      nextScreen: const HomeScreen(),
    );
  }
}
