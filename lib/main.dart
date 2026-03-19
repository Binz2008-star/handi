import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:firebase_core/firebase_core.dart';
import 'package:flutter/material.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

import 'core/providers/app_providers.dart';
import 'data/models/app_user.dart';
import 'features/auth/screens/role_selection_screen.dart';
import 'features/customer/screens/customer_home_screen.dart';
import 'features/worker/screens/worker_home_screen.dart';
import 'firebase_options.dart';

void main() async {
  WidgetsFlutterBinding.ensureInitialized();
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  // Dev auto-sign-in: creates test account or signs in if it exists
  final auth = FirebaseAuth.instance;
  if (auth.currentUser == null) {
    try {
      await auth.createUserWithEmailAndPassword(
        email: 'test@handi.dev',
        password: 'Test123456',
      );
    } on FirebaseAuthException catch (e) {
      if (e.code == 'email-already-in-use') {
        await auth.signInWithEmailAndPassword(
          email: 'test@handi.dev',
          password: 'Test123456',
        );
      }
    }
  }

  // Create user document if it doesn't exist
  final user = auth.currentUser;
  if (user != null) {
    final firestore = FirebaseFirestore.instance;
    final userDoc = await firestore.collection('users').doc(user.uid).get();
    if (!userDoc.exists) {
      await firestore.collection('users').doc(user.uid).set({
        'uid': user.uid,
        'phoneNumber': '+1234567890',
        'role': 'customer',
        'displayName': 'Test User',
        'createdAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });
    }
  }

  runApp(const ProviderScope(child: HandiApp()));
}

class HandiApp extends ConsumerWidget {
  const HandiApp({super.key});

  @override
  Widget build(BuildContext context, WidgetRef ref) {
    final userAsync = ref.watch(currentUserProvider);

    return MaterialApp(
      title: 'Handi Services',
      debugShowCheckedModeBanner: false,
      theme: ThemeData(
        colorScheme: ColorScheme.fromSeed(
          seedColor: const Color(0xFF2196F3),
          brightness: Brightness.light,
        ),
        useMaterial3: true,
      ),
      home: userAsync.when(
        loading: () =>
            const Scaffold(body: Center(child: CircularProgressIndicator())),
        error: (err, stack) =>
            Scaffold(body: Center(child: Text('Error: $err'))),
        data: (appUser) {
          if (appUser == null) {
            return const RoleSelectionScreen();
          }

          // Route based on stored role
          switch (appUser.role) {
            case UserRole.customer:
              return const CustomerHomeScreen();
            case UserRole.worker:
              return const WorkerHomeScreen();
          }
        },
      ),
    );
  }
}
