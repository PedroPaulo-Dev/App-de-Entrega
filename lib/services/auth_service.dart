import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:flutter/cupertino.dart';
import '../models/user_model.dart';

class AuthException implements Exception {
  final String message;
  AuthException(this.message);
}


class AuthService extends ChangeNotifier {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  User? usuario;
  UserModel? userModel;
  bool isLoading = true;

  AuthService() {
    _authCheck();
}

  void _authCheck() {
    debugPrint('AuthService._authCheck: authStateChanges listener triggered');
    _auth.authStateChanges().listen((User? user) {
      debugPrint('AuthService._authCheck: user changed to ${user?.email ?? "null"}');
      usuario = user;
      isLoading = false;
      if (user != null) {
        _loadUserModel(user.uid);
      } else {
        userModel = null;
        debugPrint('AuthService._authCheck: userModel set to null');
      }
      notifyListeners();
      debugPrint('AuthService._authCheck: notifyListeners called');
    });
  }

  void _getUser() {
    debugPrint('AuthService._getUser: called, currentUser: ${_auth.currentUser?.email}');
    usuario = _auth.currentUser;
    if (usuario != null) {
      _loadUserModel(usuario!.uid);
    } else {
      userModel = null;
      debugPrint('AuthService._getUser: user is null, setting userModel to null');
    }
    notifyListeners();
  }

  Future<void> _loadUserModel(String uid) async {
    debugPrint('AuthService._loadUserModel: loading for uid $uid');
    try {
      final doc = await FirebaseFirestore.instance.collection('users').doc(uid).get();
      debugPrint('AuthService._loadUserModel: doc exists: ${doc.exists}');
      if (doc.exists) {
        final data = doc.data();
        debugPrint('AuthService._loadUserModel: raw data: $data');
        userModel = UserModel.fromMap(uid, data!);
        debugPrint('AuthService._loadUserModel: userModel role: ${userModel?.role}');
      } else {
        userModel = null;
        debugPrint('AuthService._loadUserModel: userModel set to null');
      }
    } catch (e) {
      debugPrint('AuthService._loadUserModel: error loading user model: $e');
      userModel = null;
    }
    notifyListeners();
  }

  Future<void> registrar(String email, String senha, {String role = 'cliente'}) async {
    debugPrint('AuthService.registrar: start for $email role=$role');
    try {
      // Store current user before creating new one
      final currentUser = _auth.currentUser;
      final currentUserEmail = currentUser?.email;
      final currentUserPassword = senha; // We'll use the same password for simplicity

      final cred = await _auth.createUserWithEmailAndPassword(email: email, password: senha);
      // Use the returned credential's user to avoid timing/race issues with currentUser
      final created = cred.user;
      debugPrint('AuthService.registrar: user created with uid=${created?.uid}');

      if (created != null) {
        final uid = created.uid;
        final userEmail = created.email ?? email;
        final model = UserModel(uid: uid, email: userEmail, role: role);
        debugPrint('AuthService.registrar: created UserModel with role=${model.role}');
        try {
          debugPrint('AuthService.registrar: writing user doc for $uid');
          await FirebaseFirestore.instance.collection('users').doc(uid).set(model.toMap());
          debugPrint('AuthService.registrar: write succeeded for $uid');

          // Sign back to the original user if we were logged in
          if (currentUser != null && currentUserEmail != null && currentUserPassword != null) {
            debugPrint('AuthService.registrar: signing back to original user $currentUserEmail');
            await _auth.signInWithEmailAndPassword(
              email: currentUserEmail,
              password: currentUserPassword,
            );
            debugPrint('AuthService.registrar: signed back to original user');
          }
        } catch (e) {
          debugPrint('AuthService.registrar: write failed: $e');
          throw AuthException('Falha ao criar o documento do usuário: $e');
        }
      } else {
        throw AuthException('Falha ao criar usuário (cred.user é nulo).');
      }
    } on FirebaseAuthException catch (e) {
      if(e.code == 'weak-password') {
        throw AuthException('A senha é muito fraca.');
      } else if (e.code == 'email-already-in-use') {
        throw AuthException('E-mail já cadastrado.');
      }
    } catch (e) {
      debugPrint('AuthService.registrar: unexpected error: $e');
      rethrow;
    }
  }

  Future<void> login(String email, String senha) async {
    debugPrint('AuthService.login: start for $email');
    try {
      debugPrint('AuthService.login: calling signInWithEmailAndPassword');
      await _auth.signInWithEmailAndPassword(email: email, password: senha);
      debugPrint('AuthService.login: signIn succeeded');
      _getUser();
    } on FirebaseAuthException catch (e) {
      debugPrint('AuthService.login: FirebaseAuthException: ${e.code} - ${e.message}');
      if (e.code == 'user-not-found') {
        throw AuthException('Email não encontrado.');
      } else if (e.code == 'wrong-password') {
        throw AuthException('Senha incorreta. Tente novamente.');
      } else {
        throw AuthException('Erro ao efetuar login: ${e.message}');
      }
    } catch (e) {
      debugPrint('AuthService.login: unexpected error: $e');
      rethrow;
    }
  }

  Future<void> logout() async {
    debugPrint('AuthService.logout: starting logout');
    await _auth.signOut();
    debugPrint('AuthService.logout: signOut completed');
    // Clear local state immediately
    usuario = null;
    userModel = null;
    debugPrint('AuthService.logout: local state cleared');
    notifyListeners();
    debugPrint('AuthService.logout: notifyListeners called');
  }

}
