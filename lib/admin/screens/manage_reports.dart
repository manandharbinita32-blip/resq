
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
  final reportsCollection =
  FirebaseFirestore.instance.collection('animal_reports');

  final rescuersCollection =
  FirebaseFirestore.instance.collection('rescuers');

  final veterinariansCollection =
  FirebaseFirestore.instance.collection('veterinarians');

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
    return status == null || status.isEmpty ? 'Reported' : status;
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
      case 'Recovered':
        return const Color(0xFFE5F4EC);
      case 'Treatment':
        return const Color(0xFFF0EAF8);
      default:
        return const Color(0xFFEDF0F2);
    }
  }

  void showMessage(String message, {bool error = false}) {
    if (!mounted) return;

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(message),
        backgroundColor: error ? Colors.red.shade700 : navy,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // Update rescue status and save history.
  Future<void> updateStatus(String reportId, String status) async {
    try {
      final reportRef = reportsCollection.doc(reportId);
      final historyRef = reportRef.collection('status_history').doc();

      final batch = FirebaseFirestore.instance.batch();

      batch.update(reportRef, {
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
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

      showMessage('Report status updated to $status.');
    } catch (e) {
      showMessage('Could not update status: $e', error: true);
    }
  }

  // Assign a rescuer.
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

      showMessage('$rescuerName assigned successfully!');
    } catch (e) {
      showMessage('Could not assign rescuer: $e', error: true);
    }
  }

  // Assign an approved veterinarian.
  Future<void> assignVeterinarian(
      String reportId,
      String veterinarianId,
      Map<String, dynamic> veterinarian,
      ) async {
    try {
      final veterinarianName =
          veterinarian['name']?.toString() ?? 'Unknown veterinarian';

      await reportsCollection.doc(reportId).update({
        'veterinarianId': veterinarianId,
        'veterinarianName': veterinarianName,
        'veterinarianAssignedAt': FieldValue.serverTimestamp(),
        'updatedAt': FieldValue.serverTimestamp(),
      });

      showMessage('$veterinarianName assigned successfully!');
    } catch (e) {
      showMessage('Could not assign veterinarian: $e', error: true);
    }
  }

  // Dialog to choose an active rescuer.
  void showAssignRescuerDialog(
      String reportId,
      Map<String, dynamic> report,
      ) {
    String? selectedId = report['rescuerId']?.toString();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text('Assign Rescuer'),
              content: SizedBox(
                width: double.maxFinite,
                child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
                  stream: rescuersCollection.snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text('Could not load rescuers.');
                    }

                    if (snapshot.connectionState ==
                        ConnectionState.waiting) {
                      return const Center(
                        child: CircularProgressIndicator(color: teal),
                      );
                    }

                    final rescuers = (snapshot.data?.docs ?? [])
                        .where((doc) => doc.data()['active'] == true)
                        .toList();

                    if (rescuers.isEmpty) {
                      return const Text('No active rescuers found.');
                    }

                    return DropdownButtonFormField<String>(
                      initialValue: rescuers.any((doc) => doc.id == selectedId)
                          ? selectedId
                          : null,
                      isExpanded: true,
                      decoration: const InputDecoration(
                        labelText: 'Select rescuer',
                      ),
                      items: rescuers.map((doc) {
                        return DropdownMenuItem<String>(
                          value: doc.id,
                          child: Text(
                            doc.data()['name']?.toString() ?? 'Unknown',
                          ),
                        );
                      }).toList(),
                      onChanged: (value) {
                        setDialogState(() => selectedId = value);
                      },
                    );
                  },
                ),
              ),
              actions: [
                TextButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  onPressed: () async {
                    if (selectedId == null) return;

                    final selectedDoc =
                    await rescuersCollection.doc(selectedId).get();

                    if (!dialogContext.mounted) return;

                    if (!selectedDoc.exists ||
                        selectedDoc.data() == null ||
                        selectedDoc.data()!['active'] != true) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text('Please select an active rescuer.'),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);

                    await assignRescuer(
                      reportId,
                      selectedDoc.id,
                      selectedDoc.data()!,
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

  // Dialog to choose an approved veterinarian.
  void showAssignVeterinarianDialog(
      String reportId,
      Map<String, dynamic> report,
      ) {
    String? selectedId = report['veterinarianId']?.toString();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Assign Veterinarian',
                style: TextStyle(
                  color: navy,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SizedBox(
                width: double.maxFinite,
                child: StreamBuilder<
                    QuerySnapshot<Map<String, dynamic>>>(
                  stream: veterinariansCollection
                      .where('status', isEqualTo: 'approved')
                      .where('role', isEqualTo: 'veterinarian')
                      .snapshots(),
                  builder: (context, snapshot) {
                    if (snapshot.hasError) {
                      return const Text(
                        'Could not load approved veterinarians.',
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

                    final veterinarians = snapshot.data?.docs ?? [];

                    if (veterinarians.isEmpty) {
                      return const Padding(
                        padding: EdgeInsets.all(12),
                        child: Text(
                          'No approved veterinarians found. '
                              'Approve a veterinarian first.',
                          textAlign: TextAlign.center,
                        ),
                      );
                    }

                    return Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Text(
                          'Choose an approved veterinarian:',
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 13,
                          ),
                        ),
                        const SizedBox(height: 12),
                        DropdownButtonFormField<String>(
                          initialValue:
                          veterinarians.any((doc) => doc.id == selectedId)
                              ? selectedId
                              : null,
                          isExpanded: true,
                          decoration: InputDecoration(
                            hintText: 'Select veterinarian',
                            prefixIcon: const Icon(
                              Icons.medical_services_outlined,
                              color: teal,
                            ),
                            border: OutlineInputBorder(
                              borderRadius: BorderRadius.circular(12),
                            ),
                          ),
                          items: veterinarians.map((doc) {
                            final data = doc.data();
                            final name =
                                data['name']?.toString() ?? 'Unknown';

                            final clinic =
                                data['clinicName']?.toString() ?? '';

                            return DropdownMenuItem<String>(
                              value: doc.id,
                              child: Text(
                                clinic.isEmpty ? name : '$name - $clinic',
                                overflow: TextOverflow.ellipsis,
                              ),
                            );
                          }).toList(),
                          onChanged: (value) {
                            setDialogState(() {
                              selectedId = value;
                            });
                          },
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Only approved veterinarian accounts are shown.',
                          style: TextStyle(
                            color: textGrey,
                            fontSize: 11,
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
                  child: const Text('Cancel'),
                ),
                ElevatedButton(
                  style: ElevatedButton.styleFrom(
                    backgroundColor: teal,
                    foregroundColor: Colors.white,
                  ),
                  onPressed: () async {
                    if (selectedId == null) {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Please select a veterinarian first.',
                          ),
                        ),
                      );
                      return;
                    }

                    final selectedDoc =
                    await veterinariansCollection.doc(selectedId).get();

                    if (!dialogContext.mounted) return;

                    if (!selectedDoc.exists ||
                        selectedDoc.data() == null ||
                        selectedDoc.data()!['status'] != 'approved' ||
                        selectedDoc.data()!['role'] != 'veterinarian') {
                      ScaffoldMessenger.of(dialogContext).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'This veterinarian is not approved. '
                                'Please select another.',
                          ),
                        ),
                      );
                      return;
                    }

                    Navigator.pop(dialogContext);

                    await assignVeterinarian(
                      reportId,
                      selectedDoc.id,
                      selectedDoc.data()!,
                    );
                  },
                  child: const Text('Assign Veterinarian'),
                ),
              ],
            );
          },
        );
      },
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
      child: const Icon(Icons.pets, color: teal, size: 31),
    );
  }

  // Display animal photo.
  Widget reportImage(
      Map<String, dynamic> report, {
        double height = 68,
        double width = 68,
      }) {
    final imageBase64 = report['imageBase64']?.toString() ?? '';

    if (imageBase64.trim().isNotEmpty) {
      try {
        final encoded = imageBase64.contains(',')
            ? imageBase64.substring(imageBase64.indexOf(',') + 1)
            : imageBase64;

        final bytes = base64Decode(
          encoded.replaceAll(RegExp(r'\s+'), ''),
        );

        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: Image.memory(
            bytes,
            height: height,
            width: width,
            fit: BoxFit.cover,
            errorBuilder: (_, __, ___) =>
                imagePlaceholder(height, width),
          ),
        );
      } catch (_) {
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
        errorBuilder: (_, __, ___) =>
            imagePlaceholder(height, width),
      ),
    );
  }

  Widget statusBadge(String status) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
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

  String formatDateTime(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();

      final day = date.day.toString().padLeft(2, '0');
      final month = date.month.toString().padLeft(2, '0');
      final hour = date.hour.toString().padLeft(2, '0');
      final minute = date.minute.toString().padLeft(2, '0');

      return '$day/$month/${date.year} at $hour:$minute';
    }

    return 'Time not available';
  }

  // Rescue history timeline.
  Widget buildProgressTimeline(
      String reportId,
      String currentStatus,
      ) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: reportsCollection
          .doc(reportId)
          .collection('status_history')
          .orderBy('changedAt')
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Could not load rescue history.');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(
            child: CircularProgressIndicator(color: teal),
          );
        }

        final history = snapshot.data?.docs ?? [];

        if (history.isEmpty) {
          return Text(
            'Current status: $currentStatus\n'
                'Status history will appear here when an update is made.',
            style: const TextStyle(
              color: textGrey,
              fontSize: 12,
              height: 1.6,
            ),
          );
        }

        return Column(
          children: history.map((doc) {
            final entry = doc.data();
            final status = entry['status']?.toString() ?? 'Unknown';
            final note = entry['note']?.toString() ?? '';

            return Padding(
              padding: const EdgeInsets.only(bottom: 14),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Icon(
                    Icons.check_circle,
                    color: statusColor(status),
                    size: 20,
                  ),
                  const SizedBox(width: 10),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          status,
                          style: TextStyle(
                            color: statusColor(status),
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        if (note.isNotEmpty)
                          Text(
                            note,
                            style: const TextStyle(
                              color: textGrey,
                              fontSize: 11,
                            ),
                          ),
                        Text(
                          formatDateTime(entry['changedAt']),
                          style: const TextStyle(
                            color: textGrey,
                            fontSize: 10,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            );
          }).toList(),
        );
      },
    );
  }

  // Report details and assignment controls.
  void showReportDetails(
      String reportId,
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

    final rescuerName =
        report['rescuerName']?.toString() ?? '';

    final veterinarianName =
        report['veterinarianName']?.toString() ?? '';

    final reportDate = formatDate(
      report['createdAt'] ?? report['timestamp'] ?? report['date'],
    );

    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: Colors.transparent,
      builder: (sheetContext) {
        return Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(sheetContext).size.height * 0.9,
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
                detailRow(Icons.tag, 'Report ID: $reportId'),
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
                detailRow(
                  Icons.medical_services_outlined,
                  'Assigned veterinarian: ${veterinarianName.isEmpty ? 'Not assigned' : veterinarianName}',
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
                buildProgressTimeline(reportId, status),
                const SizedBox(height: 18),

                // Assign or change rescuer.
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      showAssignRescuerDialog(reportId, report);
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
                    ),
                  ),
                ),
                const SizedBox(height: 10),

                // Assign or change veterinarian.
                SizedBox(
                  width: double.infinity,
                  child: ElevatedButton.icon(
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      showAssignVeterinarianDialog(reportId, report);
                    },
                    icon: const Icon(Icons.medical_services_outlined),
                    label: Text(
                      veterinarianName.isEmpty
                          ? 'Assign Veterinarian'
                          : 'Change Veterinarian',
                    ),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: navy,
                      foregroundColor: Colors.white,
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
                  final isCurrent = newStatus == status;

                  return Padding(
                    padding: const EdgeInsets.only(bottom: 8),
                    child: SizedBox(
                      width: double.infinity,
                      child: OutlinedButton(
                        onPressed: isCurrent
                            ? null
                            : () {
                          Navigator.pop(sheetContext);
                          updateStatus(reportId, newStatus);
                        },
                        style: OutlinedButton.styleFrom(
                          foregroundColor: statusColor(newStatus),
                          side: BorderSide(
                            color: statusColor(newStatus),
                          ),
                        ),
                        child: Text(
                          isCurrent
                              ? '$newStatus (Current)'
                              : 'Set status: $newStatus',
                        ),
                      ),
                    ),
                  );
                }),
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
      String reportId,
      Map<String, dynamic> report,
      ) {
    final animalType =
        report['animalType']?.toString() ?? 'Unknown animal';
    final condition =
        report['condition']?.toString() ?? 'Not specified';
    final location =
        report['location']?.toString() ?? 'Location not provided';
    final status = reportStatus(report);

    final rescuerName = report['rescuerName']?.toString() ?? '';
    final veterinarianName =
        report['veterinarianName']?.toString() ?? '';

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
        onTap: () => showReportDetails(reportId, report),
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
                      'ID: $reportId',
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
                    if (rescuerName.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Rescuer: $rescuerName',
                        style: const TextStyle(
                          color: teal,
                          fontSize: 11,
                        ),
                      ),
                    ],
                    if (veterinarianName.isNotEmpty) ...[
                      const SizedBox(height: 4),
                      Text(
                        'Vet: $veterinarianName',
                        style: const TextStyle(
                          color: navy,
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
                  separatorBuilder: (_, __) => const SizedBox(width: 8),
                  itemBuilder: (context, index) {
                    final filter = filters[index];
                    final isSelected = selectedFilter == filter;

                    return ChoiceChip(
                      label: Text(filter),
                      selected: isSelected,
                      onSelected: (_) {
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
