

import 'package:educalog/services/auth_service.dart';
import 'package:flutter/material.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
import 'package:provider/provider.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'educalog.dart';
import 'emulator_config.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Connect to Firebase real (production)
  // Comment out emulator connection for production use
  // if (EmulatorConfig.useEmulator) {
  //   FirebaseFirestore.instance.useFirestoreEmulator(EmulatorConfig.firestoreHost, EmulatorConfig.firestorePort);
  //   await FirebaseAuth.instance.useAuthEmulator(EmulatorConfig.authHost, EmulatorConfig.authPort);
  // }

  runApp(
    MultiProvider(
      providers: [
        ChangeNotifierProvider(create: (context) => AuthService()),
      ],
      child: const Educalog(),
    ),
  );
}
