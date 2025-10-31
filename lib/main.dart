import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:gerador_senhas/core/auth_guard.dart';
import 'package:gerador_senhas/firebase_options.dart';
import 'package:gerador_senhas/routes.dart';

void main() async {
WidgetsFlutterBinding.ensureInitialized();
await Firebase.initializeApp(
  options: DefaultFirebaseOptions.currentPlatform,
);

runApp(GeradorSenhaScreen());
}


class GeradorSenhaScreen extends StatelessWidget {
GeradorSenhaScreen({super.key});
@override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Gerador de Senhas',
      theme: ThemeData(primarySwatch: Colors.blue),


      debugShowCheckedModeBanner: false,

      initialRoute: Routes.splash,

      onGenerateRoute: Routes.generateRoute,
  
    );
  }
}
