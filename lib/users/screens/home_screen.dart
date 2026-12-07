
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'profile_screen.dart';
import 'report_screen.dart';
import 'directory_screen.dart';
import 'adoption_screen.dart';
import 'my_reports_screen.dart';

// =======================================================
// RESQ USER THEME
// =======================================================

const Color background = Color(0xFFF3F6F3);
const Color ink = Color(0xFF123F33);
const Color muted = Color(0xFF718078);
const Color rust = Color(0xFF185B45);
const Color paleRust = Color(0xFFE8F3ED);
const Color white = Colors.white;
const Color softGrey = Color(0xFFE2EAE5);

const Color userTeal = Color(0xFF397D83);
const Color userLightTeal = Color(0xFFE5F0EF);
const Color userOrange = Color(0xFFD58A52);

// =======================================================
// USER HOME SCREEN
// =======================================================

class HomeScreen extends StatefulWidget {
  const HomeScreen({super.key});

  @override
  State<HomeScreen> createState() => _HomeScreenState();
}

class _HomeScreenState extends State<HomeScreen> {
  int selectedIndex = 0;

  final List<Widget> pages = [
    const HomeDashboard(),
    const ReportScreen(),
    const DirectoryScreen(),
    const AdoptionScreen(),
    const ProfileScreen(),
  ];

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      body: SafeArea(
        child: IndexedStack(
          index: selectedIndex,
          children: pages,
        ),
      ),
      bottomNavigationBar: Container(
        decoration: const BoxDecoration(
          color: white,
          border: Border(
            top: BorderSide(color: softGrey),
          ),
        ),
        child: BottomNavigationBar(
          currentIndex: selectedIndex,
          onTap: (index) {
            setState(() {
              selectedIndex = index;
            });
          },
          type: BottomNavigationBarType.fixed,
          backgroundColor: white,
          selectedItemColor: rust,
          unselectedItemColor: muted,
          selectedFontSize: 13,
          unselectedFontSize: 12,
          elevation: 0,
          iconSize: 25,
          items: const [
            BottomNavigationBarItem(
              icon: Icon(Icons.home_outlined),
              activeIcon: Icon(Icons.home_rounded),
              label: 'Home',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.add_a_photo_outlined),
              activeIcon: Icon(Icons.add_a_photo_rounded),
              label: 'Report',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.location_on_outlined),
              activeIcon: Icon(Icons.location_on_rounded),
              label: 'Services',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.pets_outlined),
              activeIcon: Icon(Icons.pets_rounded),
              label: 'Adoption',
            ),
            BottomNavigationBarItem(
              icon: Icon(Icons.person_outline_rounded),
              activeIcon: Icon(Icons.person_rounded),
              label: 'Profile',
            ),
          ],
        ),
      ),
    );
  }
}

// =======================================================
// USER HOME DASHBOARD
// =======================================================

class HomeDashboard extends StatelessWidget {
  const HomeDashboard({super.key});

  void openScreen(BuildContext context, Widget screen) {
    Navigator.push(
      context,
      MaterialPageRoute(builder: (_) => screen),
    );
  }

  @override
  Widget build(BuildContext context) {
    return SingleChildScrollView(
      padding: const EdgeInsets.fromLTRB(20, 18, 20, 30),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildTopBar(),
          const SizedBox(height: 30),
          buildIntroduction(),
          const SizedBox(height: 22),
          buildHero(context),
          const SizedBox(height: 30),
          buildSectionHeading(
            'Explore ResQ',
            'Everything you need to help animals',
          ),
          const SizedBox(height: 17),
          buildServiceGrid(context),
          const SizedBox(height: 28),
          buildQuickActions(context),
          const SizedBox(height: 30),
          buildRecentReports(context),
          const SizedBox(height: 27),
          buildAdoptionBanner(context),
          const SizedBox(height: 15),
        ],
      ),
    );
  }

  // =====================================================
  // TOP BAR
  // =====================================================

  Widget buildTopBar() {
    return Row(
      children: [
        RichText(
          text: const TextSpan(
            style: TextStyle(
              fontSize: 32,
              fontWeight: FontWeight.w800,
              letterSpacing: -1,
              color: ink,
            ),
            children: [
              TextSpan(text: 'ResQ'),
              TextSpan(
                text: '.',
                style: TextStyle(color: userOrange),
              ),
            ],
          ),
        ),
        const Spacer(),
        Container(
          padding: const EdgeInsets.symmetric(
            horizontal: 12,
            vertical: 10,
          ),
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(30),
            border: Border.all(color: softGrey),
          ),
          child: const Row(
            children: [
              Icon(
                Icons.location_on_outlined,
                size: 18,
                color: rust,
              ),
              SizedBox(width: 5),
              Text(
                'Kathmandu, Nepal',
                style: TextStyle(
                  color: ink,
                  fontSize: 13,
                  fontWeight: FontWeight.w600,
                ),
              ),
            ],
          ),
        ),
      ],
    );
  }

  // =====================================================
  // INTRODUCTION
  // =====================================================

  Widget buildIntroduction() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'NAMASTE',
          style: TextStyle(
            color: rust,
            fontSize: 18,
            fontWeight: FontWeight.w800,
            letterSpacing: 3,
          ),
        ),
        const SizedBox(height: 9),
        const Text(
          'Every life deserves\na chance.',
          style: TextStyle(
            color: ink,
            fontSize: 36,
            height: 1.15,
            fontWeight: FontWeight.w700,
            letterSpacing: -1,
          ),
        ),
        const SizedBox(height: 10),
        const Text(
          'Help animals in need. Be part of their rescue story.',
          style: TextStyle(
            color: muted,
            fontSize: 14,
            height: 1.5,
          ),
        ),
      ],
    );
  }

  // =====================================================
  // HERO BANNER
  // =====================================================

  Widget buildHero(BuildContext context) {
    return Container(
      height: 235,
      width: double.infinity,
      decoration: BoxDecoration(
        color: const Color(0xFF78968A),
        borderRadius: BorderRadius.circular(21),
        image: const DecorationImage(
          image: NetworkImage(
            'https://images.unsplash.com/photo-1543466835-00a7907e9de1?w=1000',
          ),
          fit: BoxFit.cover,
        ),
      ),
      child: Container(
        padding: const EdgeInsets.all(21),
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(21),
          gradient: LinearGradient(
            begin: Alignment.centerLeft,
            end: Alignment.centerRight,
            colors: [
              Colors.black.withValues(alpha: 0.72),
              Colors.black.withValues(alpha: 0.05),
            ],
          ),
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          mainAxisAlignment: MainAxisAlignment.end,
          children: [
            const Text(
              'SEE AN ANIMAL IN NEED?',
              style: TextStyle(
                color: Colors.white70,
                fontSize: 12,
                fontWeight: FontWeight.w700,
                letterSpacing: 1.5,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Your action can\nsave a life.',
              style: TextStyle(
                color: white,
                fontSize: 29,
                height: 1.15,
                fontWeight: FontWeight.w700,
              ),
            ),
            const SizedBox(height: 15),
            SizedBox(
              height: 44,
              child: ElevatedButton(
                onPressed: () {
                  openScreen(context, const ReportScreen());
                },
                style: ElevatedButton.styleFrom(
                  backgroundColor: rust,
                  foregroundColor: white,
                  elevation: 0,
                  padding: const EdgeInsets.symmetric(horizontal: 20),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(9),
                  ),
                ),
                child: const Text(
                  'Report an animal',
                  style: TextStyle(
                    fontSize: 14,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  // =====================================================
  // SECTION HEADING
  // =====================================================

  Widget buildSectionHeading(String title, String subtitle) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          title,
          style: const TextStyle(
            color: ink,
            fontSize: 23,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 6),
        Text(
          subtitle,
          style: const TextStyle(
            color: muted,
            fontSize: 13,
          ),
        ),
      ],
    );
  }

  // =====================================================
  // SERVICE GRID
  // =====================================================

  Widget buildServiceGrid(BuildContext context) {
    return Row(
      children: [
        Expanded(
          child: buildServiceCard(
            icon: Icons.medical_services_outlined,
            title: 'Veterinary',
            subtitle: 'Animal healthcare',
            iconColor: userTeal,
            tileColor: userLightTeal,
            onTap: () {
              openScreen(context, const DirectoryScreen());
            },
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: buildServiceCard(
            icon: Icons.volunteer_activism_outlined,
            title: 'Rescue',
            subtitle: 'Find rescuers',
            iconColor: rust,
            tileColor: paleRust,
            onTap: () {
              openScreen(context, const DirectoryScreen());
            },
          ),
        ),
        const SizedBox(width: 11),
        Expanded(
          child: buildServiceCard(
            icon: Icons.pets_outlined,
            title: 'Adoption',
            subtitle: 'Find a companion',
            iconColor: const Color(0xFF185B45),
            tileColor: const Color(0xFFE8F3ED),
            onTap: () {
              openScreen(context, const AdoptionScreen());
            },
          ),
        ),
      ],
    );
  }

  Widget buildServiceCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color iconColor,
    required Color tileColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: white,
      borderRadius: BorderRadius.circular(17),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(17),
        child: Container(
          constraints: const BoxConstraints(minHeight: 155),
          padding: const EdgeInsets.fromLTRB(11, 15, 9, 14),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(17),
            border: Border.all(color: softGrey),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 51,
                width: 51,
                decoration: BoxDecoration(
                  color: tileColor,
                  borderRadius: BorderRadius.circular(15),
                ),
                child: Icon(
                  icon,
                  color: iconColor,
                  size: 27,
                ),
              ),
              const SizedBox(height: 15),
              Text(
                title,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                subtitle,
                maxLines: 2,
                style: const TextStyle(
                  color: muted,
                  fontSize: 11,
                  height: 1.35,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // QUICK ACTIONS
  // =====================================================

  Widget buildQuickActions(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const Text(
          'Quick actions',
          style: TextStyle(
            color: ink,
            fontSize: 23,
            fontWeight: FontWeight.w700,
            letterSpacing: -0.4,
          ),
        ),
        const SizedBox(height: 15),
        Row(
          children: [
            Expanded(
              child: buildActionCard(
                icon: Icons.add_a_photo_outlined,
                title: 'Report an animal',
                subtitle: 'Submit a rescue request',
                color: rust,
                tileColor: paleRust,
                onTap: () {
                  openScreen(context, const ReportScreen());
                },
              ),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: buildActionCard(
                icon: Icons.assignment_outlined,
                title: 'My reports',
                subtitle: 'Track your submissions',
                color: userTeal,
                tileColor: userLightTeal,
                onTap: () {
                  openScreen(context, const MyReportsScreen());
                },
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget buildActionCard({
    required IconData icon,
    required String title,
    required String subtitle,
    required Color color,
    required Color tileColor,
    required VoidCallback onTap,
  }) {
    return Material(
      color: white,
      borderRadius: BorderRadius.circular(16),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(16),
        child: Container(
          constraints: const BoxConstraints(minHeight: 140),
          padding: const EdgeInsets.all(15),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(16),
            border: Border.all(color: softGrey),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                height: 45,
                width: 45,
                decoration: BoxDecoration(
                  color: tileColor,
                  borderRadius: BorderRadius.circular(13),
                ),
                child: Icon(
                  icon,
                  color: color,
                  size: 24,
                ),
              ),
              const SizedBox(height: 13),
              Text(
                title,
                style: const TextStyle(
                  color: ink,
                  fontSize: 14,
                  fontWeight: FontWeight.w700,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                subtitle,
                style: const TextStyle(
                  color: muted,
                  fontSize: 12,
                  height: 1.4,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =====================================================
  // RECENT REPORTS
  // =====================================================

  Widget buildRecentReports(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          children: [
            const Expanded(
              child: Text(
                'Recent reports',
                style: TextStyle(
                  color: ink,
                  fontSize: 23,
                  fontWeight: FontWeight.w700,
                  letterSpacing: -0.4,
                ),
              ),
            ),
            TextButton(
              onPressed: () {
                openScreen(context, const MyReportsScreen());
              },
              child: const Text(
                'View all',
                style: TextStyle(
                  color: rust,
                  fontSize: 13,
                  fontWeight: FontWeight.w700,
                ),
              ),
            ),
          ],
        ),
        const SizedBox(height: 4),
        const Text(
          'Keep track of the animals you have reported.',
          style: TextStyle(
            color: muted,
            fontSize: 13,
          ),
        ),
        const SizedBox(height: 15),
        if (user == null)
          buildEmptyReports()
        else
          StreamBuilder<QuerySnapshot>(
            stream: FirebaseFirestore.instance
                .collection('animal_reports')
                .where('userId', isEqualTo: user.uid)
                .snapshots(),
            builder: (context, snapshot) {
              if (snapshot.connectionState == ConnectionState.waiting) {
                return const Center(
                  child: Padding(
                    padding: EdgeInsets.all(20),
                    child: CircularProgressIndicator(
                      color: rust,
                      strokeWidth: 2,
                    ),
                  ),
                );
              }

              if (snapshot.hasError) {
                return buildEmptyReports(
                  message: 'Unable to load your reports.',
                );
              }

              final reports = snapshot.data?.docs ?? [];

              reports.sort((a, b) {
                final aData = a.data() as Map<String, dynamic>;
                final bData = b.data() as Map<String, dynamic>;

                final aTime = aData['createdAt'] as Timestamp?;
                final bTime = bData['createdAt'] as Timestamp?;

                return (bTime?.millisecondsSinceEpoch ?? 0)
                    .compareTo(aTime?.millisecondsSinceEpoch ?? 0);
              });

              if (reports.isEmpty) {
                return buildEmptyReports();
              }

              return Column(
                children: reports.take(3).map((doc) {
                  final data = doc.data() as Map<String, dynamic>;
                  return buildReportCard(data);
                }).toList(),
              );
            },
          ),
      ],
    );
  }

  // =====================================================
  // EMPTY REPORTS
  // =====================================================

  Widget buildEmptyReports({String? message}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.symmetric(
        horizontal: 18,
        vertical: 22,
      ),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: softGrey),
      ),
      child: Row(
        children: [
          Container(
            height: 53,
            width: 53,
            decoration: BoxDecoration(
              color: paleRust,
              borderRadius: BorderRadius.circular(14),
            ),
            child: const Icon(
              Icons.pets_outlined,
              color: rust,
              size: 28,
            ),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  message ?? 'No reports yet',
                  style: const TextStyle(
                    color: ink,
                    fontSize: 14,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                const Text(
                  'Your submitted animal reports will appear here.',
                  style: TextStyle(
                    color: muted,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // REPORT CARD
  // =====================================================

  Widget buildReportCard(Map<String, dynamic> data) {
    final animal = data['animalType']?.toString() ?? 'Animal';
    final location =
        data['location']?.toString() ?? 'Location unavailable';
    final status = data['status']?.toString() ?? 'Reported';
    final photoUrl = data['photoUrl']?.toString() ?? '';

    return Container(
      margin: const EdgeInsets.only(bottom: 11),
      padding: const EdgeInsets.all(13),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: softGrey),
      ),
      child: Row(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(11),
            child: photoUrl.isNotEmpty
                ? Image.network(
              photoUrl,
              height: 72,
              width: 72,
              fit: BoxFit.cover,
              errorBuilder: (_, __, ___) {
                return buildReportPlaceholder();
              },
            )
                : buildReportPlaceholder(),
          ),
          const SizedBox(width: 14),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  animal,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
                const SizedBox(height: 6),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      size: 16,
                      color: muted,
                    ),
                    const SizedBox(width: 4),
                    Expanded(
                      child: Text(
                        location,
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                        style: const TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Container(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 10,
                    vertical: 5,
                  ),
                  decoration: BoxDecoration(
                    color: paleRust,
                    borderRadius: BorderRadius.circular(20),
                  ),
                  child: Text(
                    status,
                    style: const TextStyle(
                      color: rust,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // REPORT PLACEHOLDER
  // =====================================================

  Widget buildReportPlaceholder() {
    return Container(
      height: 72,
      width: 72,
      color: paleRust,
      child: const Icon(
        Icons.pets_outlined,
        color: rust,
        size: 30,
      ),
    );
  }

  // =====================================================
  // ADOPTION BANNER
  // =====================================================

  Widget buildAdoptionBanner(BuildContext context) {
    return InkWell(
      onTap: () {
        openScreen(context, const AdoptionScreen());
      },
      borderRadius: BorderRadius.circular(18),
      child: Container(
        padding: const EdgeInsets.all(19),
        decoration: BoxDecoration(
          color: const Color(0xFFE8F3ED),
          borderRadius: BorderRadius.circular(18),
          border: Border.all(color: softGrey),
        ),
        child: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  const Text(
                    'A HOME FOR EVERY PAW',
                    style: TextStyle(
                      color: rust,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 9),
                  const Text(
                    'Meet your new\nbest friend.',
                    style: TextStyle(
                      color: ink,
                      fontSize: 25,
                      height: 1.2,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                  const SizedBox(height: 10),
                  const Text(
                    'Explore animals waiting for a loving home.',
                    style: TextStyle(
                      color: muted,
                      fontSize: 13,
                      height: 1.4,
                    ),
                  ),
                  const SizedBox(height: 14),
                  const Row(
                    children: [
                      Text(
                        'Explore adoption',
                        style: TextStyle(
                          color: rust,
                          fontSize: 13,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                      SizedBox(width: 7),
                      Icon(
                        Icons.arrow_forward,
                        color: rust,
                        size: 17,
                      ),
                    ],
                  ),
                ],
              ),
            ),
            const SizedBox(width: 10),
            Container(
              height: 95,
              width: 95,
              decoration: BoxDecoration(
                color: white.withValues(alpha: 0.8),
                borderRadius: BorderRadius.circular(18),
              ),
              child: const Icon(
                Icons.pets_rounded,
                color: rust,
                size: 49,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
