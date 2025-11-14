import 'package:educalog/widgets/auth_check.dart';
import 'package:educalog/screens/create_delivery_screen.dart';
import 'package:educalog/screens/create_user_screen.dart';
import 'package:flutter/material.dart';

class MeuAplicativo extends StatelessWidget {
  const MeuAplicativo({Key? key}) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'educalog',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        primarySwatch: Colors.blue,
      ),
      home: const AuthCheck(),
      routes: {
        '/create_delivery': (context) => const CreateDeliveryScreen(),
        '/create_user': (context) => const CreateUserScreen(),
      },
    );
  }
}