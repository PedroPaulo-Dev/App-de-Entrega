import 'package:educalog/login_page.dart';
import 'package:educalog/screens/role_screens.dart';
import 'package:educalog/screens/admin_panel.dart';
import 'package:educalog/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

class AuthCheck extends StatefulWidget {
  const AuthCheck({Key? key}) : super(key: key);



  @override
  _AuthCheckState createState() => _AuthCheckState();
}

class _AuthCheckState extends State<AuthCheck> {
  @override
  Widget build(BuildContext context) {
    AuthService auth = Provider.of<AuthService>(context);
    debugPrint('AuthCheck.build: isLoading=${auth.isLoading}, usuario=${auth.usuario?.email}, userModel=${auth.userModel?.role}');

    if (auth.isLoading) {
      return loading();
    }

    if (auth.usuario == null) {
      return const LoginPage();
    }

    final role = auth.userModel?.role ?? 'cliente';
    debugPrint('AuthCheck.build: final role=$role');
    switch (role) {
      case 'master':
        return const MasterHome();
      case 'admin':
        return const MasterHome(); // Admin também usa MasterHome
      case 'gestor':
        return const MasterHome(); // Gestor também usa MasterHome
      case 'entregador':
        return const EntregadorHome();
      default:
        return const ClienteHome();
    }
  }
  Widget loading() {
    return Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      )
    );
  }
}