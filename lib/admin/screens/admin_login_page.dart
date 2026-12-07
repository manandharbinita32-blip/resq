
import 'package:flutter/material.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

import '../../users/screens/auth_wrapper.dart';

class AdminLoginPage extends StatefulWidget {
  const AdminLoginPage({super.key});

  @override
  State<AdminLoginPage> createState() => _AdminLoginPageState();
}

class _AdminLoginPageState extends State<AdminLoginPage> {
  final TextEditingController emailController = TextEditingController();
  final TextEditingController passwordController = TextEditingController();

  bool isLoading = false;
  bool hidePassword = true;
  String errorMessage = '';

  static const Color primaryTeal = Color(0xFF397D83);
  static const Color darkTeal = Color(0xFF245A5E);
  static const Color background = Color(0xFFF8F6F1);
  static const Color textDark = Color(0xFF252923);
  static const Color textMuted = Color(0xFF85877F);
  static const Color border = Color(0xFFEAE6DF);
  static const Color danger = Color(0xFFBC625B);

  // ==================================================
  // ADMIN LOGIN
  // ==================================================

  Future<void> loginAdmin() async {
    if (emailController.text.trim().isEmpty ||
        passwordController.text.isEmpty) {
      setState(() {
        errorMessage = 'Please enter your email and password.';
      });
      return;
    }

    setState(() {
      isLoading = true;
      errorMessage = '';
    });

    try {
      // Step 1: Authenticate using Firebase
      final credential =
      await FirebaseAuth.instance.signInWithEmailAndPassword(
        email: emailController.text.trim(),
        password: passwordController.text,
      );

      final user = credential.user;

      if (user == null) {
        throw Exception('Firebase user not found.');
      }

      debugPrint('ADMIN LOGIN SUCCESS');
      debugPrint('ADMIN UID: ${user.uid}');

      // Step 2: Check admin record in Firestore
      final adminDocument = await FirebaseFirestore.instance
          .collection('admins')
          .doc(user.uid)
          .get();

      debugPrint('ADMIN DOCUMENT EXISTS: ${adminDocument.exists}');
      debugPrint('ADMIN DATA: ${adminDocument.data()}');

      // Step 3: Verify admin role
      if (!adminDocument.exists ||
          adminDocument.data()?['role'] != 'admin') {
        await FirebaseAuth.instance.signOut();

        if (!mounted) return;

        setState(() {
          errorMessage =
          'Access denied. This account is not an admin.';
          isLoading = false;
        });
        return;
      }

      if (!mounted) return;

      // Step 4: Clear previous login screens and open AuthWrapper.
      // AuthWrapper checks Firebase authentication and opens
      // the correct dashboard.
      Navigator.of(context).pushAndRemoveUntil(
        MaterialPageRoute(
          builder: (context) => const AuthWrapper(),
        ),
            (route) => false,
      );
    } on FirebaseAuthException catch (e) {
      String message = 'Login failed. Please try again.';

      if (e.code == 'user-not-found' ||
          e.code == 'invalid-credential' ||
          e.code == 'wrong-password') {
        message = 'Invalid email or password.';
      } else if (e.code == 'invalid-email') {
        message = 'Please enter a valid email address.';
      } else if (e.code == 'too-many-requests') {
        message = 'Too many attempts. Please try again later.';
      } else if (e.code == 'network-request-failed') {
        message = 'Please check your internet connection.';
      }

      if (!mounted) return;

      setState(() {
        errorMessage = message;
        isLoading = false;
      });
    } catch (e) {
      debugPrint('ADMIN LOGIN ERROR: $e');

      if (!mounted) return;

      setState(() {
        errorMessage =
        'Unable to verify admin account. Check Firestore permissions.';
        isLoading = false;
      });
    }
  }

  // ==================================================
  // FORGOT PASSWORD
  // ==================================================

  Future<void> resetAdminPassword() async {
    final email = emailController.text.trim();

    if (email.isEmpty) {
      setState(() {
        errorMessage = 'Enter your admin email first.';
      });
      return;
    }

    setState(() {
      errorMessage = '';
    });

    try {
      await FirebaseAuth.instance.sendPasswordResetEmail(
        email: email,
      );

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Password reset email sent. Check your inbox.',
          ),
        ),
      );
    } on FirebaseAuthException catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = e.code == 'invalid-email'
            ? 'Enter a valid email address.'
            : 'Could not send reset email. Please try again.';
      });
    } catch (e) {
      if (!mounted) return;

      setState(() {
        errorMessage = 'Something went wrong. Please try again.';
      });
    }
  }

  // ==================================================
  // INPUT FIELD
  // ==================================================

  Widget buildInputField({
    required String hint,
    required IconData icon,
    required TextEditingController controller,
    bool isPassword = false,
  }) {
    return TextField(
      controller: controller,
      obscureText: isPassword && hidePassword,
      keyboardType: isPassword
          ? TextInputType.visiblePassword
          : TextInputType.emailAddress,
      autocorrect: false,
      enableSuggestions: !isPassword,
      textInputAction:
      isPassword ? TextInputAction.done : TextInputAction.next,
      onSubmitted: isPassword ? (_) => loginAdmin() : null,
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: const TextStyle(
          color: textMuted,
          fontSize: 14,
        ),
        prefixIcon: Icon(
          icon,
          color: primaryTeal,
          size: 21,
        ),
        suffixIcon: isPassword
            ? IconButton(
          onPressed: () {
            setState(() {
              hidePassword = !hidePassword;
            });
          },
          icon: Icon(
            hidePassword
                ? Icons.visibility_off_outlined
                : Icons.visibility_outlined,
            color: textMuted,
            size: 21,
          ),
        )
            : null,
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 16,
          vertical: 19,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: border),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(color: border),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(15),
          borderSide: const BorderSide(
            color: primaryTeal,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  @override
  void dispose() {
    emailController.dispose();
    passwordController.dispose();
    super.dispose();
  }

  // ==================================================
  // LOGIN SCREEN UI
  // ==================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: Stack(
          children: [
            SingleChildScrollView(
              child: Column(
                children: [
                  // HEADER
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.fromLTRB(24, 65, 24, 65),
                    decoration: const BoxDecoration(
                      gradient: LinearGradient(
                        colors: [darkTeal, primaryTeal],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      ),
                      borderRadius: BorderRadius.only(
                        bottomLeft: Radius.circular(38),
                        bottomRight: Radius.circular(38),
                      ),
                    ),
                    child: Column(
                      children: [
                        Container(
                          height: 88,
                          width: 88,
                          decoration: BoxDecoration(
                            color: Colors.white.withValues(alpha: 0.15),
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.white.withValues(alpha: 0.3),
                              width: 1.5,
                            ),
                          ),
                          child: const Icon(
                            Icons.admin_panel_settings_rounded,
                            color: Colors.white,
                            size: 49,
                          ),
                        ),
                        const SizedBox(height: 20),
                        const Text(
                          'ResQ Admin',
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 29,
                            fontWeight: FontWeight.bold,
                            letterSpacing: 0.5,
                          ),
                        ),
                        const SizedBox(height: 8),
                        Text(
                          'Management Portal',
                          style: TextStyle(
                            color: Colors.white.withValues(alpha: 0.85),
                            fontSize: 14,
                            letterSpacing: 1,
                          ),
                        ),
                      ],
                    ),
                  ),

                  // LOGIN CARD
                  Transform.translate(
                    offset: const Offset(0, -32),
                    child: Padding(
                      padding: const EdgeInsets.symmetric(horizontal: 22),
                      child: Container(
                        width: double.infinity,
                        padding: const EdgeInsets.all(25),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(25),
                          border: Border.all(
                            color: border.withValues(alpha: 0.7),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: darkTeal.withValues(alpha: 0.09),
                              blurRadius: 25,
                              offset: const Offset(0, 10),
                            ),
                          ],
                        ),
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            const Text(
                              'Welcome Back!',
                              style: TextStyle(
                                color: textDark,
                                fontSize: 24,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            const SizedBox(height: 7),
                            const Text(
                              'Sign in to manage animal rescue activities.',
                              style: TextStyle(
                                color: textMuted,
                                fontSize: 13,
                              ),
                            ),
                            const SizedBox(height: 30),

                            const Text(
                              'Email Address',
                              style: TextStyle(
                                color: textDark,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            buildInputField(
                              hint: 'Enter your admin email',
                              icon: Icons.email_outlined,
                              controller: emailController,
                            ),

                            const SizedBox(height: 21),

                            const Text(
                              'Password',
                              style: TextStyle(
                                color: textDark,
                                fontSize: 13,
                                fontWeight: FontWeight.w700,
                              ),
                            ),
                            const SizedBox(height: 10),
                            buildInputField(
                              hint: 'Enter your password',
                              icon: Icons.lock_outline_rounded,
                              controller: passwordController,
                              isPassword: true,
                            ),

                            // FORGOT PASSWORD
                            Align(
                              alignment: Alignment.centerRight,
                              child: TextButton(
                                onPressed: isLoading
                                    ? null
                                    : resetAdminPassword,
                                child: const Text(
                                  'Forgot Password?',
                                  style: TextStyle(
                                    color: primaryTeal,
                                    fontWeight: FontWeight.w600,
                                  ),
                                ),
                              ),
                            ),

                            // ERROR MESSAGE
                            if (errorMessage.isNotEmpty) ...[
                              const SizedBox(height: 10),
                              Container(
                                width: double.infinity,
                                padding: const EdgeInsets.all(12),
                                decoration: BoxDecoration(
                                  color: const Color(0xFFFFF0EF),
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Row(
                                  crossAxisAlignment: CrossAxisAlignment.start,
                                  children: [
                                    const Icon(
                                      Icons.error_outline,
                                      color: danger,
                                      size: 19,
                                    ),
                                    const SizedBox(width: 9),
                                    Expanded(
                                      child: Text(
                                        errorMessage,
                                        style: const TextStyle(
                                          color: danger,
                                          fontSize: 12,
                                        ),
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                            ],

                            const SizedBox(height: 20),

                            // LOGIN BUTTON
                            SizedBox(
                              width: double.infinity,
                              height: 55,
                              child: ElevatedButton(
                                onPressed: isLoading ? null : loginAdmin,
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: primaryTeal,
                                  disabledBackgroundColor:
                                  primaryTeal.withValues(alpha: 0.6),
                                  foregroundColor: Colors.white,
                                  elevation: 0,
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(15),
                                  ),
                                ),
                                child: isLoading
                                    ? const SizedBox(
                                  height: 23,
                                  width: 23,
                                  child: CircularProgressIndicator(
                                    color: Colors.white,
                                    strokeWidth: 2.5,
                                  ),
                                )
                                    : const Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.center,
                                  children: [
                                    Text(
                                      'LOGIN TO DASHBOARD',
                                      style: TextStyle(
                                        fontSize: 14,
                                        fontWeight: FontWeight.bold,
                                        letterSpacing: 0.7,
                                      ),
                                    ),
                                    SizedBox(width: 10),
                                    Icon(
                                      Icons.arrow_forward_rounded,
                                      size: 19,
                                    ),
                                  ],
                                ),
                              ),
                            ),

                            const SizedBox(height: 24),

                            // SECURITY FOOTER
                            const Row(
                              children: [
                                Expanded(
                                  child: Divider(color: border),
                                ),
                                Padding(
                                  padding: EdgeInsets.symmetric(
                                    horizontal: 12,
                                  ),
                                  child: Text(
                                    'SECURE ADMIN ACCESS',
                                    style: TextStyle(
                                      color: textMuted,
                                      fontSize: 10,
                                      fontWeight: FontWeight.w600,
                                      letterSpacing: 1,
                                    ),
                                  ),
                                ),
                                Expanded(
                                  child: Divider(color: border),
                                ),
                              ],
                            ),
                          ],
                        ),
                      ),
                    ),
                  ),

                  // BOTTOM FOOTER
                  const Padding(
                    padding: EdgeInsets.only(bottom: 25),
                    child: Column(
                      children: [
                        Icon(
                          Icons.favorite_rounded,
                          color: primaryTeal,
                          size: 19,
                        ),
                        SizedBox(height: 9),
                        Text(
                          'ResQ • Helping Animals, Together',
                          style: TextStyle(
                            color: textMuted,
                            fontSize: 12,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),

            // BACK BUTTON
            Positioned(
              top: 8,
              left: 8,
              child: IconButton(
                onPressed: () {
                  Navigator.pop(context);
                },
                style: IconButton.styleFrom(
                  backgroundColor: Colors.white.withValues(alpha: 0.15),
                ),
                icon: const Icon(
                  Icons.arrow_back_ios_new_rounded,
                  color: Colors.white,
                  size: 20,
                ),
                tooltip: 'Back to role selection',
              ),
            ),
          ],
        ),
      ),
    );
  }
}
