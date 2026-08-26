import 'package:flutter/material.dart';
import 'screens/splash.dart';

void main() {
  runApp(const AguaApp());
}

class AguaApp extends StatefulWidget {
  const AguaApp({super.key});

  @override
  State<AguaApp> createState() => _AguaAppState();
}

class _AguaAppState extends State<AguaApp> {
  bool temaEscuro = false;

  void alterarTema(bool valor) {
    setState(() {
      temaEscuro = valor;
    });
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Consumo de Água',
      themeMode: temaEscuro ? ThemeMode.dark : ThemeMode.light,

      theme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.light,
      ),

      darkTheme: ThemeData(
        useMaterial3: true,
        colorSchemeSeed: Colors.blue,
        brightness: Brightness.dark,
      ),

      home: SplashScreen(temaEscuro: temaEscuro, onTemaChanged: alterarTema),
    );
  }
}
