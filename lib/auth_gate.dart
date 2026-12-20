
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import 'screens/auth/login_screen.dart';
import 'screens/dashboard_screen.dart';
import 'screens/group/group_selection_screen.dart';

class AuthGate extends StatelessWidget {
  const AuthGate({super.key});

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.hasError) {
          return _errorScreen(
            'Authentication Error',
            authSnapshot.error.toString(),
          );
        }

        if (authSnapshot.connectionState ==
            ConnectionState.waiting) {
          return _loadingScreen();
        }

        final user = authSnapshot.data;

        if (user == null) {
          return const LoginScreen();
        }

        return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('users')
              .doc(user.uid)
              .snapshots(),
          builder: (context, userSnapshot) {
            if (userSnapshot.hasError) {
              return _errorScreen(
                'Firestore Error',
                userSnapshot.error.toString(),
              );
            }

            if (userSnapshot.connectionState ==
                ConnectionState.waiting) {
              return _loadingScreen();
            }

            if (!userSnapshot.hasData ||
                !userSnapshot.data!.exists) {
              return _errorScreen(
                'Profile Error',
                'User profile not found in Firestore.',
              );
            }

            final userData = userSnapshot.data!.data();

            if (userData == null) {
              return _errorScreen(
                'Profile Error',
                'User profile data is empty.',
              );
            }

            final groupId = userData['groupId'];

            if (groupId == null ||
                groupId.toString().isEmpty) {
              return const GroupSelectionScreen();
            }

            return const DashboardScreen();
          },
        );
      },
    );
  }

  static Widget _loadingScreen() {
    return const Scaffold(
      body: Center(
        child: CircularProgressIndicator(),
      ),
    );
  }

  static Widget _errorScreen(
      String title,
      String message,
      ) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              const Icon(
                Icons.error_outline,
                color: Colors.red,
                size: 48,
              ),
              const SizedBox(height: 16),
              Text(
                title,
                style: const TextStyle(
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 12),
              SelectableText(
                message,
                textAlign: TextAlign.center,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
