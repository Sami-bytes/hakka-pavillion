import 'package:flutter/material.dart';
import 'screens/home_screen.dart';
import 'theme.dart';

void main() {
  runApp(const HakkaPavillionApp());
}


/// Root widget: sets app title, theme, first screen
class HakkaPavillionApp extends StatelessWidget {
  const HakkaPavillionApp({super.key});


  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Hakka Pavillion',
      theme: buildAppTheme(),
      debugShowCheckedModeBanner: false,
      home: const HomeScreen(),
    );
  }
}




