import 'package:flutter/material.dart';
import 'package:gerador_senhas/screens/home/home_screen.dart';
import 'package:gerador_senhas/screens/home/new_password_screen.dart';

import 'package:gerador_senhas/screens/login_screen.dart';

import 'package:gerador_senhas/screens/splash/splash_screen.dart';
import 'package:gerador_senhas/screens/intro/intro_screen.dart';

class Routes {
  static const String splash = '/';
  static const String intro = '/intro';
  static const String home = '/home';
  static const String login = '/login';
  static const String senhas = '/senhas';
static const String criar = '/criar';

  static Route<dynamic> generateRoute(RouteSettings settings) {
    switch (settings.name) {
      case splash:
        return MaterialPageRoute(builder: (_) => SplashScreen());
      case intro:
        return MaterialPageRoute(builder: (_) => IntroScreen());
      case login:
        return MaterialPageRoute(builder: (_) => LoginScreen());
       case senhas:
        return MaterialPageRoute(builder: (_) => PasswordScreen());  
         case criar:
        return MaterialPageRoute(builder: (_) => NewPasswordScreen()); 
      default:
        return MaterialPageRoute(
          builder: (_) =>
              Scaffold(body: Center(child: Text('Rota não encontrada!'))),
        );
    }
  }
}
