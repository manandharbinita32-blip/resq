
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../role_selection_screen.dart';
import '../../admin/screens/admin_dashboard.dart';
import '../../veterinary/screens/veterinary_dashboard.dart';

import 'home_screen.dart';

class AuthWrapper extends StatelessWidget {
  const AuthWrapper({super.key});

  static const Color primaryGreen = Color(0xFF397D83);
  static const Color backgroundColor = Color(0xFFF4F6F8);
  static const Color textColor = Color(0xFF243447);

  // Check the signed-in account's role
  Future<Widget> getUserDashboard(String uid) async {
    // First check whether the account is an admin
    final adminDocument = await FirebaseFirestore.instance
        .collection('admins')
        .doc(uid)
        .get();

    if (adminDocument.exists &&
        adminDocument.data()?['role'] == 'admin') {
      return const AdminDashboard();
    }

    // Next check whether the account is a veterinarian
    final vetDocument = await FirebaseFirestore.instance
        .collection('veterinarians')
        .doc(uid)
        .get();

    if (vetDocument.exists) {
      final vetData = vetDocument.data();

      if (vetData?['role'] == 'veterinarian' &&
          vetData?['status'] == 'approved') {
        return const VeterinaryDashboard();
      }

      // Pending or rejected veterinary accounts cannot enter
      return const RoleSelectionScreen();
    }

    // If neither admin nor veterinarian, open User Dashboard
    return const HomeScreen();
  }

  @override
  Widget build(BuildContext context) {
    return StreamBuilder<User?>(
      stream: FirebaseAuth.instance.authStateChanges(),
      builder: (context, authSnapshot) {
        if (authSnapshot.connectionState == ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: backgroundColor,
            body: Center(
              child: CircularProgressIndicator(
                color: primaryGreen,
              ),
            ),
          );
        }

        if (authSnapshot.hasError) {
          return Scaffold(
            backgroundColor: backgroundColor,
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Authentication error: ${authSnapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(
                    color: textColor,
                    fontSize: 16,
                  ),
                ),
              ),
            ),
          );
        }

        final user = authSnapshot.data;

        // Nobody is signed in
        if (user == null) {
          return const RoleSelectionScreen();
        }

        // Check the account role
        return FutureBuilder<Widget>(
          future: getUserDashboard(user.uid),
          builder: (context, dashboardSnapshot) {
            if (dashboardSnapshot.connectionState ==
                ConnectionState.waiting) {
              return const Scaffold(
                backgroundColor: backgroundColor,
                body: Center(
                  child: CircularProgressIndicator(
                    color: primaryGreen,
                  ),
                ),
              );
            }

            if (dashboardSnapshot.hasError) {
              return Scaffold(
                backgroundColor: backgroundColor,
                body: Center(
                  child: Padding(
                    padding: const EdgeInsets.all(20),
                    child: Text(
                      'Unable to load your dashboard: '
                          '${dashboardSnapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: textColor,
                        fontSize: 16,
                      ),
                    ),
                  ),
                ),
              );
            }

            return dashboardSnapshot.data ??
                const RoleSelectionScreen();
          },
        );
      },
    );
  }
}
