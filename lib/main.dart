import 'package:flutter/material.dart';
import 'screens/home_screen.dart'; // Importa la nueva pantalla

void main() {
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      debugShowCheckedModeBanner: false,
      title: 'Probabilidad Pro',
      theme: ThemeData(
        primarySwatch: Colors.indigo,
        useMaterial3: true, // Diseño moderno
      ),
      home: const HomeScreen(), // <-- CAMBIO IMPORTANTE
    );
  }
}