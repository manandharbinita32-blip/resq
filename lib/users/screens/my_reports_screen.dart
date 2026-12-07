
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

class MyReportsScreen extends StatelessWidget {
  const MyReportsScreen({super.key});

  static const Color background = Color(0xFFF8F6F1);
  static const Color ink = Color(0xFF252923);
  static const Color muted = Color(0xFF85877F);
  static const Color rust = Color(0xFFB66F52);
  static const Color paleRust = Color(0xFFF0E5DD);
  static const Color white = Colors.white;
  static const Color softGrey = Color(0xFFEAE8E2);

  Color getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'rescued':
      case 'recovered':
        return const Color(0xFF477A61);
      case 'rescue in progress':
      case 'on the way':
      case 'assigned':
      case 'treatment':
        return const Color(0xFFB47B35);
      default:
        return rust;
    }
  }

  Color getStatusBackground(String status) {
    switch (status.toLowerCase()) {
      case 'rescued':
      case 'recovered':
        return const Color(0xFFE8F0E9);
      case 'rescue in progress':
      case 'on the way':
      case 'assigned':
      case 'treatment':
        return const Color(0xFFF6EDDF);
      default:
        return paleRust;
    }
  }

  IconData getAnimalIcon(String animal) {
    switch (animal.toLowerCase()) {
      case 'cat':
      case 'dog':
        return Icons.pets_rounded;
      default:
        return Icons.cruelty_free_rounded;
    }
  }

  Widget buildHeader(int reportCount) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: paleRust,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: const Color(0xFFE7D5C9)),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'YOUR ACTIVITY',
                  style: TextStyle(
                    color: rust,
                    fontSize: 10,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 10),
                const Text(
                  'Every report\nmakes a difference.',
                  style: TextStyle(
                    color: ink,
                    fontSize: 23,
                    height: 1.2,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.5,
                  ),
                ),
                const SizedBox(height: 9),
                Text(
                  '$reportCount ${reportCount == 1 ? 'report' : 'reports'} submitted by you',
                  style: const TextStyle(
                    color: Color(0xFF77766F),
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            height: 62,
            width: 62,
            decoration: BoxDecoration(
              color: white.withValues(alpha: 0.8),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.assignment_turned_in_outlined,
              color: rust,
              size: 31,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStatus(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 8,
      ),
      decoration: BoxDecoration(
        color: getStatusBackground(status),
        borderRadius: BorderRadius.circular(9),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Container(
            height: 7,
            width: 7,
            decoration: BoxDecoration(
              color: getStatusColor(status),
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 6),
          Text(
            status,
            style: TextStyle(
              color: getStatusColor(status),
              fontSize: 10,
              fontWeight: FontWeight.w800,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildEmptyState() {
    return Center(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(24),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.symmetric(
            horizontal: 25,
            vertical: 32,
          ),
          decoration: BoxDecoration(
            color: white,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: softGrey),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 76,
                width: 76,
                decoration: BoxDecoration(
                  color: paleRust,
                  borderRadius: BorderRadius.circular(23),
                ),
                child: const Icon(
                  Icons.assignment_outlined,
                  color: rust,
                  size: 37,
                ),
              ),
              const SizedBox(height: 20),
              const Text(
                'No reports yet',
                style: TextStyle(
                  color: ink,
                  fontSize: 20,
                  fontWeight: FontWeight.w800,
                ),
              ),
              const SizedBox(height: 9),
              const Text(
                'When you report an animal in need, your submitted reports and rescue updates will appear here.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: muted,
                  fontSize: 13,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 18),
              const Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.pets_rounded,
                    color: rust,
                    size: 16,
                  ),
                  SizedBox(width: 7),
                  Text(
                    'Help an animal. Make a difference.',
                    style: TextStyle(
                      color: rust,
                      fontSize: 11,
                      fontWeight: FontWeight.w700,
                    ),
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildReportImage(Map<String, dynamic> report) {
    final photoUrl = report['photoUrl']?.toString() ?? '';
    final imageBase64 = report['imageBase64']?.toString() ?? '';

    if (photoUrl.isNotEmpty) {
      return Image.network(
        photoUrl,
        width: double.infinity,
        height: 190,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return buildImagePlaceholder();
        },
      );
    }

    if (imageBase64.isNotEmpty) {
      try {
        final cleanedBase64 = imageBase64.contains(',')
            ? imageBase64.split(',').last
            : imageBase64;

        final bytes = base64Decode(cleanedBase64);

        return Image.memory(
          bytes,
          width: double.infinity,
          height: 190,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) {
            return buildImagePlaceholder();
          },
        );
      } catch (_) {
        return buildImagePlaceholder();
      }
    }

    return buildImagePlaceholder();
  }

  Widget buildImagePlaceholder() {
    return Container(
      height: 92,
      width: double.infinity,
      color: const Color(0xFFF5F0EA),
      child: const Center(
        child: Icon(
          Icons.pets_rounded,
          color: Color(0xFFD3B5A5),
          size: 35,
        ),
      ),
    );
  }

  Widget buildReportCard(
      Map<String, dynamic> report,
      int index,
      ) {
    final animalType =
        report['animalType']?.toString() ?? 'Unknown animal';

    final condition =
        report['condition']?.toString() ?? 'Unknown condition';

    final location =
        report['location']?.toString() ?? 'Unknown location';

    final description =
        report['description']?.toString() ?? '';

    final status =
        report['status']?.toString() ?? 'Reported';

    final timestamp = report['createdAt'];

    String date = 'Date unavailable';

    if (timestamp is Timestamp) {
      final submittedDate = timestamp.toDate();

      date =
      '${submittedDate.day.toString().padLeft(2, '0')}/'
          '${submittedDate.month.toString().padLeft(2, '0')}/'
          '${submittedDate.year}';
    } else if (timestamp is DateTime) {
      date =
      '${timestamp.day.toString().padLeft(2, '0')}/'
          '${timestamp.month.toString().padLeft(2, '0')}/'
          '${timestamp.year}';
    }

    return Container(
      margin: const EdgeInsets.only(bottom: 17),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: softGrey),
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          buildReportImage(report),
          Padding(
            padding: const EdgeInsets.all(17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Container(
                      height: 47,
                      width: 47,
                      decoration: BoxDecoration(
                        color: paleRust,
                        borderRadius: BorderRadius.circular(14),
                      ),
                      child: Icon(
                        getAnimalIcon(animalType),
                        color: rust,
                        size: 24,
                      ),
                    ),
                    const SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            animalType,
                            style: const TextStyle(
                              color: ink,
                              fontSize: 17,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            condition,
                            style: const TextStyle(
                              color: muted,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 6),
                    Flexible(
                      child: Align(
                        alignment: Alignment.topRight,
                        child: buildStatus(status),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 19),
                const Divider(color: softGrey, height: 1),
                const SizedBox(height: 15),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: rust,
                      size: 18,
                    ),
                    const SizedBox(width: 9),
                    Expanded(
                      child: Text(
                        location,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 13,
                          height: 1.4,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 12),
                Row(
                  children: [
                    const Icon(
                      Icons.calendar_today_outlined,
                      color: muted,
                      size: 16,
                    ),
                    const SizedBox(width: 9),
                    Text(
                      'Submitted on $date',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
                if (description.isNotEmpty) ...[
                  const SizedBox(height: 17),
                  const Text(
                    'REPORT DESCRIPTION',
                    style: TextStyle(
                      color: muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1.2,
                    ),
                  ),
                  const SizedBox(height: 8),
                  Text(
                    description,
                    style: const TextStyle(
                      color: ink,
                      fontSize: 13,
                      height: 1.6,
                    ),
                  ),
                ],
                const SizedBox(height: 14),
                Row(
                  children: [
                    const Icon(
                      Icons.verified_user_outlined,
                      color: rust,
                      size: 15,
                    ),
                    const SizedBox(width: 6),
                    const Expanded(
                      child: Text(
                        'Thank you for helping an animal in need.',
                        style: TextStyle(
                          color: muted,
                          fontSize: 11,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                    Text(
                      '#${index + 1}',
                      style: const TextStyle(
                        color: Color(0xFFB5B2AA),
                        fontSize: 11,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final user = FirebaseAuth.instance.currentUser;

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        surfaceTintColor: background,
        titleSpacing: 20,
        title: const Text(
          'My Reports',
          style: TextStyle(
            color: ink,
            fontSize: 23,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
      ),
      body: SafeArea(
        child: user == null
            ? const Center(
          child: Text(
            'Please log in to view your reports.',
            style: TextStyle(color: muted),
          ),
        )
            : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: FirebaseFirestore.instance
              .collection('animal_reports')
              .where('userId', isEqualTo: user.uid)
              .snapshots(),
          builder: (context, snapshot) {
            if (snapshot.connectionState ==
                ConnectionState.waiting) {
              return const Center(
                child: CircularProgressIndicator(
                  color: rust,
                ),
              );
            }

            if (snapshot.hasError) {
              debugPrint(
                'MY REPORTS FIRESTORE ERROR: ${snapshot.error}',
              );

              return Center(
                child: Padding(
                  padding: const EdgeInsets.all(24),
                  child: Text(
                    'Unable to load reports.\n${snapshot.error}',
                    textAlign: TextAlign.center,
                    style: const TextStyle(
                      color: muted,
                      fontSize: 13,
                    ),
                  ),
                ),
              );
            }

            final reports = snapshot.data?.docs.toList() ?? [];

            debugPrint('MY REPORTS UID: ${user.uid}');
            debugPrint('MY REPORTS COUNT: ${reports.length}');

            reports.sort((a, b) {
              final dateA = a.data()['createdAt'];
              final dateB = b.data()['createdAt'];

              if (dateA is Timestamp &&
                  dateB is Timestamp) {
                return dateB.compareTo(dateA);
              }

              if (dateA is Timestamp) return -1;
              if (dateB is Timestamp) return 1;

              return 0;
            });

            if (reports.isEmpty) {
              return Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  children: [
                    buildHeader(0),
                    const Expanded(child: SizedBox()),
                    Expanded(
                      flex: 4,
                      child: buildEmptyState(),
                    ),
                    const Expanded(child: SizedBox()),
                  ],
                ),
              );
            }

            return ListView(
              padding: const EdgeInsets.fromLTRB(
                20,
                10,
                20,
                30,
              ),
              children: [
                buildHeader(reports.length),
                const SizedBox(height: 25),
                Row(
                  children: [
                    const Text(
                      'Your submissions',
                      style: TextStyle(
                        color: ink,
                        fontSize: 19,
                        fontWeight: FontWeight.w800,
                        letterSpacing: -0.4,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${reports.length} ${reports.length == 1 ? 'REPORT' : 'REPORTS'}',
                      style: const TextStyle(
                        color: muted,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 15),
                ...List.generate(
                  reports.length,
                      (index) => buildReportCard(
                    reports[index].data(),
                    index,
                  ),
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
