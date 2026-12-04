
import 'dart:convert';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color navy = Color(0xFF243B53);
const Color teal = Color(0xFF397D83);
const Color pageBackground = Color(0xFFF4F6F8);
const Color textDark = Color(0xFF243447);
const Color textGrey = Color(0xFF7B8794);

class ManageReports extends StatefulWidget {
  const ManageReports({super.key});

  @override
  State<ManageReports> createState() => _ManageReportsState();
}

class _ManageReportsState extends State<ManageReports> {
  final CollectionReference<Map<String, dynamic>> reportsCollection =
  FirebaseFirestore.instance.collection('animal_reports');

  final CollectionReference<Map<String, dynamic>> rescuersCollection =
  FirebaseFirestore.instance.collection('rescuers');

  String selectedFilter = 'All';

  final List<String> filters = [
    'All',
    'Reported',
    'Assigned',
    'On the Way',
    'Rescued',
    'Treatment',
    'Recovered',
  ];

  final List<String> availableStatuses = [
    'Reported',
    'Assigned',
    'On the Way',
    'Rescued',
    'Treatment',
    'Recovered',
  ];

  String reportStatus(Map<String, dynamic> report) {
    final status = report['status']?.toString().trim();
    return (status == null || status.isEmpty) ? 'Reported' : status;
  }

  Color statusColor(String status) {
    switch (status) {
      case 'Reported':
        return const Color(0xFFB7791F);
      case 'Assigned':
        return teal;
      case 'On the Way':
        return const Color(0xFF3478B8);
      case 'Rescued':
        return const Color(0xFF27845B);
      case 'Treatment':
        return const Color(0xFF7656A5);
      case 'Recovered':
        return const Color(0xFF287A50);
      default:
        return textGrey;
    }
  }

  Color statusBackground(String status) {
    switch (status) {
      case 'Reported':
        return const Color(0xFFFFF3DF);
      case 'Assigned':
        return const Color(0xFFE8F1F1);
      case 'On the Way':
        return const Color(0xFFE8F0FA);
      case 'Rescued':
        return const Color(0xFFE5F4EC);
      case 'Treatment':
        return const Color(0xFFF0EAF8);
      case 'Recovered':
        return const Color(0xFFE5F4EC);
      default:
        return const Color(0xFFEDF0F2);
    }
  }

  // Update rescue status and save the change in history.
  Future<void> updateStatus(String documentId, String status) async {
    try {
      final reportRef = reportsCollection.doc(documentId);
      final historyRef = reportRef.collection('status_history').doc();

      final batch = FirebaseFirestore.instance.batch();

      batch.update(reportRef, {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),

        // Save completion time when the animal is recovered.
        if (status == 'Recovered')
          'completedAt': FieldValue.serverTimestamp()
        else
          'completedAt': FieldValue.delete(),
      });

      batch.set(historyRef, {
        'status': status,
        'note': 'Rescue status changed to $status',
        'changedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Report status updated to $status.'),
          backgroundColor: navy,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Firebase error: ${error.message ?? error.code}'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update report: $error'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  // Assign a rescuer and save the assignment in rescue history.
  Future<void> assignRescuer(
      String reportId,
      String rescuerId,
      Map<String, dynamic> rescuer,
      ) async {
    try {
      final rescuerName =
          rescuer['name']?.toString() ?? 'Unknown rescuer';

      final reportRef = reportsCollection.doc(reportId);
      final historyRef = reportRef.collection('status_history').doc();

      final batch = FirebaseFirestore.instance.batch();

      batch.update(reportRef, {
        'rescuerId': rescuerId,
        'rescuerName': rescuerName,
        'status': 'Assigned',
        'updatedAt': FieldValue.serverTimestamp(),
        'completedAt': FieldValue.delete(),
      });

      batch.set(historyRef, {
        'status': 'Assigned',
        'note': '$rescuerName was assigned to this rescue',
        'changedAt': FieldValue.serverTimestamp(),
      });

      await batch.commit();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('$rescuerName assigned successfully!'),
          backgroundColor: navy,
          behavior: SnackBarBehavior.floating,
        ),
      );
    } on FirebaseException catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            'Could not assign rescuer: ${error.message ?? error.code}',
          ),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: $error'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    }
  }

  // Dialog for selecting an active rescuer.
  void showAssignRescuerDialog(
      String reportId,
      Map<String, dynamic> report,
      ) {
    String? selectedRescuerId = report['rescuerId']?.toString();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(18),
              ),
              title: const Text(
                'Assign Rescuer',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: rescuersCollection.snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text(
                        'Could not load rescuers. Please try again.',
                        style: TextStyle(color: Colors.red),
                      );
                    }

                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const SizedBox(
                        height: 80,
                        child: Center(
                          child: CircularProgressIndicator(color: teal),
                        ),
                      );
                    }

                    final activeRescuers = (snapshot.data?.docs ?? [])
                        .where((doc) => doc.data()['active'] == true)
                        .toList();

                    if (activeRescuers.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.symmetric(vertical: 12),
                        child: Text(
                          'No active rescuers found. Please activate a rescuer first.',
                          textAlign: TextAlign.center,
                          style: TextStyle(color: textGrey),
                        ),
                      );
                    }

                    final selectedStillExists = activeRescuers.any(
                          (doc) => doc.id == selectedRescuerId,
                    );

                    if (!selectedStillExists) {
                      selectedRescuerId = null;
                    }

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Choose an active rescuer:',
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue: selectedRescuerId,
                          isExpanded: true,
                          decoration: InputDecoration(
                            hintText: 'Select rescuer',
                            prefixIcon: const Icon(
                              Icons.person_outline,
                              color: teal,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                            focusedBorder: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                              borderSide: const BorderSide(color: teal),
                            ),
                          ),
                          items: activeRescuers.map((doc) {
                            final data = doc.data();
                            final name =
                                data['name']?.toString() ?? 'Unknown';

                            return DropdownMenuItem<String>(
                              value: doc.id,
                              child: Text(
                                name,
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setDialogState(() {
                              selectedRescuerId = value;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Assigning a rescuer will automatically change the report status to Assigned.',
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 11,
                            height: 1.4,
                          ),
                        ),
                      ],
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text(
                    'Cancel',
                    style: TextStyle(color: textGrey),
                  ),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: teal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (selectedRescuerId == null) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text('Please select a rescuer first.'),
                        ),
                      );
                      return;
                    }

                    final selectedDoc =
                    await rescuersCollection.doc(selectedRescuerId).get();

                    if (!mounted || !dialogContext.mounted) return;

                    if (!selectedDoc.exists || selectedDoc.data() == null) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text('Selected rescuer was not found.'),
                        ),
                      );
                      return;
                    }

                    final rescuerData = selectedDoc.data()!;

                    if (rescuerData['active'] != true) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'This rescuer is no longer active. Please select another.',
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);

                    await assignRescuer(
                      reportId,
                      selectedDoc.id,
                      rescuerData,
                    );
                  },
                  child: const Text('Assign Rescuer'),
                ),
              ],
            );
          },
        );
      },
    );
  }

  // Display the Base64 animal photo saved in Firestore.
  Widget reportImage(
      Map<String, dynamic> report, {
        double height = 68,
        double width = 68,
      }) {
    final imageBase64 = report['imageBase64']?.toString() ?? '';

    if (imageBase64.trim().isNotEmpty) {
      try {
        final encodedImage = imageBase64.contains(',')
            ? imageBase64.substring(imageBase64.indexOf(',') + 1)
            : imageBase64;

        final imageBytes = base64Decode(
          encodedImage.replaceAll(RegExp(r'\s+'), ''),
        );

        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            imageBytes,
            height: height,
            width: width,
            fit: BoxFit.cover,
            errorBuilder: (context, error, stackTrace) {
              return imagePlaceholder(height, width);
            },
          ),
        );
      } catch (error) {
        return imagePlaceholder(height, width);
      }
    }

    final imageUrl = report['imageUrl']?.toString() ??
        report['photoUrl']?.toString() ??
        report['imageURL']?.toString() ??
        report['image']?.toString() ??
        '';

    if (imageUrl.trim().isEmpty) {
      return imagePlaceholder(height, width);
    }

    return ClipRRect(
      borderRadius: BorderRadius.circular(12),
      child: Image.network(
        imageUrl,
        height: height,
        width: width,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) {
          return imagePlaceholder(height, width);
        },
        loadingBuilder: (context, child, progress) {
          if (progress == null) return child;

          return Container(
            height: height,
            width: width,
            color: const Color(0xFFE8F1F1),
            alignment: Alignment.center,
            child: const SizedBox(
              height: 22,
              width: 22,
              child: CircularProgressIndicator(
                strokeWidth: 2,
                color: teal,
              ),
            ),
          );
        },
      ),
    );
  }

  Widget imagePlaceholder(double height, double width) {
    return Container(
      height: height,
      width: width,
      decoration: BoxDecoration(
        color: const Color(0xFFE8F1F1),
        borderRadius: BorderRadius.circular(12),
      ),
      child: const Icon(
        Icons.pets,
        color: teal,
        size: 31,
      ),
    );
  }

  Widget statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 10,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: statusBackground(status),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status,
        style: TextStyle(
          color: statusColor(status),
          fontSize: 11,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  Widget detailRow(IconData icon, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: teal, size: 19),
          const SizedBox(width: 11),
          Expanded(
            child: Text(
              value.isEmpty ? 'Not provided' : value,
              style: const TextStyle(
                color: textGrey,
                fontSize: 13,
                height: 1.4,
              ),
            ),
          ),
        ],
      ),
    );
  }

  String formatDate(dynamic value) {
    if (value == null) return 'Not provided';

    DateTime? date;

    if (value is Timestamp) {
      date = value.toDate();
    } else if (value is DateTime) {
      date = value;
    }

    if (date == null) return value.toString();

    final day = date.day.toString().padLeft(2, '0');
    final month = date.month.toString().padLeft(2, '0');

    return '$day/$month/${date.year}';
  }

  // Format date and time for timeline and completion summary.
  String formatDateTime(dynamic value) {
    if (value == null) return 'Time not available';

    if (value is Timestamp) {
      final date = value.toDate();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');

      return '$day/$month/${date.year} at $hour:$minute';
    }

    return 'Time unavailable';
  }

  // Display the rescue progress timeline from Firestore.
  Widget buildProgressTimeline(
      String documentId,
      String currentStatus,
      ) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: reportsCollection
          .doc(documentId)
          .collection('status_history')
          .orderBy('changedAt')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text(
            'Could not load rescue history.',
            style: TextStyle(color: Colors.red),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: teal),
          );
        }

        final history = snapshot.data?.docs ?? [];

        if (history.isEmpty) {
          return Container(
            width: double.infinity,
            padding: const EdgeInsets.all(14),
            decoration: BoxDecoration(
              color: const Color(0xFFF4F6F8),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Text(
              'Current status: $currentStatus\n'
                  'Status history will appear here when the next update is made.',
              style: const TextStyle(
                color: textGrey,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          );
        }

        return Column(
          children: List.generate(history.length, (index) {
            final entry = history[index].data();

            final status = entry['status']?.toString() ?? 'Unknown';
            final note = entry['note']?.toString() ?? '';
            final changedAt = entry['changedAt'];
            final isLast = index == history.length - 1;

            return IntrinsicHeight(
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  SizedBox(
                    width: 28,
                    child: Column(
                      children: [
                        Container(
                          width: 22,
                          height: 22,
                          decoration: BoxDecoration(
                            color: statusBackground(status),
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.check,
                            size: 14,
                            color: statusColor(status),
                          ),
                        ),
                        if (!isLast)
                          Expanded(
                            child: Container(
                              width: 2,
                              color: const Color(0xFFDCE4E8),
                            ),
                          ),
                      ],
                    ),
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Padding(
                      padding: const EdgeInsets.only(bottom: 20),
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            status,
                            style: TextStyle(
                              color: statusColor(status),
                              fontWeight: FontWeight.bold,
                              fontSize: 13,
                            ),
                          ),
                          if (note.isNotEmpty) ...[
                            const SizedBox(height: 4),
                            Text(
                              note,
                              style: const TextStyle(
                                color: textGrey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                          const SizedBox(height: 4),
                          Text(
                            formatDateTime(changedAt),
                            style: const TextStyle(
                              color: textGrey,
                              fontSize: 10,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ),
                ],
              ),
            );
          }),
        );
      },
    );
  }

  // Display the rescue completion summary.
  Widget buildCompletionSummary(Map<String, dynamic> report) {
    final rescuerName =
        report['rescuerName']?.toString() ?? 'Not assigned';

    final animalType =
        report['animalType']?.toString() ?? 'Unknown animal';

    final location =
        report['location']?.toString() ?? 'Not provided';

    // Use updatedAt as a fallback for reports recovered before this feature.
    final completedAt = formatDateTime(
      report['completedAt'] ?? report['updatedAt'],
    );

    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: const Color(0xFFE5F4EC),
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFB7DEC7),
        ),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(
                Icons.check_circle,
                color: Color(0xFF27845B),
                size: 24,
              ),
              SizedBox(width: 9),
              Expanded(
                child: Text(
                  'Rescue Completed Successfully',
                  style: TextStyle(
                    color: Color(0xFF287A50),
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 16),
          detailRow(Icons.pets, 'Animal: $animalType'),
          detailRow(Icons.location_on_outlined, 'Location: $location'),
          detailRow(Icons.person_outline, 'Rescuer: $rescuerName'),
          detailRow(
            Icons.calendar_today_outlined,
            'Completed: $completedAt',
          ),
          const SizedBox(height: 5),
          const Text(
            'Final Status: RECOVERED',
            style: TextStyle(
              color: Color(0xFF27845B),
              fontWeight: FontWeight.bold,
              fontSize: 13,
            ),
          ),
        ],
      ),
    );
  }

  // Show complete report information.
  void showReportDetails(
      String documentId,
      Map<String, dynamic> report,
      ) {
    final animalType =
        report['animalType']?.toString() ?? 'Unknown animal';
    final condition =
        report['condition']?.toString() ?? 'Not specified';
    final description =
        report['description']?.toString() ?? '';
    final location =
        report['location']?.toString() ?? '';
    final status = reportStatus(report);

    final reportDate = formatDate(
      report['createdAt'] ?? report['timestamp'] ?? report['date'],
    );

    final rescuerName = report['rescuerName']?.toString() ?? '';

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.88,
          ),
          padding: const EdgeInsets.all(22),
          decoration: const BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.vertical(
              top: Radius.circular(25),
            ),
          ),
          child: SingleChildScrollView(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisSize: MainAxisSize.min,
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
                const SizedBox(height: 22),
                const Text(
                  'Report Details',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 21,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 20),
                Center(
                  child: reportImage(
                    report,
                    height: 190,
                    width: double.infinity,
                  ),
                ),
                const SizedBox(height: 18),
                Text(
                  animalType,
                  style: const TextStyle(
                    color: textDark,
                    fontSize: 22,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                detailRow(Icons.tag, 'Report ID: $documentId'),
                detailRow(Icons.pets, 'Animal type: $animalType'),
                detailRow(
                  Icons.health_and_safety_outlined,
                  'Condition: $condition',
                ),
                detailRow(
                  Icons.location_on_outlined,
                  'Location: $location',
                ),
                detailRow(
                  Icons.info_outline,
                  'Description: $description',
                ),
                detailRow(
                  Icons.calendar_today_outlined,
                  'Reported date: $reportDate',
                ),
                detailRow(
                  Icons.person_outline,
                  'Assigned rescuer: ${rescuerName.isEmpty ? 'Not assigned' : rescuerName}',
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    const Text(
                      'Current status: ',
                      style: TextStyle(
                        color: textGrey,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    Flexible(child: statusBadge(status)),
                  ],
                ),

                const SizedBox(height: 22),
                const Text(
                  'Rescue Progress',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 16,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                buildProgressTimeline(documentId, status),

                // Show completion summary only for recovered reports.
                if (status == 'Recovered') ...[
                  const SizedBox(height: 22),
                  buildCompletionSummary(report),
                ],

                const SizedBox(height: 12),

                // Assign or change the rescuer.
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      showAssignRescuerDialog(documentId, report);
                    },
                    icon: const Icon(Icons.person_add_alt_1),
                    label: Text(
                      rescuerName.isEmpty
                          ? 'Assign Rescuer'
                          : 'Change Rescuer',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: teal,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 13),
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                  ),
                ),
                const SizedBox(height: 22),
                const Text(
                  'Update rescue status',
                  style: TextStyle(
                    color: textDark,
                    fontSize: 15,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 10),
                ...availableStatuses.map((newStatus) {
                  final isCurrentStatus = newStatus == status;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: isCurrentStatus
                            ? null
                            : () {
                          Navigator.pop(sheetContext);
                          updateStatus(documentId, newStatus);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: statusColor(newStatus),
                          side: BorderSide(
                            color: statusColor(newStatus),
                          ),
                          padding: const EdgeInsets.symmetric(vertical: 12),
                        ),
                        child: Text(
                          isCurrentStatus
                              ? '$newStatus (Current)'
                              : 'Set status: $newStatus',
                        ),
                      ),
                    ),
                  );
                }),
                const SizedBox(height: 10),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget summaryCard(
      String title,
      int count,
      IconData icon,
      Color color,
      ) {
    return Expanded(
      child: Container(
        padding: const EdgeInsets.symmetric(
          horizontal: 5,
          vertical: 14,
        ),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(14),
          border: Border.all(
            color: const Color(0xFFE5E9ED),
          ),
        ),
        child: Column(
          children: [
            Icon(icon, color: color, size: 21),
            const SizedBox(height: 8),
            Text(
              '$count',
              style: const TextStyle(
                color: textDark,
                fontSize: 20,
                fontWeight: FontWeight.bold,
              ),
            ),
            const SizedBox(height: 3),
            Text(
              title,
              textAlign: TextAlign.center,
              style: const TextStyle(
                color: textGrey,
                fontSize: 10,
              ),
            ),
          ],
        ),
      ),
    );
  }

  // Individual report card.
  Widget reportCard(
      String documentId,
      Map<String, dynamic> report,
      ) {
    final animalType =
        report['animalType']?.toString() ?? 'Unknown animal';
    final condition =
        report['condition']?.toString() ?? 'Not specified';
    final location =
        report['location']?.toString() ?? 'Location not provided';
    final status = reportStatus(report);

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(
          color: const Color(0xFFE5E9ED),
        ),
      ),
      child: InkWell(
        borderRadius: BorderRadius.circular(16),
        onTap: () => showReportDetails(documentId, report),
        child: Padding(
          padding: const EdgeInsets.all(13),
          child: Row(
            children: [
              reportImage(report),
              const SizedBox(width: 13),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      animalType,
                      style: const TextStyle(
                        color: textDark,
                        fontWeight: FontWeight.bold,
                        fontSize: 14,
                      ),
                    ),
                    const SizedBox(height: 5),
                    Text(
                      'ID: $documentId',
                      style: const TextStyle(
                        color: textGrey,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      condition,
                      style: const TextStyle(
                        color: textGrey,
                        fontSize: 11,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      location,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                      style: const TextStyle(
                        color: textGrey,
                        fontSize: 11,
                      ),
                    ),
                    if (report['rescuerName'] != null) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Rescuer: ${report['rescuerName']}',
                        style: const TextStyle(
                          color: teal,
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                    const SizedBox(height: 8),
                    statusBadge(status),
                  ],
                ),
              ),
              const SizedBox(width: 5),
              const Icon(
                Icons.arrow_forward_ios,
                size: 15,
                color: teal,
              ),
            ],
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: navy,
        foregroundColor: Colors.white,
        elevation: 0,
        title: const Text(
          'Manage Reports',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: reportsCollection.snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Could not load reports.\n${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(color: teal),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          final allReports = documents
              .map(
                (document) => MapEntry(
              document.id,
              document.data(),
            ),
          )
              .toList();

          final pendingCount = allReports
              .where((item) => reportStatus(item.value) == 'Reported')
              .length;

          final activeCount = allReports.where((item) {
            final status = reportStatus(item.value);

            return status == 'Assigned' ||
                status == 'On the Way' ||
                status == 'Treatment';
          }).length;

          final recoveredCount = allReports
              .where((item) => reportStatus(item.value) == 'Recovered')
              .length;

          final filteredReports = selectedFilter == 'All'
              ? allReports
              : allReports
              .where(
                (item) => reportStatus(item.value) == selectedFilter,
          )
              .toList();

          return Column(
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(20),
                decoration: const BoxDecoration(
                  color: navy,
                  borderRadius: BorderRadius.vertical(
                    bottom: Radius.circular(22),
                  ),
                ),
                child: const Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      'Animal Rescue Reports',
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 21,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    SizedBox(height: 6),
                    Text(
                      'Review reports and track animal rescue progress.',
                      style: TextStyle(
                        color: Color(0xFFD9E5E8),
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 15),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 14),
                child: Row(
                  children: [
                    summaryCard(
                      'Total',
                      allReports.length,
                      Icons.pets,
                      teal,
                    ),
                    const SizedBox(width: 8),
                    summaryCard(
                      'Reported',
                      pendingCount,
                      Icons.pending_actions,
                      const Color(0xFFB7791F),
                    ),
                    const SizedBox(width: 8),
                    summaryCard(
                      'Active',
                      activeCount,
                      Icons.local_shipping_outlined,
                      const Color(0xFF3478B8),
                    ),
                    const SizedBox(width: 8),
                    summaryCard(
                      'Recovered',
                      recoveredCount,
                      Icons.check_circle_outline,
                      const Color(0xFF27845B),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 17),
              SizedBox(
                height: 40,
                child: ListView.separated(
                  padding: const EdgeInsets.symmetric(horizontal: 16),
                  scrollDirection: Axis.horizontal,
                  itemCount: filters.length,
                  separatorBuilder: (context, index) =>
                  const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = filters[index];
                    final isSelected = selectedFilter == filter;

                    return ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      onSelected: (selected) {
                        setState(() {
                          selectedFilter = filter;
                        });
                      },
                      selectedColor: teal,
                      backgroundColor: Colors.white,
                      labelStyle: TextStyle(
                        color: isSelected ? Colors.white : textDark,
                        fontWeight: FontWeight.w600,
                        fontSize: 11,
                      ),
                      side: BorderSide(
                        color: isSelected
                            ? teal
                            : const Color(0xFFE5E9ED),
                      ),
                    );
                  },
                ),
              ),
              const SizedBox(height: 12),
              Padding(
                padding: const EdgeInsets.symmetric(horizontal: 17),
                child: Row(
                  children: [
                    const Text(
                      'Registered Reports',
                      style: TextStyle(
                        color: textDark,
                        fontSize: 15,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                    const Spacer(),
                    Text(
                      '${filteredReports.length} reports',
                      style: const TextStyle(
                        color: textGrey,
                        fontSize: 11,
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 10),
              Expanded(
                child: filteredReports.isEmpty
                    ? Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 45,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 12),
                      const Text(
                        'No reports found',
                        style: TextStyle(
                          color: textDark,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 5),
                      const Text(
                        'Reports submitted by users will appear here.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: textGrey,
                          fontSize: 11,
                        ),
                      ),
                    ],
                  ),
                )
                    : ListView.builder(
                  padding: const EdgeInsets.all(16),
                  itemCount: filteredReports.length,
                  itemBuilder: (context, index) {
                    final item = filteredReports[index];

                    return reportCard(
                      item.key,
                      item.value,
                    );
                  },
                ),
              ),
            ],
          );
        },
      ),
    );
  }
}
