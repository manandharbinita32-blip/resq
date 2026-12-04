
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

import 'manage_reports.dart';
import 'rescuer_management.dart';
import 'animal_reporting_form.dart';
import 'rescue_analytics.dart';
import 'adoption_management.dart';

// =======================================================
// RESQ THEME
// =======================================================

const Color primaryGreen = Color(0xFF397D83);
const Color darkGreen = Color(0xFF243B53);
const Color lightGreen = Color(0xFFE8F1F1);
const Color backgroundColor = Color(0xFFF4F6F8);
const Color textColor = Color(0xFF243447);
const Color accentOrange = Color(0xFFD5A06A);
const Color coralRed = Color(0xFFD46A6A);
const Color softYellow = Color(0xFFF5EEE5);
const Color softBlue = Color(0xFFE8EFF7);
const Color cardColor = Colors.white;
const Color secondaryText = Color(0xFF7B8794);
const Color borderColor = Color(0xFFE5E9ED);

// =======================================================
// ADMIN DASHBOARD
// =======================================================

class AdminDashboard extends StatefulWidget {
  const AdminDashboard({super.key});

  @override
  State<AdminDashboard> createState() => _AdminDashboardState();
}

class _AdminDashboardState extends State<AdminDashboard> {
  int selectedIndex = 0;

  final List<Map<String, dynamic>> statistics = [
    {
      'title': 'Total Reports',
      'icon': Icons.assignment_outlined,
      'color': primaryGreen,
      'background': lightGreen,
    },
    {
      'title': 'Pending Review',
      'icon': Icons.pending_actions_outlined,
      'color': accentOrange,
      'background': softYellow,
    },
    {
      'title': 'Active Rescues',
      'icon': Icons.pets_outlined,
      'color': coralRed,
      'background': Color(0xFFF8EAEA),
    },
    {
      'title': 'Rescued Animals',
      'icon': Icons.favorite_outline,
      'color': primaryGreen,
      'background': lightGreen,
    },
    {
      'title': 'Adoption Listings',
      'icon': Icons.home_outlined,
      'color': Color(0xFF55769A),
      'background': softBlue,
    },
    {
      'title': 'Active Rescuers',
      'icon': Icons.volunteer_activism_outlined,
      'color': Color(0xFFB17D56),
      'background': softYellow,
    },
  ];

  // =====================================================
  // NAVIGATION
  // =====================================================

  void _openManageReports() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const ManageReports(),
      ),
    );
  }

  void _openRescuerManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const RescuerManagement(),
      ),
    );
  }

  void _openAnimalReportingForm() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AnimalReportingForm(),
      ),
    );
  }

  void _openAdoptionManagement() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => const AdoptionManagement(),
      ),
    );
  }

  void _openAdminProfile() {
    Navigator.push(
      context,
      MaterialPageRoute(
        builder: (_) => AdminProfilePage(
          onLogout: _logoutAdmin,
        ),
      ),
    );
  }

  // =====================================================
  // LOGOUT
  // =====================================================

  Future<void> _logoutAdmin() async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(18),
          ),
          title: const Text(
            'Logout',
            style: TextStyle(
              color: darkGreen,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to logout from your admin account?',
          ),
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: secondaryText),
              ),
            ),
            ElevatedButton(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              style: ElevatedButton.styleFrom(
                backgroundColor: coralRed,
                foregroundColor: Colors.white,
              ),
              child: const Text('Logout'),
            ),
          ],
        );
      },
    );

    if (confirm != true) return;

    await FirebaseAuth.instance.signOut();

    if (!mounted) return;

    Navigator.of(context).popUntil(
          (route) => route.isFirst,
    );
  }

  // =====================================================
  // MESSAGE
  // =====================================================

  void _showMessage(String message) {
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        behavior: SnackBarBehavior.floating,
        backgroundColor: darkGreen,
      ),
    );
  }

  // =====================================================
  // REPORT IMAGE
  // =====================================================

  Widget _reportImage(
      Map<String, dynamic> report, {
        required double height,
        required double width,
      }) {
    final imageBase64 = report['imageBase64'];
    final photoUrl = report['photoUrl'];

    if (imageBase64 != null &&
        imageBase64.toString().isNotEmpty) {
      try {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            base64Decode(imageBase64.toString()),
            height: height,
            width: width,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) {
              return _imagePlaceholder(height, width);
            },
          ),
        );
      } catch (_) {
        return _imagePlaceholder(height, width);
      }
    }

    if (photoUrl != null &&
        photoUrl.toString().isNotEmpty) {
      return ClipRRect(
        borderRadius: BorderRadius.circular(12),
        child: Image.network(
          photoUrl.toString(),
          height: height,
          width: width,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) {
            return _imagePlaceholder(height, width);
          },
        ),
      );
    }

    return _imagePlaceholder(height, width);
  }

  Widget _imagePlaceholder(double height, double width) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: lightGreen,
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.pets,
        size: 40,
        color: primaryGreen,
      ),
    );
  }

  // =====================================================
  // TIME FORMAT
  // =====================================================

  String _formatReportTime(dynamic createdAt) {
    DateTime? date;

    if (createdAt is Timestamp) {
      date = createdAt.toDate();
    } else if (createdAt is DateTime) {
      date = createdAt;
    }

    if (date == null) return 'Time unavailable';

    final difference = DateTime.now().difference(date);

    if (difference.isNegative ||
        difference.inMinutes < 1) {
      return 'Just now';
    }

    if (difference.inMinutes < 60) {
      return '${difference.inMinutes} minutes ago';
    }

    if (difference.inHours < 24) {
      return '${difference.inHours} hours ago';
    }

    return '${difference.inDays} days ago';
  }

  // =====================================================
  // REPORT DETAILS
  // =====================================================

  void _showReportDetails(Map<String, dynamic> report) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          padding: const EdgeInsets.all(22),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Center(
                  child: Container(
                    width: 42,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade300,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),

                _reportImage(
                  report,
                  height: 190,
                  width: double.infinity,
                ),

                const SizedBox(height: 18),

                Text(
                  (report['animalType'] ?? 'Animal Report')
                      .toString(),
                  style: const TextStyle(
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                    color: textColor,
                  ),
                ),

                const SizedBox(height: 12),

                _detailRow(
                  Icons.tag,
                  'Report ID: ${report['id'] ?? 'N/A'}',
                ),

                _detailRow(
                  Icons.location_on_outlined,
                  (report['location'] ??
                      'Location not provided')
                      .toString(),
                ),

                _detailRow(
                  Icons.access_time,
                  _formatReportTime(report['createdAt']),
                ),

                _detailRow(
                  Icons.info_outline,
                  'Condition: ${report['condition'] ?? 'Not specified'}',
                ),

                _detailRow(
                  Icons.flag_outlined,
                  'Status: ${report['status'] ?? 'Reported'}',
                ),

                if ((report['rescuerName'] ?? '')
                    .toString()
                    .isNotEmpty)
                  _detailRow(
                    Icons.volunteer_activism_outlined,
                    'Assigned Rescuer: ${report['rescuerName']}',
                  ),

                if ((report['description'] ?? '')
                    .toString()
                    .isNotEmpty)
                  _detailRow(
                    Icons.description_outlined,
                    report['description'].toString(),
                  ),

                const SizedBox(height: 22),

                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _openManageReports();
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: primaryGreen,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(
                        vertical: 14,
                      ),
                    ),
                    child: const Text('Manage This Report'),
                  ),
                ),

                const SizedBox(height: 12),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 10),
      child: Row(
        children: [
          Icon(
            icon,
            size: 19,
            color: primaryGreen,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Text(
              value,
              style: const TextStyle(
                color: secondaryText,
                fontSize: 14,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // MAIN DASHBOARD
  // =====================================================

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: backgroundColor,
      body: SafeArea(
        child: CustomScrollView(
          slivers: [
            SliverToBoxAdapter(
              child: _buildHeader(),
            ),
            SliverToBoxAdapter(
              child: _buildWelcome(),
            ),
            SliverToBoxAdapter(
              child: _buildQuickActions(),
            ),
            SliverToBoxAdapter(
              child: _buildStatistics(),
            ),
            const SliverToBoxAdapter(
              child: RescueAnalytics(),
            ),
            SliverToBoxAdapter(
              child: _buildSectionHeader(
                'Recent Reports',
                _openManageReports,
              ),
            ),
            SliverToBoxAdapter(
              child: _buildReports(),
            ),
            SliverToBoxAdapter(
              child: _buildSectionHeader(
                'Active Rescues',
                _openManageReports,
              ),
            ),
            SliverToBoxAdapter(
              child: _buildActiveRescues(),
            ),
            const SliverToBoxAdapter(
              child: SizedBox(height: 25),
            ),
          ],
        ),
      ),
      bottomNavigationBar: _buildBottomNavigation(),
    );
  }

  // =====================================================
  // HEADER
  // =====================================================

  Widget _buildHeader() {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 20,
        vertical: 17,
      ),
      decoration: const BoxDecoration(
        gradient: LinearGradient(
          colors: [
            darkGreen,
            primaryGreen,
          ],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.vertical(
          bottom: Radius.circular(24),
        ),
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: Colors.white.withValues(alpha: 0.15),
              borderRadius: BorderRadius.circular(13),
            ),
            child: const Icon(
              Icons.pets,
              color: Colors.white,
              size: 27,
            ),
          ),

          const SizedBox(width: 12),

          const Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  'ResQ Admin',
                  style: TextStyle(
                    color: Colors.white,
                    fontSize: 20,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                Text(
                  'Animal Rescue Management',
                  style: TextStyle(
                    color: Color(0xFFD9E5E8),
                    fontSize: 11,
                  ),
                ),
              ],
            ),
          ),

          IconButton(
            onPressed: () {
              _showMessage('No new notifications.');
            },
            icon: const Icon(
              Icons.notifications_none_rounded,
              color: Colors.white,
              size: 25,
            ),
          ),

          IconButton(
            onPressed: _logoutAdmin,
            tooltip: 'Logout',
            icon: const Icon(
              Icons.logout_rounded,
              color: Colors.white,
              size: 23,
            ),
          ),

          GestureDetector(
            onTap: _openAdminProfile,
            child: const CircleAvatar(
              radius: 19,
              backgroundColor: Colors.white,
              child: Icon(
                Icons.person,
                color: darkGreen,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // WELCOME
  // =====================================================

  Widget _buildWelcome() {
    return const Padding(
      padding: EdgeInsets.fromLTRB(20, 23, 20, 12),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Namaste, Binita!',
            style: TextStyle(
              fontSize: 25,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          SizedBox(height: 6),
          Text(
            'Let’s make a difference for animals today.',
            style: TextStyle(
              color: secondaryText,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // QUICK ACTIONS
  // =====================================================

  Widget _buildQuickActions() {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 10, 20, 20),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: _actionButton(
                  'Review Reports',
                  Icons.fact_check_outlined,
                  primaryGreen,
                  _openManageReports,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: _actionButton(
                  'Manage Rescuers',
                  Icons.groups_outlined,
                  darkGreen,
                  _openRescuerManagement,
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          SizedBox(
            width: double.infinity,
            height: 48,
            child: ElevatedButton.icon(
              onPressed: _openAnimalReportingForm,
              icon: const Icon(Icons.add_a_photo_outlined),
              label: const Text(
                'Report an Animal',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 14,
                ),
              ),
              style: ElevatedButton.styleFrom(
                backgroundColor: primaryGreen,
                foregroundColor: Colors.white,
                elevation: 1,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(12),
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _actionButton(
      String title,
      IconData icon,
      Color color,
      VoidCallback onTap,
      ) {
    return ElevatedButton.icon(
      onPressed: onTap,
      icon: Icon(icon, size: 18),
      label: Text(
        title,
        style: const TextStyle(
          fontSize: 12,
          fontWeight: FontWeight.w600,
        ),
      ),
      style: ElevatedButton.styleFrom(
        backgroundColor: color,
        foregroundColor: Colors.white,
        elevation: 2,
        padding: const EdgeInsets.symmetric(
          vertical: 14,
          horizontal: 8,
        ),
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
      ),
    );
  }

  // =====================================================
  // LIVE FIRESTORE STATISTICS
  // =====================================================

  Widget _buildStatistics() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('animal_reports')
          .snapshots(),
      builder: (context, reportSnapshot) {
        if (reportSnapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Text('Unable to load report statistics.'),
          );
        }

        if (!reportSnapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(30),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final reportDocs = reportSnapshot.data!.docs;

        int pendingReports = 0;
        int activeRescuesCount = 0;
        int rescuedAnimals = 0;

        for (final doc in reportDocs) {
          final status = (doc.data()['status'] ?? '')
              .toString()
              .trim()
              .toLowerCase();

          if (status == 'reported') {
            pendingReports++;
          }

          if (status == 'assigned' ||
              status == 'on the way' ||
              status == 'treatment') {
            activeRescuesCount++;
          }

          if (status == 'rescued' ||
              status == 'recovered') {
            rescuedAnimals++;
          }
        }

        return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('rescuers')
              .snapshots(),
          builder: (context, rescuerSnapshot) {
            if (rescuerSnapshot.hasError) {
              return const Padding(
                padding: EdgeInsets.all(20),
                child: Text('Unable to load rescuer statistics.'),
              );
            }

            if (!rescuerSnapshot.hasData) {
              return const Padding(
                padding: EdgeInsets.all(30),
                child: Center(
                  child: CircularProgressIndicator(),
                ),
              );
            }

            final activeRescuers =
                rescuerSnapshot.data!.docs.where((doc) {
                  return doc.data()['active'] == true;
                }).length;

            return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
              stream: FirebaseFirestore.instance
                  .collection('adoption_listings')
                  .snapshots(),
              builder: (context, adoptionSnapshot) {
                if (adoptionSnapshot.hasError) {
                  return const Padding(
                    padding: EdgeInsets.all(20),
                    child: Text('Unable to load adoption statistics.'),
                  );
                }

                if (!adoptionSnapshot.hasData) {
                  return const Padding(
                    padding: EdgeInsets.all(30),
                    child: Center(
                      child: CircularProgressIndicator(),
                    ),
                  );
                }

                final values = [
                  reportDocs.length,
                  pendingReports,
                  activeRescuesCount,
                  rescuedAnimals,
                  adoptionSnapshot.data!.docs.length,
                  activeRescuers,
                ];

                return Padding(
                  padding: const EdgeInsets.symmetric(
                    horizontal: 20,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Dashboard Overview',
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                          color: textColor,
                        ),
                      ),

                      const SizedBox(height: 14),

                      GridView.builder(
                        shrinkWrap: true,
                        physics:
                        const NeverScrollableScrollPhysics(),
                        itemCount: statistics.length,
                        gridDelegate:
                        const SliverGridDelegateWithFixedCrossAxisCount(
                          crossAxisCount: 2,
                          crossAxisSpacing: 13,
                          mainAxisSpacing: 13,
                          childAspectRatio: 1.35,
                        ),
                        itemBuilder: (context, index) {
                          final item = statistics[index];

                          return Container(
                            padding: const EdgeInsets.all(12),
                            decoration: BoxDecoration(
                              color: cardColor,
                              borderRadius:
                              BorderRadius.circular(16),
                              border: Border.all(
                                color: borderColor,
                              ),
                              boxShadow: [
                                BoxShadow(
                                  color: darkGreen.withValues(
                                    alpha: 0.045,
                                  ),
                                  blurRadius: 10,
                                  offset: const Offset(0, 4),
                                ),
                              ],
                            ),
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Row(
                                  mainAxisAlignment:
                                  MainAxisAlignment.spaceBetween,
                                  children: [
                                    Container(
                                      padding:
                                      const EdgeInsets.all(7),
                                      decoration: BoxDecoration(
                                        color: item['background']
                                        as Color,
                                        borderRadius:
                                        BorderRadius.circular(10),
                                      ),
                                      child: Icon(
                                        item['icon'] as IconData,
                                        color:
                                        item['color'] as Color,
                                        size: 19,
                                      ),
                                    ),
                                    Icon(
                                      Icons.trending_up,
                                      color:
                                      item['color'] as Color,
                                      size: 18,
                                    ),
                                  ],
                                ),

                                const SizedBox(height: 5),

                                Text(
                                  values[index].toString(),
                                  style: const TextStyle(
                                    fontSize: 22,
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                  ),
                                ),

                                const SizedBox(height: 2),

                                Text(
                                  item['title'] as String,
                                  maxLines: 1,
                                  overflow: TextOverflow.ellipsis,
                                  style: const TextStyle(
                                    fontSize: 11,
                                    color: secondaryText,
                                  ),
                                ),
                              ],
                            ),
                          );
                        },
                      ),
                    ],
                  ),
                );
              },
            );
          },
        );
      },
    );
  }

  // =====================================================
  // SECTION HEADER
  // =====================================================

  Widget _buildSectionHeader(
      String title,
      VoidCallback onTap,
      ) {
    return Padding(
      padding: const EdgeInsets.fromLTRB(20, 25, 20, 13),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: textColor,
            ),
          ),
          TextButton(
            onPressed: onTap,
            child: const Text(
              'View All',
              style: TextStyle(
                color: primaryGreen,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // RECENT REPORTS
  // =====================================================

  Widget _buildReports() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('animal_reports')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Text('Unable to load recent reports.'),
          );
        }

        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final reportDocs = snapshot.data!.docs.toList();

        reportDocs.sort((a, b) {
          final aTime = a.data()['createdAt'];
          final bTime = b.data()['createdAt'];

          final aDate =
          aTime is Timestamp ? aTime.toDate() : DateTime(2000);

          final bDate =
          bTime is Timestamp ? bTime.toDate() : DateTime(2000);

          return bDate.compareTo(aDate);
        });

        final recentReports = reportDocs.take(3).toList();

        if (recentReports.isEmpty) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: Text(
                'No animal reports available yet.',
                style: TextStyle(color: secondaryText),
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: recentReports.map((doc) {
              final report =
              Map<String, dynamic>.from(doc.data());

              report['id'] = doc.id;

              final status =
              (report['status'] ?? 'Reported').toString();

              return Container(
                margin: const EdgeInsets.only(bottom: 13),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _showReportDetails(report),
                  child: Padding(
                    padding: const EdgeInsets.all(12),
                    child: Row(
                      children: [
                        _reportImage(
                          report,
                          height: 82,
                          width: 82,
                        ),

                        const SizedBox(width: 13),

                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                (report['animalType'] ??
                                    'Animal Report')
                                    .toString(),
                                style: const TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 14,
                                  color: textColor,
                                ),
                              ),

                              const SizedBox(height: 5),

                              Text(
                                (report['location'] ??
                                    'Location not provided')
                                    .toString(),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                                style: const TextStyle(
                                  fontSize: 11,
                                  color: secondaryText,
                                ),
                              ),

                              const SizedBox(height: 7),

                              Row(
                                children: [
                                  Flexible(
                                    child: Container(
                                      padding:
                                      const EdgeInsets.symmetric(
                                        horizontal: 9,
                                        vertical: 4,
                                      ),
                                      decoration: BoxDecoration(
                                        color: softYellow,
                                        borderRadius:
                                        BorderRadius.circular(20),
                                      ),
                                      child: Text(
                                        status,
                                        style: const TextStyle(
                                          color: Color(0xFF9A7049),
                                          fontSize: 10,
                                          fontWeight:
                                          FontWeight.bold,
                                        ),
                                      ),
                                    ),
                                  ),

                                  const SizedBox(width: 8),

                                  Expanded(
                                    child: Text(
                                      _formatReportTime(
                                        report['createdAt'],
                                      ),
                                      style: const TextStyle(
                                        fontSize: 10,
                                        color: secondaryText,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),

                        const Icon(
                          Icons.arrow_forward_ios,
                          size: 15,
                          color: primaryGreen,
                        ),
                      ],
                    ),
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // =====================================================
  // ACTIVE RESCUES
  // =====================================================

  Widget _buildActiveRescues() {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: FirebaseFirestore.instance
          .collection('animal_reports')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Text('Unable to load active rescues.'),
          );
        }

        if (!snapshot.hasData) {
          return const Padding(
            padding: EdgeInsets.all(20),
            child: Center(
              child: CircularProgressIndicator(),
            ),
          );
        }

        final activeReports = snapshot.data!.docs.where((doc) {
          final status = (doc.data()['status'] ?? '')
              .toString()
              .trim()
              .toLowerCase();

          return status == 'assigned' ||
              status == 'on the way' ||
              status == 'treatment';
        }).toList();

        activeReports.sort((a, b) {
          final aTime = a.data()['updatedAt'];
          final bTime = b.data()['updatedAt'];

          final aDate =
          aTime is Timestamp ? aTime.toDate() : DateTime(2000);

          final bDate =
          bTime is Timestamp ? bTime.toDate() : DateTime(2000);

          return bDate.compareTo(aDate);
        });

        if (activeReports.isEmpty) {
          return Padding(
            padding: const EdgeInsets.symmetric(
              horizontal: 20,
              vertical: 15,
            ),
            child: Container(
              width: double.infinity,
              padding: const EdgeInsets.all(22),
              decoration: BoxDecoration(
                color: cardColor,
                borderRadius: BorderRadius.circular(16),
                border: Border.all(color: borderColor),
              ),
              child: const Column(
                children: [
                  Icon(
                    Icons.pets_outlined,
                    size: 35,
                    color: secondaryText,
                  ),
                  SizedBox(height: 10),
                  Text(
                    'No active rescues right now.',
                    style: TextStyle(
                      color: secondaryText,
                      fontSize: 13,
                    ),
                  ),
                ],
              ),
            ),
          );
        }

        return Padding(
          padding: const EdgeInsets.symmetric(horizontal: 20),
          child: Column(
            children: activeReports.map((doc) {
              final report =
              Map<String, dynamic>.from(doc.data());

              report['id'] = doc.id;

              final animal =
              (report['animalType'] ?? 'Animal Report')
                  .toString();

              final rescuer =
              (report['rescuerName'] ?? 'Not assigned')
                  .toString();

              final location =
              (report['location'] ?? 'Location not provided')
                  .toString();

              final status =
              (report['status'] ?? 'Assigned').toString();

              return Container(
                margin: const EdgeInsets.only(bottom: 13),
                padding: const EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: cardColor,
                  borderRadius: BorderRadius.circular(16),
                  border: Border.all(color: borderColor),
                  boxShadow: [
                    BoxShadow(
                      color: darkGreen.withValues(alpha: 0.035),
                      blurRadius: 8,
                      offset: const Offset(0, 3),
                    ),
                  ],
                ),
                child: InkWell(
                  borderRadius: BorderRadius.circular(16),
                  onTap: () => _showReportDetails(report),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        children: [
                          Container(
                            padding: const EdgeInsets.all(11),
                            decoration: BoxDecoration(
                              color: lightGreen,
                              borderRadius:
                              BorderRadius.circular(12),
                            ),
                            child: const Icon(
                              Icons.pets,
                              color: primaryGreen,
                              size: 24,
                            ),
                          ),

                          const SizedBox(width: 12),

                          Expanded(
                            child: Column(
                              crossAxisAlignment:
                              CrossAxisAlignment.start,
                              children: [
                                Text(
                                  animal,
                                  style: const TextStyle(
                                    fontWeight: FontWeight.bold,
                                    color: textColor,
                                    fontSize: 14,
                                  ),
                                ),
                                const SizedBox(height: 5),
                                Text(
                                  'Rescuer: $rescuer',
                                  style: const TextStyle(
                                    color: secondaryText,
                                    fontSize: 12,
                                  ),
                                ),
                              ],
                            ),
                          ),

                          const Icon(
                            Icons.arrow_forward_ios,
                            size: 15,
                            color: primaryGreen,
                          ),
                        ],
                      ),

                      const Divider(
                        height: 25,
                        color: borderColor,
                      ),

                      Row(
                        children: [
                          const Icon(
                            Icons.location_on_outlined,
                            size: 17,
                            color: primaryGreen,
                          ),
                          const SizedBox(width: 6),
                          Expanded(
                            child: Text(
                              location,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                fontSize: 12,
                                color: textColor,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 12),

                      Row(
                        children: [
                          const Icon(
                            Icons.flag_outlined,
                            size: 17,
                            color: primaryGreen,
                          ),
                          const SizedBox(width: 6),
                          const Text(
                            'Status:',
                            style: TextStyle(
                              fontSize: 12,
                              color: secondaryText,
                            ),
                          ),
                          const SizedBox(width: 8),
                          Container(
                            padding: const EdgeInsets.symmetric(
                              horizontal: 10,
                              vertical: 6,
                            ),
                            decoration: BoxDecoration(
                              color: softBlue,
                              borderRadius:
                              BorderRadius.circular(20),
                            ),
                            child: Text(
                              status,
                              style: const TextStyle(
                                color: Color(0xFF55769A),
                                fontWeight: FontWeight.bold,
                                fontSize: 10,
                              ),
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 8),

                      Align(
                        alignment: Alignment.centerRight,
                        child: Text(
                          'Tap to view report details',
                          style: TextStyle(
                            fontSize: 10,
                            color: primaryGreen.withValues(
                              alpha: 0.85,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        );
      },
    );
  }

  // =====================================================
  // BOTTOM NAVIGATION
  // =====================================================

  Widget _buildBottomNavigation() {
    final items = [
      {
        'icon': Icons.dashboard_rounded,
        'label': 'Home',
      },
      {
        'icon': Icons.assignment_outlined,
        'label': 'Reports',
      },
      {
        'icon': Icons.groups_outlined,
        'label': 'Rescuers',
      },
      {
        'icon': Icons.favorite_outline,
        'label': 'Adoption',
      },
      {
        'icon': Icons.person_outline,
        'label': 'Profile',
      },
    ];

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        boxShadow: [
          BoxShadow(
            color: darkGreen.withValues(alpha: 0.07),
            blurRadius: 14,
            offset: const Offset(0, -4),
          ),
        ],
        border: const Border(
          top: BorderSide(
            color: borderColor,
            width: 0.7,
          ),
        ),
      ),
      child: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(
            horizontal: 8,
            vertical: 8,
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: List.generate(items.length, (index) {
              final isSelected = selectedIndex == index;

              return GestureDetector(
                onTap: () {
                  if (index == 1) {
                    _openManageReports();
                    return;
                  }

                  if (index == 2) {
                    _openRescuerManagement();
                    return;
                  }

                  if (index == 3) {
                    _openAdoptionManagement();
                    return;
                  }

                  if (index == 4) {
                    _openAdminProfile();
                    return;
                  }

                  setState(() {
                    selectedIndex = 0;
                  });
                },
                child: AnimatedContainer(
                  duration: const Duration(milliseconds: 200),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 12,
                    vertical: 8,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected
                        ? lightGreen
                        : Colors.transparent,
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        items[index]['icon'] as IconData,
                        color: isSelected
                            ? primaryGreen
                            : secondaryText,
                        size: 23,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        items[index]['label'] as String,
                        style: TextStyle(
                          fontSize: 10,
                          fontWeight: isSelected
                              ? FontWeight.bold
                              : FontWeight.normal,
                          color: isSelected
                              ? primaryGreen
                              : secondaryText,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
        ),
      ),
    );
  }
}

// =======================================================
// PROFESSIONAL ADMIN PROFILE PAGE
// =======================================================

class AdminProfilePage extends StatelessWidget {
  final Future<void> Function() onLogout;

  const AdminProfilePage({
    super.key,
    required this.onLogout,
  });

  static const Color navy = Color(0xFF243B53);
  static const Color teal = Color(0xFF397D83);
  static const Color pageBackground = Color(0xFFF4F6F8);
  static const Color paleTeal = Color(0xFFE8F1F1);
  static const Color textDark = Color(0xFF243447);
  static const Color textMuted = Color(0xFF7B8794);
  static const Color border = Color(0xFFE5E9ED);
  static const Color danger = Color(0xFFD46A6A);

  // =====================================================
  // LOGOUT CONFIRMATION
  // =====================================================

  Future<void> _confirmLogout(BuildContext context) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(20),
          ),
          icon: const Icon(
            Icons.logout_rounded,
            color: danger,
            size: 35,
          ),
          title: const Text(
            'Confirm Logout',
            style: TextStyle(
              color: navy,
              fontWeight: FontWeight.bold,
            ),
          ),
          content: const Text(
            'Are you sure you want to logout from your administrator account?',
            textAlign: TextAlign.center,
            style: TextStyle(
              color: textMuted,
              height: 1.5,
            ),
          ),
          actionsAlignment: MainAxisAlignment.center,
          actions: [
            TextButton(
              onPressed: () {
                Navigator.pop(dialogContext, false);
              },
              child: const Text(
                'Cancel',
                style: TextStyle(color: textMuted),
              ),
            ),
            ElevatedButton.icon(
              onPressed: () {
                Navigator.pop(dialogContext, true);
              },
              icon: const Icon(
                Icons.logout_rounded,
                size: 17,
              ),
              label: const Text('Logout'),
              style: ElevatedButton.styleFrom(
                backgroundColor: danger,
                foregroundColor: Colors.white,
                elevation: 0,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(11),
                ),
              ),
            ),
          ],
        );
      },
    );

    if (confirm == true) {
      await onLogout();
    }
  }

  // =====================================================
  // SECTION TITLE
  // =====================================================

  Widget _sectionTitle(String title, String subtitle) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            title,
            style: const TextStyle(
              fontSize: 18,
              fontWeight: FontWeight.bold,
              color: navy,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            subtitle,
            style: const TextStyle(
              fontSize: 12,
              color: textMuted,
            ),
          ),
        ],
      ),
    );
  }

  // =====================================================
  // INFORMATION CARD
  // =====================================================

  Widget _informationCard({
    required IconData icon,
    required String title,
    required String value,
    Widget? trailing,
  }) {
    return Container(
      margin: const EdgeInsets.only(bottom: 12),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: navy.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Row(
        children: [
          Container(
            height: 46,
            width: 46,
            decoration: BoxDecoration(
              color: paleTeal,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Icon(
              icon,
              color: teal,
              size: 22,
            ),
          ),

          const SizedBox(width: 13),

          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    fontSize: 11,
                    color: textMuted,
                    fontWeight: FontWeight.w500,
                  ),
                ),
                const SizedBox(height: 5),
                SelectableText(
                  value,
                  style: const TextStyle(
                    fontSize: 13,
                    color: textDark,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),

          if (trailing != null) trailing,
        ],
      ),
    );
  }

  // =====================================================
  // PROFILE UI
  // =====================================================

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    final email = user?.email ?? 'Not available';
    final uid = user?.uid ?? 'Not available';

    final initial = email.isNotEmpty
        ? email[0].toUpperCase()
        : 'A';

    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Admin Profile',
          style: TextStyle(
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SingleChildScrollView(
        child: Column(
          children: [
            // PROFILE HEADER
            Stack(
              clipBehavior: Clip.none,
              children: [
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.fromLTRB(
                    22,
                    28,
                    22,
                    75,
                  ),
                  decoration: const BoxDecoration(
                    gradient: LinearGradient(
                      colors: [
                        navy,
                        teal,
                      ],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.vertical(
                      bottom: Radius.circular(30),
                    ),
                  ),
                  child: Column(
                    children: [
                      Container(
                        height: 105,
                        width: 105,
                        decoration: BoxDecoration(
                          shape: BoxShape.circle,
                          color: Colors.white.withValues(
                            alpha: 0.13,
                          ),
                          border: Border.all(
                            color: Colors.white,
                            width: 2.5,
                          ),
                        ),
                        child: Center(
                          child: Text(
                            initial,
                            style: const TextStyle(
                              color: Colors.white,
                              fontSize: 43,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),

                      const SizedBox(height: 17),

                      const Text(
                        'ResQ Administrator',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 23,
                          fontWeight: FontWeight.bold,
                        ),
                      ),

                      const SizedBox(height: 7),

                      Text(
                        email,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.white.withValues(
                            alpha: 0.85,
                          ),
                          fontSize: 13,
                        ),
                      ),

                      const SizedBox(height: 15),

                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 15,
                          vertical: 8,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.white.withValues(
                            alpha: 0.16,
                          ),
                          borderRadius: BorderRadius.circular(30),
                          border: Border.all(
                            color: Colors.white.withValues(
                              alpha: 0.35,
                            ),
                          ),
                        ),
                        child: const Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            Icon(
                              Icons.verified_rounded,
                              color: Colors.white,
                              size: 17,
                            ),
                            SizedBox(width: 7),
                            Text(
                              'Administrator Account',
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: 12,
                                fontWeight: FontWeight.w600,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),

                // ACCESS CARD
                Positioned(
                  bottom: -28,
                  left: 22,
                  right: 22,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 17,
                      vertical: 15,
                    ),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(color: border),
                      boxShadow: [
                        BoxShadow(
                          color: navy.withValues(alpha: 0.08),
                          blurRadius: 14,
                          offset: const Offset(0, 5),
                        ),
                      ],
                    ),
                    child: const Row(
                      children: [
                        Icon(
                          Icons.shield_rounded,
                          color: teal,
                          size: 27,
                        ),
                        SizedBox(width: 12),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Administrator Access',
                                style: TextStyle(
                                  fontWeight: FontWeight.bold,
                                  fontSize: 13,
                                  color: navy,
                                ),
                              ),
                              SizedBox(height: 4),
                              Text(
                                'ResQ Management Panel',
                                style: TextStyle(
                                  fontSize: 11,
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                        Icon(
                          Icons.check_circle_rounded,
                          color: teal,
                          size: 22,
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),

            const SizedBox(height: 55),

            // ACCOUNT DETAILS
            Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 19,
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _sectionTitle(
                    'Account Information',
                    'Your administrator account details',
                  ),

                  _informationCard(
                    icon: Icons.email_outlined,
                    title: 'Email Address',
                    value: email,
                  ),

                  _informationCard(
                    icon: Icons.admin_panel_settings_outlined,
                    title: 'Account Role',
                    value: 'Administrator',
                    trailing: Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 6,
                      ),
                      decoration: BoxDecoration(
                        color: paleTeal,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: const Text(
                        'ADMIN',
                        style: TextStyle(
                          color: teal,
                          fontWeight: FontWeight.bold,
                          fontSize: 10,
                        ),
                      ),
                    ),
                  ),

                  _informationCard(
                    icon: Icons.fingerprint_rounded,
                    title: 'User ID',
                    value: uid,
                  ),

                  const SizedBox(height: 15),

                  // SECURITY
                  _sectionTitle(
                    'Security',
                    'Keep your administrator account protected',
                  ),

                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(17),
                    decoration: BoxDecoration(
                      color: paleTeal,
                      borderRadius: BorderRadius.circular(17),
                      border: Border.all(
                        color: teal.withValues(alpha: 0.18),
                      ),
                    ),
                    child: const Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Icon(
                          Icons.security_rounded,
                          color: teal,
                          size: 30,
                        ),
                        SizedBox(width: 13),
                        Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'Account Protection',
                                style: TextStyle(
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  color: navy,
                                ),
                              ),
                              SizedBox(height: 6),
                              Text(
                                'Your administrator account can manage '
                                    'animal reports, rescuers and adoption '
                                    'listings. Never share your password '
                                    'or login credentials.',
                                style: TextStyle(
                                  fontSize: 12,
                                  height: 1.5,
                                  color: textMuted,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 25),

                  // LOGOUT
                  SizedBox(
                    width: double.infinity,
                    height: 54,
                    child: ElevatedButton.icon(
                      onPressed: () {
                        _confirmLogout(context);
                      },
                      icon: const Icon(
                        Icons.logout_rounded,
                        size: 20,
                      ),
                      label: const Text(
                        'Logout from Admin Account',
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: danger,
                        foregroundColor: Colors.white,
                        elevation: 1,
                        shape: RoundedRectangleBorder(
                          borderRadius: BorderRadius.circular(15),
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(height: 28),

                  // FOOTER
                  const Center(
                    child: Column(
                      children: [
                        Icon(
                          Icons.pets_rounded,
                          color: teal,
                          size: 25,
                        ),
                        SizedBox(height: 7),
                        Text(
                          'ResQ • Administrator Panel',
                          style: TextStyle(
                            fontSize: 12,
                            color: textMuted,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(height: 5),
                        Text(
                          'Helping animals, creating a better tomorrow.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            fontSize: 10,
                            color: textMuted,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 28),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }
}
