import 'package:educalog/widgets/auth_check.dart';
import 'package:educalog/screens/create_delivery_screen.dart';
import 'package:flutter/material.dart';

class Educalog extends StatelessWidget {
  const Educalog({super.key});

  @override
  Widget build(BuildContext context) {

    return MaterialApp(
      title: 'Educalog',
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),

      // Use AuthCheck as the home so the app shows LoginPage or HomeScreen
      // depending on the AuthService state.
      home: AuthCheck(),
      routes: {
        '/create_delivery': (context) => const CreateDeliveryScreen(),
      },

    );
  }
}