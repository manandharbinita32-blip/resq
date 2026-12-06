
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../role_selection_screen.dart';

const Color vetGreen = Color(0xFF397D83);
const Color vetDark = Color(0xFF245A5E);
const Color vetBackground = Color(0xFFF8F6F1);
const Color vetInk = Color(0xFF252923);
const Color vetMuted = Color(0xFF85877F);
const Color vetCard = Colors.white;

class VeterinaryDashboard extends StatefulWidget {
  const VeterinaryDashboard({super.key});

  @override
  State<VeterinaryDashboard> createState() =>
      _VeterinaryDashboardState();
}

class _VeterinaryDashboardState extends State<VeterinaryDashboard> {
  final FirebaseAuth _auth = FirebaseAuth.instance;
  final FirebaseFirestore _firestore = FirebaseFirestore.instance;

  bool _loggingOut = false;

  String get _uid => _auth.currentUser!.uid;

  Future<void> _logout() async {
    setState(() => _loggingOut = true);

    await _auth.signOut();

    if (!mounted) return;

    Navigator.pushAndRemoveUntil(
      context,
      MaterialPageRoute(
        builder: (context) => const RoleSelectionScreen(),
      ),
          (route) => false,
    );
  }

  String _formatDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }
    return 'Not available';
  }

  Widget _animalImage(Map<String, dynamic> data, {double height = 170}) {
    final base64Image = data['imageBase64']?.toString() ?? '';

    if (base64Image.isNotEmpty) {
      try {
        final Uint8List bytes = base64Decode(base64Image);

        return Image.memory(
          bytes,
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (context, error, stackTrace) =>
              _imagePlaceholder(height),
        );
      } catch (_) {
        return _imagePlaceholder(height);
      }
    }

    final imageUrl = data['imageUrl'] ??
        data['photoUrl'] ??
        data['imageURL'] ??
        data['image'];

    if (imageUrl != null && imageUrl.toString().isNotEmpty) {
      return Image.network(
        imageUrl.toString(),
        height: height,
        width: double.infinity,
        fit: BoxFit.cover,
        errorBuilder: (context, error, stackTrace) =>
            _imagePlaceholder(height),
      );
    }

    return _imagePlaceholder(height);
  }

  Widget _imagePlaceholder(double height) {
    return Container(
      height: height,
      width: double.infinity,
      color: const Color(0xFFE8EFEC),
      child: const Icon(
        Icons.pets,
        size: 55,
        color: vetGreen,
      ),
    );
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'Under Treatment':
        return Colors.orange;
      case 'Recovering':
        return Colors.blue;
      case 'Treatment Complete':
        return Colors.green;
      default:
        return vetGreen;
    }
  }

  Future<void> _showTreatmentDialog(
      String reportId,
      Map<String, dynamic> report,
      String veterinarianName,
      ) async {
    final diagnosisController = TextEditingController(
      text: report['diagnosis']?.toString() ?? '',
    );

    final notesController = TextEditingController(
      text: report['treatmentNotes']?.toString() ?? '',
    );

    String selectedStatus =
        report['treatmentStatus']?.toString() ?? 'Not Started';

    final formKey = GlobalKey<FormState>();
    bool saving = false;

    await showDialog(
      context: context,
      barrierDismissible: false,
      builder: (dialogContext) {
        return StatefulBuilder(
          builder: (context, setDialogState) {
            return AlertDialog(
              title: const Text(
                'Update Treatment',
                style: TextStyle(
                  color: vetDark,
                  fontWeight: FontWeight.bold,
                ),
              ),
              content: SingleChildScrollView(
                child: Form(
                  key: formKey,
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      TextFormField(
                        controller: diagnosisController,
                        maxLines: 2,
                        decoration: const InputDecoration(
                          labelText: 'Diagnosis',
                          hintText: 'Enter animal diagnosis',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter a diagnosis';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      TextFormField(
                        controller: notesController,
                        maxLines: 4,
                        decoration: const InputDecoration(
                          labelText: 'Treatment Notes',
                          hintText: 'Describe treatment and care',
                          border: OutlineInputBorder(),
                        ),
                        validator: (value) {
                          if (value == null || value.trim().isEmpty) {
                            return 'Please enter treatment notes';
                          }
                          return null;
                        },
                      ),
                      const SizedBox(height: 16),
                      DropdownButtonFormField<String>(
                        initialValue: selectedStatus,
                        decoration: const InputDecoration(
                          labelText: 'Treatment Status',
                          border: OutlineInputBorder(),
                        ),
                        items: const [
                          DropdownMenuItem(
                            value: 'Not Started',
                            child: Text('Not Started'),
                          ),
                          DropdownMenuItem(
                            value: 'Under Treatment',
                            child: Text('Under Treatment'),
                          ),
                          DropdownMenuItem(
                            value: 'Recovering',
                            child: Text('Recovering'),
                          ),
                          DropdownMenuItem(
                            value: 'Treatment Complete',
                            child: Text('Treatment Complete'),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            setDialogState(() {
                              selectedStatus = value;
                            });
                          }
                        },
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                TextButton(
                  onPressed: saving
                      ? null
                      : () => Navigator.pop(dialogContext),
                  child: const Text('Cancel'),
                ),
                FilledButton(
                  style: FilledButton.styleFrom(
                    backgroundColor: vetGreen,
                  ),
                  onPressed: saving
                      ? null
                      : () async {
                    if (!formKey.currentState!.validate()) {
                      return;
                    }

                    setDialogState(() => saving = true);

                    try {
                      final diagnosis =
                      diagnosisController.text.trim();
                      final notes = notesController.text.trim();

                      final reportRef = _firestore
                          .collection('animal_reports')
                          .doc(reportId);

                      final updateData = {
                        'diagnosis': diagnosis,
                        'treatmentNotes': notes,
                        'treatmentStatus': selectedStatus,
                        'treatmentUpdatedAt':
                        FieldValue.serverTimestamp(),
                      };

                      await reportRef.update(updateData);

                      await reportRef
                          .collection('treatment_history')
                          .add({
                        'veterinarianId': _uid,
                        'veterinarianName': veterinarianName,
                        'diagnosis': diagnosis,
                        'treatmentNotes': notes,
                        'treatmentStatus': selectedStatus,
                        'createdAt': FieldValue.serverTimestamp(),
                      });

                      if (!mounted) return;

                      Navigator.pop(dialogContext);

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        const SnackBar(
                          content: Text(
                            'Treatment update saved successfully.',
                          ),
                          backgroundColor: Colors.green,
                        ),
                      );
                    } catch (e) {
                      setDialogState(() => saving = false);

                      ScaffoldMessenger.of(this.context).showSnackBar(
                        SnackBar(
                          content: Text(
                            'Could not save treatment: $e',
                          ),
                          backgroundColor: Colors.red,
                        ),
                      );
                    }
                  },
                  child: saving
                      ? const SizedBox(
                    height: 18,
                    width: 18,
                    child: CircularProgressIndicator(
                      strokeWidth: 2,
                      color: Colors.white,
                    ),
                  )
                      : const Text('Save Update'),
                ),
              ],
            );
          },
        );
      },
    );

    diagnosisController.dispose();
    notesController.dispose();
  }

  void _showReportDetails(
      String reportId,
      Map<String, dynamic> report,
      String veterinarianName,
      ) {
    showModalBottomSheet(
      context: context,
      isScrollControlled: true,
      backgroundColor: vetBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(24),
        ),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.55,
          builder: (context, scrollController) {
            final treatmentStatus =
                report['treatmentStatus']?.toString() ?? 'Not Started';

            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: Container(
                    height: 5,
                    width: 45,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(16),
                  child: _animalImage(report, height: 210),
                ),
                const SizedBox(height: 20),
                Text(
                  report['animalType']?.toString() ?? 'Animal',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: vetInk,
                  ),
                ),
                const SizedBox(height: 12),
                _detailRow(
                  Icons.health_and_safety_outlined,
                  'Condition',
                  report['condition']?.toString() ?? 'Not specified',
                ),
                _detailRow(
                  Icons.location_on_outlined,
                  'Location',
                  report['location']?.toString() ?? 'Not specified',
                ),
                _detailRow(
                  Icons.calendar_today_outlined,
                  'Reported',
                  _formatDate(report['createdAt']),
                ),
                _detailRow(
                  Icons.description_outlined,
                  'Description',
                  report['description']?.toString() ?? 'No description',
                ),
                const Divider(height: 30),
                const Text(
                  'Treatment Information',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: vetDark,
                  ),
                ),
                const SizedBox(height: 12),
                _detailRow(
                  Icons.medical_information_outlined,
                  'Diagnosis',
                  report['diagnosis']?.toString() ?? 'Not added yet',
                ),
                _detailRow(
                  Icons.notes,
                  'Treatment Notes',
                  report['treatmentNotes']?.toString() ?? 'Not added yet',
                ),
                _detailRow(
                  Icons.monitor_heart_outlined,
                  'Treatment Status',
                  treatmentStatus,
                ),
                const SizedBox(height: 20),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: vetGreen,
                    ),
                    onPressed: () {
                      Navigator.pop(sheetContext);
                      _showTreatmentDialog(
                        reportId,
                        report,
                        veterinarianName,
                      );
                    },
                    icon: const Icon(Icons.edit_note),
                    label: const Text(
                      'Update Treatment',
                      style: TextStyle(fontWeight: FontWeight.bold),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                const Text(
                  'Treatment History',
                  style: TextStyle(
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                    color: vetDark,
                  ),
                ),
                const SizedBox(height: 10),
                _buildTreatmentHistory(reportId),
                const SizedBox(height: 25),
              ],
            );
          },
        );
      },
    );
  }

  Widget _buildTreatmentHistory(String reportId) {
    return StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
      stream: _firestore
          .collection('animal_reports')
          .doc(reportId)
          .collection('treatment_history')
          .orderBy('createdAt', descending: true)
          .snapshots(),
      builder: (context, snapshot) {
        if (snapshot.hasError) {
          return const Text('Unable to load treatment history.');
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Center(child: CircularProgressIndicator());
        }

        final history = snapshot.data?.docs ?? [];

        if (history.isEmpty) {
          return const Text(
            'No treatment updates have been recorded yet.',
            style: TextStyle(color: vetMuted),
          );
        }

        return Column(
          children: history.map((document) {
            final data = document.data();

            return Container(
              width: double.infinity,
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: vetCard,
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['treatmentStatus']?.toString() ?? 'Update',
                    style: const TextStyle(
                      fontWeight: FontWeight.bold,
                      color: vetGreen,
                    ),
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Diagnosis: ${data['diagnosis'] ?? 'Not provided'}',
                  ),
                  const SizedBox(height: 4),
                  Text(
                    'Notes: ${data['treatmentNotes'] ?? 'Not provided'}',
                  ),
                  const SizedBox(height: 6),
                  Text(
                    'Updated by: ${data['veterinarianName'] ?? 'Veterinarian'}',
                    style: const TextStyle(
                      color: vetMuted,
                      fontSize: 12,
                    ),
                  ),
                  Text(
                    _formatDate(data['createdAt']),
                    style: const TextStyle(
                      color: vetMuted,
                      fontSize: 12,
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

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: vetGreen, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: vetMuted,
                    fontSize: 12,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value,
                  style: const TextStyle(
                    color: vetInk,
                    fontSize: 14,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _reportCard(
      String reportId,
      Map<String, dynamic> report,
      String veterinarianName,
      ) {
    final status =
        report['treatmentStatus']?.toString() ?? 'Not Started';

    return Card(
      color: vetCard,
      elevation: 1,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(17),
      ),
      clipBehavior: Clip.antiAlias,
      child: InkWell(
        onTap: () => _showReportDetails(
          reportId,
          report,
          veterinarianName,
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            _animalImage(report, height: 155),
            Padding(
              padding: const EdgeInsets.all(15),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Expanded(
                        child: Text(
                          report['animalType']?.toString() ?? 'Animal',
                          style: const TextStyle(
                            fontSize: 18,
                            fontWeight: FontWeight.bold,
                            color: vetInk,
                          ),
                        ),
                      ),
                      Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 11,
                          vertical: 6,
                        ),
                        decoration: BoxDecoration(
                          color: _statusColor(status).withValues(alpha: 0.12),
                          borderRadius: BorderRadius.circular(20),
                        ),
                        child: Text(
                          status,
                          style: TextStyle(
                            color: _statusColor(status),
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 10),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        size: 17,
                        color: vetGreen,
                      ),
                      const SizedBox(width: 5),
                      Expanded(
                        child: Text(
                          report['location']?.toString() ??
                              'Location not available',
                          style: const TextStyle(
                            color: vetMuted,
                            fontSize: 13,
                          ),
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Condition: ${report['condition'] ?? 'Not specified'}',
                    style: const TextStyle(
                      color: vetInk,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Reported: ${_formatDate(report['createdAt'])}',
                    style: const TextStyle(
                      color: vetMuted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'View Details',
                        style: TextStyle(
                          color: vetGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 5),
                      Icon(
                        Icons.arrow_forward,
                        color: vetGreen,
                        size: 17,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final veterinarianStream = _firestore
        .collection('veterinarians')
        .doc(_uid)
        .snapshots();

    final reportsStream = _firestore
        .collection('animal_reports')
        .where('veterinarianId', isEqualTo: _uid)
        .snapshots();

    return StreamBuilder<DocumentSnapshot<Map<String, dynamic>>>(
      stream: veterinarianStream,
      builder: (context, vetSnapshot) {
        final veterinarianData = vetSnapshot.data?.data() ?? {};
        final veterinarianName =
            veterinarianData['name']?.toString() ?? 'Veterinarian';
        final clinicName =
            veterinarianData['clinicName']?.toString() ?? 'ResQ Veterinary';

        return Scaffold(
          backgroundColor: vetBackground,
          appBar: AppBar(
            backgroundColor: vetGreen,
            foregroundColor: Colors.white,
            automaticallyImplyLeading: false,
            title: const Text(
              'Veterinary Dashboard',
              style: TextStyle(fontWeight: FontWeight.bold),
            ),
            actions: [
              IconButton(
                tooltip: 'Logout',
                onPressed: _loggingOut ? null : _logout,
                icon: _loggingOut
                    ? const SizedBox(
                  height: 20,
                  width: 20,
                  child: CircularProgressIndicator(
                    color: Colors.white,
                    strokeWidth: 2,
                  ),
                )
                    : const Icon(Icons.logout),
              ),
            ],
          ),
          body: vetSnapshot.hasError
              ? const Center(
            child: Text('Unable to load veterinarian profile.'),
          )
              : vetSnapshot.connectionState == ConnectionState.waiting
              ? const Center(child: CircularProgressIndicator())
              : StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
            stream: reportsStream,
            builder: (context, reportSnapshot) {
              if (reportSnapshot.hasError) {
                return Center(
                  child: Padding(
                    padding: const EdgeInsets.all(24),
                    child: Text(
                      'Unable to load assigned reports.\n\n'
                          '${reportSnapshot.error}',
                      textAlign: TextAlign.center,
                    ),
                  ),
                );
              }

              if (reportSnapshot.connectionState ==
                  ConnectionState.waiting) {
                return const Center(
                  child: CircularProgressIndicator(
                    color: vetGreen,
                  ),
                );
              }

              final reports = reportSnapshot.data?.docs ?? [];

              final pendingCount = reports.where((document) {
                final status = document.data()['treatmentStatus']
                    ?.toString();
                return status != 'Treatment Complete';
              }).length;

              final completedCount = reports.length - pendingCount;

              return ListView(
                padding: const EdgeInsets.all(18),
                children: [
                  Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: vetGreen,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const Icon(
                          Icons.medical_services_outlined,
                          color: Colors.white,
                          size: 32,
                        ),
                        const SizedBox(height: 12),
                        Text(
                          'Namaste, $veterinarianName',
                          style: const TextStyle(
                            color: Colors.white,
                            fontSize: 21,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        const SizedBox(height: 5),
                        Text(
                          clinicName,
                          style: const TextStyle(
                            color: Colors.white70,
                            fontSize: 14,
                          ),
                        ),
                        const SizedBox(height: 12),
                        const Text(
                          'Manage your assigned animal cases and provide treatment updates.',
                          style: TextStyle(
                            color: Colors.white,
                            height: 1.4,
                          ),
                        ),
                      ],
                    ),
                  ),
                  const SizedBox(height: 20),
                  const Text(
                    'Your Case Summary',
                    style: TextStyle(
                      color: vetInk,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Row(
                    children: [
                      Expanded(
                        child: _summaryCard(
                          'Total Cases',
                          reports.length.toString(),
                          Icons.assignment_outlined,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _summaryCard(
                          'In Progress',
                          pendingCount.toString(),
                          Icons.medical_services_outlined,
                        ),
                      ),
                      const SizedBox(width: 10),
                      Expanded(
                        child: _summaryCard(
                          'Completed',
                          completedCount.toString(),
                          Icons.check_circle_outline,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 25),
                  const Text(
                    'Assigned Animal Cases',
                    style: TextStyle(
                      color: vetInk,
                      fontSize: 19,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 5),
                  const Text(
                    'Reports assigned to your veterinary account.',
                    style: TextStyle(
                      color: vetMuted,
                      fontSize: 13,
                    ),
                  ),
                  const SizedBox(height: 15),
                  if (reports.isEmpty)
                    Container(
                      padding: const EdgeInsets.all(25),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Column(
                        children: [
                          Icon(
                            Icons.pets,
                            color: vetGreen,
                            size: 45,
                          ),
                          SizedBox(height: 12),
                          Text(
                            'No assigned cases yet',
                            style: TextStyle(
                              fontWeight: FontWeight.bold,
                              fontSize: 16,
                              color: vetInk,
                            ),
                          ),
                          SizedBox(height: 6),
                          Text(
                            'Animal reports assigned to you will appear here.',
                            textAlign: TextAlign.center,
                            style: TextStyle(color: vetMuted),
                          ),
                        ],
                      ),
                    )
                  else
                    ...reports.map(
                          (document) => _reportCard(
                        document.id,
                        document.data(),
                        veterinarianName,
                      ),
                    ),
                ],
              );
            },
          ),
        );
      },
    );
  }

  Widget _summaryCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 16,
        horizontal: 8,
      ),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
      ),
      child: Column(
        children: [
          Icon(icon, color: vetGreen, size: 24),
          const SizedBox(height: 9),
          Text(
            value,
            style: const TextStyle(
              color: vetInk,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: vetMuted,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
