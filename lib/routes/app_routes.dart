import 'package:flutter/material.dart';
import 'package:veior_apps/home_screen.dart';
import 'package:veior_apps/splash_screen.dart';

final Map<String, WidgetBuilder> routes = {
  SplashScreen.routeName: (context) => const SplashScreen(),
  HomeScreen.routeName: (context) => const HomeScreen(),
};
