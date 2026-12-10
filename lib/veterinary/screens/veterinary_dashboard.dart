
import 'dart:convert';
import 'dart:typed_data';

import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

import '../../role_selection_screen.dart';

// ======================================================
// RESQ VETERINARY THEME
// ======================================================

const Color vetGreen = Color(0xFF185B45);
const Color vetDark = Color(0xFF123F33);
const Color vetTeal = Color(0xFF397D83);
const Color vetBackground = Color(0xFFF3F6F3);
const Color vetInk = Color(0xFF24352D);
const Color vetMuted = Color(0xFF7B8981);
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

  int _selectedIndex = 0;
  bool _loggingOut = false;

  String _searchQuery = '';
  String _selectedFilter = 'All';

  String get _uid => _auth.currentUser!.uid;

  // ======================================================
  // LOGOUT
  // ======================================================

  Future<void> _logout() async {
    setState(() => _loggingOut = true);

    try {
      await _auth.signOut();

      if (!mounted) return;

      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const RoleSelectionScreen(),
        ),
            (route) => false,
      );
    } catch (e) {
      if (!mounted) return;

      setState(() => _loggingOut = false);

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Logout failed: $e'),
          backgroundColor: Colors.red,
        ),
      );
    }
  }

  // ======================================================
  // BACK BUTTON
  // ======================================================

  void _goBack() {
    if (Navigator.canPop(context)) {
      Navigator.pop(context);
    } else {
      Navigator.pushAndRemoveUntil(
        context,
        MaterialPageRoute(
          builder: (_) => const RoleSelectionScreen(),
        ),
            (route) => false,
      );
    }
  }

  // ======================================================
  // DATE FORMAT
  // ======================================================

  String _formatDate(dynamic value) {
    if (value is Timestamp) {
      final date = value.toDate();
      return '${date.day}/${date.month}/${date.year}';
    }

    return 'Not available';
  }

  // ======================================================
  // ANIMAL IMAGE
  // ======================================================

  Widget _animalImage(
      Map<String, dynamic> data, {
        double height = 160,
      }) {
    final base64Image =
        data['imageBase64']?.toString() ?? '';

    if (base64Image.isNotEmpty) {
      try {
        final Uint8List bytes = base64Decode(base64Image);

        return Image.memory(
          bytes,
          height: height,
          width: double.infinity,
          fit: BoxFit.cover,
          errorBuilder: (_, __, ___) => _imagePlaceholder(height),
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
        errorBuilder: (_, __, ___) => _imagePlaceholder(height),
      );
    }

    return _imagePlaceholder(height);
  }

  Widget _imagePlaceholder(double height) {
    return Container(
      height: height,
      width: double.infinity,
      color: const Color(0xFFE7F0EA),
      child: const Icon(
        Icons.pets,
        size: 55,
        color: vetGreen,
      ),
    );
  }

  // ======================================================
  // STATUS COLOURS
  // ======================================================

  Color _statusColor(String status) {
    switch (status) {
      case 'Under Treatment':
        return Colors.orange.shade800;
      case 'Recovering':
        return Colors.blue.shade700;
      case 'Treatment Complete':
        return Colors.green.shade700;
      case 'Not Started':
        return Colors.grey.shade700;
      default:
        return vetTeal;
    }
  }

  // ======================================================
  // SUMMARY CARD
  // ======================================================

  Widget _summaryCard(
      String title,
      String value,
      IconData icon,
      Color color,
      ) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: vetCard,
        borderRadius: BorderRadius.circular(17),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.035),
            blurRadius: 10,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 34,
            width: 34,
            decoration: BoxDecoration(
              color: color.withValues(alpha: 0.12),
              borderRadius: BorderRadius.circular(12),
            ),
            child: Icon(icon, color: color, size: 21),
          ),
          const SizedBox(height: 9),
          Text(
            value,
            style: const TextStyle(
              fontSize: 23,
              fontWeight: FontWeight.bold,
              color: vetInk,
            ),
          ),
          const SizedBox(height: 4),
          Text(
            title,
            style: const TextStyle(
              color: vetMuted,
              fontSize: 12,
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // TREATMENT UPDATE DIALOG
  // ======================================================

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

    const statuses = [
      'Not Started',
      'Under Treatment',
      'Recovering',
      'Treatment Complete',
    ];

    String selectedStatus = statuses.contains(report['treatmentStatus'])
        ? report['treatmentStatus'].toString()
        : 'Not Started';

    final formKey = GlobalKey<FormState>();
    bool saving = false;

    try {
      await showDialog<void>(
        context: context,
        barrierDismissible: false,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return AlertDialog(
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: const Text(
                  'Update Animal Treatment',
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
                      children: [
                        TextFormField(
                          controller: diagnosisController,
                          maxLines: 2,
                          decoration: const InputDecoration(
                            labelText: 'Diagnosis',
                            prefixIcon: Icon(Icons.medical_information),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter a diagnosis';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        TextFormField(
                          controller: notesController,
                          maxLines: 4,
                          decoration: const InputDecoration(
                            labelText: 'Treatment Notes',
                            prefixIcon: Icon(Icons.notes),
                            border: OutlineInputBorder(),
                          ),
                          validator: (value) {
                            if (value == null || value.trim().isEmpty) {
                              return 'Enter treatment notes';
                            }
                            return null;
                          },
                        ),
                        const SizedBox(height: 15),
                        DropdownButtonFormField<String>(
                          initialValue: selectedStatus,
                          decoration: const InputDecoration(
                            labelText: 'Treatment Status',
                            prefixIcon: Icon(Icons.monitor_heart),
                            border: OutlineInputBorder(),
                          ),
                          items: statuses.map((status) {
                            return DropdownMenuItem<String>(
                              value: status,
                              child: Text(status),
                            );
                          }).toList(),
                          onChanged: saving
                              ? null
                              : (value) {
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

                      setDialogState(() {
                        saving = true;
                      });

                      try {
                        final diagnosis =
                        diagnosisController.text.trim();
                        final notes = notesController.text.trim();

                        final reportRef = _firestore
                            .collection('animal_reports')
                            .doc(reportId);

                        final historyRef = reportRef
                            .collection('treatment_history')
                            .doc();

                        // Commit the report and history together.
                        final batch = _firestore.batch();

                        batch.update(reportRef, {
                          'diagnosis': diagnosis,
                          'treatmentNotes': notes,
                          'treatmentStatus': selectedStatus,
                          'treatmentUpdatedAt':
                          FieldValue.serverTimestamp(),
                        });

                        batch.set(historyRef, {
                          'veterinarianId': _uid,
                          'veterinarianName': veterinarianName,
                          'diagnosis': diagnosis,
                          'treatmentNotes': notes,
                          'treatmentStatus': selectedStatus,
                          'createdAt': FieldValue.serverTimestamp(),
                        });

                        await batch.commit();

                        if (!dialogContext.mounted) return;
                        Navigator.pop(dialogContext);

                        if (!mounted) return;
                        ScaffoldMessenger.of(context).showSnackBar(
                          const SnackBar(
                            content: Text(
                              'Treatment updated successfully.',
                            ),
                            backgroundColor: Colors.green,
                          ),
                        );
                      } catch (e) {
                        if (!dialogContext.mounted) return;
                        setDialogState(() {
                          saving = false;
                        });

                        ScaffoldMessenger.of(context).showSnackBar(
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
    } finally {
      diagnosisController.dispose();
      notesController.dispose();
    }
  }

  // ======================================================
  // DETAIL ROW
  // ======================================================

  Widget _detailRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 14),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: vetTeal, size: 21),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: vetMuted,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 14,
                    color: vetInk,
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

  // ======================================================
  // TREATMENT HISTORY
  // ======================================================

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
          return const Text(
            'Unable to load treatment history.',
            style: TextStyle(color: Colors.red),
          );
        }

        if (snapshot.connectionState == ConnectionState.waiting) {
          return const Padding(
            padding: EdgeInsets.all(15),
            child: Center(
              child: CircularProgressIndicator(color: vetGreen),
            ),
          );
        }

        final history = snapshot.data?.docs ?? [];

        if (history.isEmpty) {
          return const Text(
            'No treatment updates recorded yet.',
            style: TextStyle(color: vetMuted),
          );
        }

        return Column(
          children: history.map((document) {
            final data = document.data();

            return Container(
              margin: const EdgeInsets.only(bottom: 10),
              padding: const EdgeInsets.all(14),
              decoration: BoxDecoration(
                color: const Color(0xFFF2F7F3),
                borderRadius: BorderRadius.circular(14),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    data['treatmentStatus']?.toString() ?? 'Update',
                    style: const TextStyle(
                      color: vetGreen,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  const SizedBox(height: 7),
                  Text(
                    'Diagnosis: ${data['diagnosis'] ?? 'Not provided'}',
                  ),
                  const SizedBox(height: 5),
                  Text(
                    'Notes: ${data['treatmentNotes'] ?? 'Not provided'}',
                  ),
                  const SizedBox(height: 7),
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

  // ======================================================
  // REPORT DETAILS
  // ======================================================

  Future<void> _showReportDetails(
      String reportId,
      Map<String, dynamic> report,
      String veterinarianName,
      ) async {
    final shouldUpdate = await showModalBottomSheet<bool>(
      context: context,
      isScrollControlled: true,
      backgroundColor: vetBackground,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(
          top: Radius.circular(25),
        ),
      ),
      builder: (sheetContext) {
        return DraggableScrollableSheet(
          expand: false,
          initialChildSize: 0.85,
          maxChildSize: 0.95,
          minChildSize: 0.55,
          builder: (context, scrollController) {
            return ListView(
              controller: scrollController,
              padding: const EdgeInsets.all(20),
              children: [
                Center(
                  child: Container(
                    width: 45,
                    height: 5,
                    decoration: BoxDecoration(
                      color: Colors.grey.shade400,
                      borderRadius: BorderRadius.circular(10),
                    ),
                  ),
                ),
                const SizedBox(height: 20),
                ClipRRect(
                  borderRadius: BorderRadius.circular(17),
                  child: _animalImage(report, height: 210),
                ),
                const SizedBox(height: 18),
                Text(
                  report['animalType']?.toString() ?? 'Animal',
                  style: const TextStyle(
                    fontSize: 23,
                    fontWeight: FontWeight.bold,
                    color: vetDark,
                  ),
                ),
                const SizedBox(height: 16),
                _detailRow(
                  Icons.health_and_safety,
                  'Condition',
                  report['condition']?.toString() ?? 'Not specified',
                ),
                _detailRow(
                  Icons.location_on,
                  'Location',
                  report['location']?.toString() ?? 'Not specified',
                ),
                _detailRow(
                  Icons.calendar_today,
                  'Reported',
                  _formatDate(report['createdAt']),
                ),
                _detailRow(
                  Icons.description,
                  'Description',
                  report['description']?.toString() ?? 'No description',
                ),
                const Divider(height: 30),
                const Text(
                  'Treatment Information',
                  style: TextStyle(
                    color: vetDark,
                    fontWeight: FontWeight.bold,
                    fontSize: 19,
                  ),
                ),
                const SizedBox(height: 14),
                _detailRow(
                  Icons.medical_information,
                  'Diagnosis',
                  report['diagnosis']?.toString() ?? 'Not added yet',
                ),
                _detailRow(
                  Icons.notes,
                  'Treatment Notes',
                  report['treatmentNotes']?.toString() ?? 'Not added yet',
                ),
                _detailRow(
                  Icons.monitor_heart,
                  'Treatment Status',
                  report['treatmentStatus']?.toString() ?? 'Not Started',
                ),
                SizedBox(
                  height: 52,
                  child: FilledButton.icon(
                    style: FilledButton.styleFrom(
                      backgroundColor: vetGreen,
                    ),
                    onPressed: () {
                      // Return true; the dialog opens after this sheet closes.
                      Navigator.pop(sheetContext, true);
                    },
                    icon: const Icon(Icons.edit_note),
                    label: const Text('Update Treatment'),
                  ),
                ),
                const SizedBox(height: 25),
                const Text(
                  'Treatment History',
                  style: TextStyle(
                    color: vetDark,
                    fontSize: 19,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 12),
                _buildTreatmentHistory(reportId),
                const SizedBox(height: 25),
              ],
            );
          },
        );
      },
    );

    // Wait until the bottom sheet is fully dismissed before showing a dialog.
    if (shouldUpdate == true && mounted) {
      await _showTreatmentDialog(
        reportId,
        report,
        veterinarianName,
      );
    }
  }

  // ======================================================
  // REPORT CARD
  // ======================================================

  Widget _reportCard(
      String reportId,
      Map<String, dynamic> report,
      String veterinarianName,
      ) {
    final status =
        report['treatmentStatus']?.toString() ?? 'Not Started';

    final statusColor = _statusColor(status);

    return Card(
      elevation: 1,
      color: vetCard,
      margin: const EdgeInsets.only(bottom: 15),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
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
            Stack(
              children: [
                _animalImage(report, height: 165),
                Positioned(
                  top: 12,
                  right: 12,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 12,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: statusColor,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      status,
                      style: const TextStyle(
                        color: Colors.white,
                        fontSize: 11,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                ),
              ],
            ),
            Padding(
              padding: const EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    report['animalType']?.toString() ?? 'Animal',
                    style: const TextStyle(
                      fontSize: 18,
                      fontWeight: FontWeight.bold,
                      color: vetInk,
                    ),
                  ),
                  const SizedBox(height: 9),
                  Row(
                    children: [
                      const Icon(
                        Icons.location_on_outlined,
                        color: vetTeal,
                        size: 17,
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
                  const SizedBox(height: 8),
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
                  const SizedBox(height: 14),
                  const Row(
                    mainAxisAlignment: MainAxisAlignment.end,
                    children: [
                      Text(
                        'View Case Details',
                        style: TextStyle(
                          color: vetGreen,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      SizedBox(width: 5),
                      Icon(
                        Icons.arrow_forward,
                        size: 17,
                        color: vetGreen,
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

  // ======================================================
  // SEARCH AND FILTER
  // ======================================================

  List<QueryDocumentSnapshot<Map<String, dynamic>>> _filterReports(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> reports,
      ) {
    return reports.where((document) {
      final data = document.data();

      final animal =
          data['animalType']?.toString().toLowerCase() ?? '';

      final location =
          data['location']?.toString().toLowerCase() ?? '';

      final query = _searchQuery.toLowerCase();

      final matchesSearch =
          animal.contains(query) || location.contains(query);

      final status =
          data['treatmentStatus']?.toString() ?? 'Not Started';

      final matchesFilter =
          _selectedFilter == 'All' || status == _selectedFilter;

      return matchesSearch && matchesFilter;
    }).toList();
  }

  Widget _searchAndFilter() {
    const filters = [
      'All',
      'Not Started',
      'Under Treatment',
      'Recovering',
      'Treatment Complete',
    ];

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextField(
          onChanged: (value) {
            setState(() => _searchQuery = value);
          },
          decoration: InputDecoration(
            hintText: 'Search animal or location...',
            prefixIcon: const Icon(Icons.search, color: vetTeal),
            filled: true,
            fillColor: Colors.white,
            border: OutlineInputBorder(
              borderRadius: BorderRadius.circular(14),
              borderSide: BorderSide.none,
            ),
          ),
        ),
        const SizedBox(height: 12),
        SizedBox(
          height: 42,
          child: ListView.separated(
            scrollDirection: Axis.horizontal,
            itemCount: filters.length,
            separatorBuilder: (_, __) =>
            const SizedBox(width: 8),
            itemBuilder: (context, index) {
              final filter = filters[index];
              final selected = _selectedFilter == filter;

              return ChoiceChip(
                label: Text(filter),
                selected: selected,
                selectedColor: vetGreen,
                backgroundColor: Colors.white,
                labelStyle: TextStyle(
                  color: selected ? Colors.white : vetInk,
                  fontSize: 12,
                  fontWeight: FontWeight.w600,
                ),
                onSelected: (_) {
                  setState(() => _selectedFilter = filter);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  // ======================================================
  // DASHBOARD TAB
  // ======================================================

  Widget _dashboardTab(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> reports,
      String veterinarianName,
      String clinicName,
      ) {
    final inTreatment = reports.where((document) {
      return document.data()['treatmentStatus'] ==
          'Under Treatment';
    }).length;

    final recovering = reports.where((document) {
      return document.data()['treatmentStatus'] == 'Recovering';
    }).length;

    final completed = reports.where((document) {
      return document.data()['treatmentStatus'] ==
          'Treatment Complete';
    }).length;

    final recentReports = [...reports]
      ..sort((a, b) {
        final aDate = a.data()['createdAt'];
        final bDate = b.data()['createdAt'];

        final aTime = aDate is Timestamp
            ? aDate.millisecondsSinceEpoch
            : 0;

        final bTime = bDate is Timestamp
            ? bDate.millisecondsSinceEpoch
            : 0;

        return bTime.compareTo(aTime);
      });

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        Container(
          padding: const EdgeInsets.all(21),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [vetGreen, vetTeal],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.medical_services_outlined,
                color: Colors.white,
                size: 34,
              ),
              const SizedBox(height: 15),
              Text(
                'Namaste, $veterinarianName',
                style: const TextStyle(
                  fontSize: 22,
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              Text(
                clinicName,
                style: const TextStyle(
                  color: Colors.white70,
                  fontSize: 14,
                ),
              ),
              const SizedBox(height: 14),
              const Text(
                'Your care and dedication help animals recover and live healthier lives.',
                style: TextStyle(
                  color: Colors.white,
                  height: 1.5,
                  fontSize: 13,
                ),
              ),
            ],
          ),
        ),
        const SizedBox(height: 24),
        const Text(
          'Case Overview',
          style: TextStyle(
            fontSize: 20,
            fontWeight: FontWeight.bold,
            color: vetInk,
          ),
        ),
        const SizedBox(height: 13),
        GridView.count(
          crossAxisCount: 2,
          shrinkWrap: true,
          physics: const NeverScrollableScrollPhysics(),
          crossAxisSpacing: 12,
          mainAxisSpacing: 12,
          childAspectRatio: 1.05,
          children: [
            _summaryCard(
              'Total Cases',
              reports.length.toString(),
              Icons.assignment_outlined,
              vetTeal,
            ),
            _summaryCard(
              'In Treatment',
              inTreatment.toString(),
              Icons.medical_services_outlined,
              Colors.orange,
            ),
            _summaryCard(
              'Recovering',
              recovering.toString(),
              Icons.favorite_outline,
              Colors.blue,
            ),
            _summaryCard(
              'Completed',
              completed.toString(),
              Icons.check_circle_outline,
              Colors.green,
            ),
          ],
        ),
        const SizedBox(height: 25),
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            const Text(
              'Recent Assigned Cases',
              style: TextStyle(
                fontSize: 19,
                fontWeight: FontWeight.bold,
                color: vetInk,
              ),
            ),
            TextButton(
              onPressed: () {
                setState(() => _selectedIndex = 1);
              },
              child: const Text(
                'View All',
                style: TextStyle(color: vetGreen),
              ),
            ),
          ],
        ),
        const SizedBox(height: 8),
        if (recentReports.isEmpty)
          _emptyState(
            'No assigned cases yet',
            'New animal cases assigned to you will appear here.',
          )
        else
          ...recentReports.take(3).map(
                (document) => _reportCard(
              document.id,
              document.data(),
              veterinarianName,
            ),
          ),
      ],
    );
  }

  // ======================================================
  // MY CASES TAB
  // ======================================================

  Widget _casesTab(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> reports,
      String veterinarianName,
      ) {
    final filteredReports = _filterReports(reports);

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'My Animal Cases',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: vetDark,
          ),
        ),
        const SizedBox(height: 5),
        const Text(
          'Search and manage your assigned animal reports.',
          style: TextStyle(color: vetMuted, fontSize: 13),
        ),
        const SizedBox(height: 18),
        _searchAndFilter(),
        const SizedBox(height: 18),
        if (filteredReports.isEmpty)
          _emptyState(
            'No matching cases',
            'Try changing your search or treatment filter.',
          )
        else
          ...filteredReports.map(
                (document) => _reportCard(
              document.id,
              document.data(),
              veterinarianName,
            ),
          ),
      ],
    );
  }

  // ======================================================
  // TREATMENT HISTORY TAB
  // ======================================================

  Widget _historyTab(
      List<QueryDocumentSnapshot<Map<String, dynamic>>> reports,
      ) {
    if (reports.isEmpty) {
      return _emptyState(
        'No treatment history',
        'Treatment updates for your assigned cases will appear here.',
      );
    }

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'Treatment History',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: vetDark,
          ),
        ),
        const SizedBox(height: 6),
        const Text(
          'View treatment records for your assigned animal cases.',
          style: TextStyle(color: vetMuted, fontSize: 13),
        ),
        const SizedBox(height: 18),
        ...reports.map((document) {
          final data = document.data();

          return Container(
            margin: const EdgeInsets.only(bottom: 14),
            padding: const EdgeInsets.all(15),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(16),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  data['animalType']?.toString() ?? 'Animal',
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 17,
                    color: vetInk,
                  ),
                ),
                const SizedBox(height: 5),
                Text(
                  data['location']?.toString() ??
                      'Location unavailable',
                  style: const TextStyle(
                    color: vetMuted,
                    fontSize: 12,
                  ),
                ),
                const Divider(height: 22),
                _buildTreatmentHistory(document.id),
              ],
            ),
          );
        }),
      ],
    );
  }

  // ======================================================
  // PROFILE TAB - CLINIC INFORMATION
  // ======================================================

  Widget _profileTab(
      Map<String, dynamic> veterinarianData,
      ) {
    final name =
        veterinarianData['name']?.toString() ?? 'Veterinarian';

    final email =
        veterinarianData['email']?.toString() ??
            _auth.currentUser?.email ??
            'Not available';

    final clinic =
        veterinarianData['clinicName']?.toString() ??
            'Not specified';

    final phone =
        veterinarianData['clinicPhone']?.toString() ??
            veterinarianData['phone']?.toString() ??
            'Not provided';

    final location =
        veterinarianData['clinicLocation']?.toString() ??
            veterinarianData['location']?.toString() ??
            'Not provided';

    return ListView(
      padding: const EdgeInsets.all(18),
      children: [
        const Text(
          'My Profile',
          style: TextStyle(
            fontSize: 23,
            fontWeight: FontWeight.bold,
            color: vetDark,
          ),
        ),
        const SizedBox(height: 20),

        // PROFILE HEADER

        Container(
          padding: const EdgeInsets.all(24),
          decoration: BoxDecoration(
            gradient: const LinearGradient(
              colors: [vetGreen, vetTeal],
            ),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Column(
            children: [
              const CircleAvatar(
                radius: 42,
                backgroundColor: Colors.white,
                child: Icon(
                  Icons.medical_services,
                  color: vetGreen,
                  size: 42,
                ),
              ),
              const SizedBox(height: 14),
              Text(
                name,
                textAlign: TextAlign.center,
                style: const TextStyle(
                  color: Colors.white,
                  fontWeight: FontWeight.bold,
                  fontSize: 21,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                clinic,
                textAlign: TextAlign.center,
                style: const TextStyle(color: Colors.white70),
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        // PERSONAL INFORMATION

        const Text(
          'Personal Information',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: vetDark,
          ),
        ),
        const SizedBox(height: 15),

        _detailRow(
          Icons.person_outline,
          'Veterinarian Name',
          name,
        ),
        _detailRow(
          Icons.email_outlined,
          'Email Address',
          email,
        ),

        const SizedBox(height: 15),

        // CLINIC INFORMATION

        const Text(
          'Clinic Information',
          style: TextStyle(
            fontSize: 18,
            fontWeight: FontWeight.bold,
            color: vetDark,
          ),
        ),
        const SizedBox(height: 15),

        Container(
          padding: const EdgeInsets.all(17),
          decoration: BoxDecoration(
            color: Colors.white,
            borderRadius: BorderRadius.circular(17),
          ),
          child: Column(
            children: [
              _detailRow(
                Icons.local_hospital_outlined,
                'Clinic Name',
                clinic,
              ),
              _detailRow(
                Icons.phone_in_talk_outlined,
                'Clinic Phone Number',
                phone,
              ),
              _detailRow(
                Icons.location_on_outlined,
                'Clinic Location',
                location,
              ),
            ],
          ),
        ),

        const SizedBox(height: 25),

        SizedBox(
          height: 50,
          child: OutlinedButton.icon(
            onPressed: _loggingOut ? null : _logout,
            icon: const Icon(Icons.logout),
            label: const Text('Logout'),
            style: OutlinedButton.styleFrom(
              foregroundColor: Colors.red,
              side: const BorderSide(color: Colors.red),
            ),
          ),
        ),
      ],
    );
  }

  // ======================================================
  // EMPTY STATE
  // ======================================================

  Widget _emptyState(String title, String description) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(28),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        children: [
          const Icon(
            Icons.pets,
            size: 48,
            color: vetTeal,
          ),
          const SizedBox(height: 13),
          Text(
            title,
            style: const TextStyle(
              color: vetInk,
              fontSize: 17,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            description,
            textAlign: TextAlign.center,
            style: const TextStyle(
              color: vetMuted,
              height: 1.4,
            ),
          ),
        ],
      ),
    );
  }

  // ======================================================
  // BOTTOM NAVIGATION
  // ======================================================

  Widget _bottomNavigation() {
    return NavigationBar(
      selectedIndex: _selectedIndex,
      backgroundColor: Colors.white,
      indicatorColor: const Color(0xFFDDECE2),
      onDestinationSelected: (index) {
        setState(() => _selectedIndex = index);
      },
      destinations: const [
        NavigationDestination(
          icon: Icon(Icons.dashboard_outlined),
          selectedIcon: Icon(Icons.dashboard),
          label: 'Dashboard',
        ),
        NavigationDestination(
          icon: Icon(Icons.assignment_outlined),
          selectedIcon: Icon(Icons.assignment),
          label: 'My Cases',
        ),
        NavigationDestination(
          icon: Icon(Icons.history),
          selectedIcon: Icon(Icons.history),
          label: 'History',
        ),
        NavigationDestination(
          icon: Icon(Icons.person_outline),
          selectedIcon: Icon(Icons.person),
          label: 'Profile',
        ),
      ],
    );
  }

  // ======================================================
  // MAIN BUILD
  // ======================================================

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
        if (vetSnapshot.hasError) {
          return Scaffold(
            backgroundColor: vetBackground,
            appBar: AppBar(
              backgroundColor: vetGreen,
              foregroundColor: Colors.white,
              leading: IconButton(
                icon: const Icon(Icons.arrow_back),
                onPressed: _goBack,
              ),
              title: const Text('Veterinary Dashboard'),
            ),
            body: Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Text(
                  'Unable to load veterinarian profile.\n${vetSnapshot.error}',
                  textAlign: TextAlign.center,
                ),
              ),
            ),
          );
        }

        if (vetSnapshot.connectionState ==
            ConnectionState.waiting) {
          return const Scaffold(
            backgroundColor: vetBackground,
            body: Center(
              child: CircularProgressIndicator(color: vetGreen),
            ),
          );
        }

        final veterinarianData =
            vetSnapshot.data?.data() ?? {};

        final veterinarianName =
            veterinarianData['name']?.toString() ??
                'Veterinarian';

        final clinicName =
            veterinarianData['clinicName']?.toString() ??
                'ResQ Veterinary';

        return Scaffold(
          backgroundColor: vetBackground,
          appBar: AppBar(
            backgroundColor: vetGreen,
            foregroundColor: Colors.white,
            elevation: 0,
            leading: IconButton(
              tooltip: 'Back',
              icon: const Icon(Icons.arrow_back),
              onPressed: _goBack,
            ),
            title: const Text(
              'ResQ Veterinary',
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 19,
              ),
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
              const SizedBox(width: 5),
            ],
          ),
          body: StreamBuilder<
              QuerySnapshot<Map<String, dynamic>>>(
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

              Widget page;

              switch (_selectedIndex) {
                case 1:
                  page = _casesTab(reports, veterinarianName);
                  break;

                case 2:
                  page = _historyTab(reports);
                  break;

                case 3:
                  page = _profileTab(veterinarianData);
                  break;

                default:
                  page = _dashboardTab(
                    reports,
                    veterinarianName,
                    clinicName,
                  );
              }

              return page;
            },
          ),
          bottomNavigationBar: _bottomNavigation(),
        );
      },
    );
  }
}
