
import 'package:flutter/material.dart';

import 'users/screens/login_screen.dart';
import 'admin/screens/admin_login_page.dart';
import 'veterinary/screens/veterinary_login.dart';

const Color resqGreen = Color(0xFF397D83);
const Color resqDarkGreen = Color(0xFF245A5E);
const Color resqBackground = Color(0xFFF8F6F1);
const Color resqInk = Color(0xFF252923);
const Color resqMuted = Color(0xFF85877F);
const Color resqBorder = Color(0xFFEAE6DF);

// ==================================================
// FIRST SCREEN: WELCOME PAGE
// ==================================================

class RoleSelectionScreen extends StatelessWidget {
  const RoleSelectionScreen({super.key});

  void _openRoleSelection(BuildContext context) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => const LoginSelectionScreen(),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: resqBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 15, 22, 25),
            child: Column(
              children: [
                const SizedBox(height: 15),

                // Logo
                const _ResQLogo(),

                const SizedBox(height: 28),

                // Animal photo
                ClipRRect(
                  borderRadius: BorderRadius.circular(28),
                  child: SizedBox(
                    height: 350,
                    width: double.infinity,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        Image.network(
                          'https://images.unsplash.com/photo-1543466835-00a7907e9de1?w=1200&auto=format&fit=crop',
                          fit: BoxFit.cover,
                          errorBuilder: (context, error, stackTrace) {
                            return Container(
                              color: const Color(0xFFE5EDE8),
                              child: const Icon(
                                Icons.pets,
                                size: 90,
                                color: resqGreen,
                              ),
                            );
                          },
                        ),

                        Container(
                          decoration: const BoxDecoration(
                            gradient: LinearGradient(
                              begin: Alignment.topCenter,
                              end: Alignment.bottomCenter,
                              colors: [
                                Colors.transparent,
                                Color(0xCC000000),
                              ],
                            ),
                          ),
                        ),

                        const Positioned(
                          left: 22,
                          right: 22,
                          bottom: 25,
                          child: Text(
                            'A FRIEND IN NEED,\nA LIFE WORTH SAVING.',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 29,
                              height: 1.2,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 28),

                const Text(
                  'Welcome to ResQ',
                  style: TextStyle(
                    fontSize: 29,
                    fontWeight: FontWeight.w800,
                    color: resqInk,
                  ),
                ),

                const SizedBox(height: 10),

                const Text(
                  'Every life deserves a second chance.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 16,
                    fontWeight: FontWeight.w600,
                    color: resqGreen,
                  ),
                ),

                const SizedBox(height: 12),

                const Text(
                  'Together, we can rescue, protect and care '
                      'for animals in need.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    fontSize: 14,
                    height: 1.6,
                    color: resqMuted,
                  ),
                ),

                const SizedBox(height: 28),

                // Get Started
                SizedBox(
                  width: double.infinity,
                  height: 58,
                  child: ElevatedButton(
                    onPressed: () => _openRoleSelection(context),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: resqDarkGreen,
                      foregroundColor: Colors.white,
                      elevation: 2,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(16),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Get Started',
                          style: TextStyle(
                            fontSize: 17,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(width: 10),
                        Icon(Icons.arrow_forward_rounded),
                      ],
                    ),
                  ),
                ),

                const SizedBox(height: 22),

                const Text(
                  'CARE. RESCUE. CONNECT.',
                  style: TextStyle(
                    color: resqMuted,
                    fontSize: 11,
                    letterSpacing: 2,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================================================
// SECOND SCREEN: LOGIN SELECTION
// ==================================================

class LoginSelectionScreen extends StatelessWidget {
  const LoginSelectionScreen({super.key});

  void _openPage(BuildContext context, Widget page) {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (context) => page,
      ),
    );
  }

  void _goBackToWelcome(BuildContext context) {
    Navigator.pop(context);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: resqBackground,
      body: SafeArea(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.fromLTRB(22, 15, 22, 25),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Back button
                IconButton(
                  tooltip: 'Back to welcome screen',
                  onPressed: () => _goBackToWelcome(context),
                  icon: const Icon(
                    Icons.arrow_back_rounded,
                    color: resqDarkGreen,
                    size: 27,
                  ),
                  style: IconButton.styleFrom(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(13),
                      side: const BorderSide(color: resqBorder),
                    ),
                  ),
                ),

                const SizedBox(height: 25),

                const Center(
                  child: _ResQLogo(),
                ),

                const SizedBox(height: 35),

                const Center(
                  child: Text(
                    'Welcome Back!',
                    style: TextStyle(
                      fontSize: 29,
                      fontWeight: FontWeight.w800,
                      color: resqInk,
                    ),
                  ),
                ),

                const SizedBox(height: 10),

                const Center(
                  child: Text(
                    'Choose your account type to continue',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      fontSize: 14,
                      color: resqMuted,
                    ),
                  ),
                ),

                const SizedBox(height: 35),

                const Text(
                  'Continue as',
                  style: TextStyle(
                    color: resqInk,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 17),

                // User Login
                _LoginRoleCard(
                  icon: Icons.person_rounded,
                  title: 'User Login',
                  subtitle: 'Report animals and get help',
                  onTap: () => _openPage(
                    context,
                    const LoginScreen(),
                  ),
                ),

                const SizedBox(height: 16),

                // Admin Login
                _LoginRoleCard(
                  icon: Icons.admin_panel_settings_rounded,
                  title: 'Admin Login',
                  subtitle: 'Manage reports and system activities',
                  onTap: () => _openPage(
                    context,
                    const AdminLoginPage(),
                  ),
                ),

                const SizedBox(height: 16),

                // Veterinary Login
                _LoginRoleCard(
                  icon: Icons.medical_services_rounded,
                  title: 'Veterinary Login',
                  subtitle: 'Provide veterinary care and assistance',
                  onTap: () => _openPage(
                    context,
                    const VeterinaryLogin(),
                  ),
                ),

                const SizedBox(height: 25),

                // Veterinary approval information
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(16),
                  decoration: BoxDecoration(
                    color: const Color(0xFFE9F0EC),
                    borderRadius: BorderRadius.circular(16),
                  ),
                  child: const Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Icon(
                        Icons.info_outline_rounded,
                        color: resqDarkGreen,
                        size: 21,
                      ),
                      SizedBox(width: 11),
                      Expanded(
                        child: Text(
                          'Veterinary accounts require admin '
                              'approval before accessing the system.',
                          style: TextStyle(
                            color: resqDarkGreen,
                            fontSize: 13,
                            height: 1.5,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 30),

                const Center(
                  child: Text(
                    'CARE. RESCUE. CONNECT.',
                    style: TextStyle(
                      color: resqMuted,
                      fontSize: 11,
                      letterSpacing: 2,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }
}

// ==================================================
// COMMON LOGO
// ==================================================

class _ResQLogo extends StatelessWidget {
  const _ResQLogo();

  @override
  Widget build(BuildContext context) {
    return Row(
      mainAxisSize: MainAxisSize.min,
      children: [
        Container(
          height: 48,
          width: 48,
          decoration: BoxDecoration(
            color: resqDarkGreen,
            borderRadius: BorderRadius.circular(15),
          ),
          child: const Icon(
            Icons.pets_rounded,
            color: Colors.white,
            size: 27,
          ),
        ),

        const SizedBox(width: 11),

        const Text(
          'ResQ',
          style: TextStyle(
            fontSize: 28,
            fontWeight: FontWeight.w800,
            color: resqDarkGreen,
            letterSpacing: 0.5,
          ),
        ),
      ],
    );
  }
}

// ==================================================
// COMMON LOGIN CARD
// ==================================================

class _LoginRoleCard extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final VoidCallback onTap;

  const _LoginRoleCard({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Material(
      color: Colors.white,
      borderRadius: BorderRadius.circular(19),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(19),
        child: Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(19),
            border: Border.all(color: resqBorder),
          ),
          child: Row(
            children: [
              Container(
                height: 53,
                width: 53,
                decoration: BoxDecoration(
                  color: const Color(0xFFE9F0EC),
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  color: resqDarkGreen,
                  size: 27,
                ),
              ),

              const SizedBox(width: 15),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: resqInk,
                      ),
                    ),

                    const SizedBox(height: 5),

                    Text(
                      subtitle,
                      style: const TextStyle(
                        fontSize: 12,
                        color: resqMuted,
                      ),
                    ),
                  ],
                ),
              ),

              const Icon(
                Icons.arrow_forward_ios_rounded,
                color: resqGreen,
                size: 18,
              ),
            ],
          ),
        ),
      ),
    );
  }
}
