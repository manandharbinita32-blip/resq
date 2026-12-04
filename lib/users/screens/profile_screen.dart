
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';

import '../services/user_service.dart';
import 'my_reports_screen.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  static const Color background = Color(0xFFF8F6F1);
  static const Color ink = Color(0xFF252923);
  static const Color muted = Color(0xFF85877F);
  static const Color rust = Color(0xFFB66F52);
  static const Color paleRust = Color(0xFFF0E5DD);
  static const Color white = Colors.white;
  static const Color border = Color(0xFFEAE6DF);
  static const Color danger = Color(0xFFBC625B);

  final UserService userService = UserService();
  final TextEditingController nameController = TextEditingController();

  Future<dynamic>? profileFuture;

  @override
  void initState() {
    super.initState();
    loadProfile();
  }

  @override
  void dispose() {
    nameController.dispose();
    super.dispose();
  }

  void loadProfile() {
    final user = FirebaseAuth.instance.currentUser;

    if (user != null) {
      profileFuture = userService.getUser(user.uid);
    }
  }

  void showMessage(String message, {bool error = false}) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? danger : ink,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Future<void> editProfile(String currentName) async {
    nameController.text = currentName;

    final newName = await showDialog<String>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Edit Profile',
            style: TextStyle(
              color: ink,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: TextField(
            controller: nameController,
            autofocus: true,
            decoration: InputDecoration(
              labelText: 'Full Name',
              prefixIcon: const Icon(
                Icons.person_outline,
                color: rust,
              ),
              filled: true,
              fillColor: background,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: BorderSide.none,
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(12),
                borderSide: const BorderSide(
                  color: rust,
                  width: 1.4,
                ),
              ),
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext),
              child: const Text(
                'Cancel',
                style: TextStyle(color: muted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: rust,
                foregroundColor: white,
                elevation: 0,
              ),
              onPressed: () {
                final name = nameController.text.trim();

                if (name.isEmpty) return;

                Navigator.pop(dialogContext, name);
              },
              child: const Text('Save'),
            ),
          ],
        );
      },
    );

    if (!mounted || newName == null || newName.isEmpty) return;

    final user = FirebaseAuth.instance.currentUser;
    if (user == null) return;

    try {
      await userService.updateUser(
        uid: user.uid,
        name: newName,
      );

      if (!mounted) return;

      setState(() {
        loadProfile();
      });

      showMessage('Profile updated successfully.');
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Unable to update profile. Please try again.',
        error: true,
      );
    }
  }

  Future<void> logout() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          backgroundColor: white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          title: const Text(
            'Log Out',
            style: TextStyle(
              color: ink,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to log out of ResQ?',
            style: TextStyle(
              color: muted,
              height: 1.5,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(dialogContext, false),
              child: const Text(
                'Cancel',
                style: TextStyle(color: muted),
              ),
            ),
            ElevatedButton(
              style: ElevatedButton.styleFrom(
                backgroundColor: danger,
                foregroundColor: white,
                elevation: 0,
              ),
              onPressed: () => Navigator.pop(dialogContext, true),
              child: const Text('Log Out'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    try {
      await FirebaseAuth.instance.signOut();

      if (!mounted) return;

      Navigator.of(context).popUntil((route) => route.isFirst);
    } catch (e) {
      if (!mounted) return;

      showMessage(
        'Unable to log out. Please try again.',
        error: true,
      );
    }
  }

  Widget sectionTitle(String title) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Text(
        title,
        style: const TextStyle(
          color: ink,
          fontSize: 17,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget profileAction({
    required IconData icon,
    required String title,
    required String subtitle,
    required VoidCallback onTap,
    Color iconColor = rust,
    Color iconBackground = paleRust,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
      ),
      child: ListTile(
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 15,
          vertical: 6,
        ),
        leading: Container(
          height: 45,
          width: 45,
          decoration: BoxDecoration(
            color: iconBackground,
            borderRadius: BorderRadius.circular(13),
          ),
          child: Icon(
            icon,
            color: iconColor,
            size: 22,
          ),
        ),
        title: Text(
          title,
          style: const TextStyle(
            color: ink,
            fontWeight: FontWeight.w600,
            fontSize: 14,
          ),
        ),
        subtitle: Padding(
          padding: const EdgeInsets.only(top: 4),
          child: Text(
            subtitle,
            style: const TextStyle(
              color: muted,
              fontSize: 12,
            ),
          ),
        ),
        trailing: const Icon(
          Icons.chevron_right,
          color: muted,
          size: 22,
        ),
        onTap: onTap,
      ),
    );
  }

  Widget informationRow({
    required IconData icon,
    required String label,
    required String value,
    Widget? trailing,
  }) {
    return Row(
      children: [
        Container(
          height: 39,
          width: 39,
          decoration: BoxDecoration(
            color: paleRust,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            color: rust,
            size: 20,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                label,
                style: const TextStyle(
                  color: muted,
                  fontSize: 11,
                ),
              ),
              const SizedBox(height: 4),
              Text(
                value,
                style: const TextStyle(
                  color: ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
        if (trailing != null) trailing,
      ],
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      return const Scaffold(
        backgroundColor: background,
        body: Center(
          child: Text('Please log in first'),
        ),
      );
    }

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'My Profile',
          style: TextStyle(
            color: ink,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: FutureBuilder(
        future: profileFuture,
        builder: (context, snapshot) {
          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: rust),
            );
          }

          if (snapshot.hasError) {
            return const Center(
              child: Text(
                'Unable to load profile.',
                style: TextStyle(color: danger),
              ),
            );
          }

          final data =
          snapshot.data?.data() as Map<String, dynamic>?;

          final name = data?['name'] ?? 'User';
          final email = data?['email'] ?? user.email ?? '';

          return SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(20, 12, 20, 32),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Profile header
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(21),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(20),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    children: [
                      Container(
                        padding: const EdgeInsets.all(5),
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: rust.withValues(alpha: 0.35),
                            width: 2,
                          ),
                        ),
                        child: const CircleAvatar(
                          radius: 42,
                          backgroundColor: paleRust,
                          child: Icon(
                            Icons.person_outline,
                            size: 45,
                            color: rust,
                          ),
                        ),
                      ),
                      const SizedBox(height: 15),
                      Text(
                        name.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 22,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 6),
                      Text(
                        email.toString(),
                        textAlign: TextAlign.center,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 13,
                        ),
                      ),
                      const SizedBox(height: 15),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 14,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: paleRust,
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_outlined,
                              color: rust,
                              size: 15,
                            ),
                            SizedBox(width: 6),
                            Text(
                              'ResQ Community Member',
                              style: TextStyle(
                                color: rust,
                                fontSize: 11,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 27),

                sectionTitle('Personal Information'),

                Container(
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: border),
                  ),
                  child: Column(
                    children: [
                      informationRow(
                        icon: Icons.person_outline,
                        label: 'Full Name',
                        value: name.toString(),
                        trailing: IconButton(
                          onPressed: () => editProfile(name.toString()),
                          icon: const Icon(
                            Icons.edit_outlined,
                            color: rust,
                            size: 21,
                          ),
                          tooltip: 'Edit name',
                        ),
                      ),
                      const Padding(
                        padding: EdgeInsets.symmetric(vertical: 15),
                        child: Divider(
                          height: 1,
                          color: border,
                        ),
                      ),
                      informationRow(
                        icon: Icons.email_outlined,
                        label: 'Email Address',
                        value: email.toString(),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 27),

                sectionTitle('My Activities'),

                profileAction(
                  icon: Icons.assignment_outlined,
                  title: 'My Rescue Reports',
                  subtitle: 'View your submitted animal reports',
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => const MyReportsScreen(),
                      ),
                    );
                  },
                ),

                const SizedBox(height: 14),

                sectionTitle('Account'),

                profileAction(
                  icon: Icons.logout,
                  title: 'Log Out',
                  subtitle: 'Sign out of your ResQ account',
                  iconColor: danger,
                  iconBackground: const Color(0xFFF8EAE7),
                  onTap: logout,
                ),

                const SizedBox(height: 18),

                const Center(
                  child: Column(
                    children: [
                      Text(
                        'ResQ',
                        style: TextStyle(
                          color: rust,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                          letterSpacing: 2,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Helping animals, one action at a time.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: muted,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }
}
