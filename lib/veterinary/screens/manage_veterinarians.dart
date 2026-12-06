
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:flutter/material.dart';

const Color vetAdminGreen = Color(0xFF397D83);
const Color vetAdminDark = Color(0xFF245A5E);
const Color vetAdminBackground = Color(0xFFF8F6F1);
const Color vetAdminInk = Color(0xFF252923);
const Color vetAdminMuted = Color(0xFF85877F);

class ManageVeterinarians extends StatefulWidget {
  const ManageVeterinarians({super.key});

  @override
  State<ManageVeterinarians> createState() =>
      _ManageVeterinariansState();
}

class _ManageVeterinariansState
    extends State<ManageVeterinarians> {
  final FirebaseFirestore _firestore =
      FirebaseFirestore.instance;

  bool _isUpdating = false;

  Stream<QuerySnapshot<Map<String, dynamic>>>
  _veterinarianStream() {
    return _firestore
        .collection('veterinarians')
        .snapshots();
  }

  Future<void> _updateStatus({
    required String uid,
    required String status,
    required String name,
  }) async {
    final action = status == 'approved' ? 'approve' : 'reject';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text(
          status == 'approved'
              ? 'Approve Veterinarian?'
              : 'Reject Application?',
        ),
        content: Text(
          'Are you sure you want to $action the application '
              'for $name?',
        ),
        actions: [
          TextButton(
            onPressed: () =>
                Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          FilledButton(
            style: FilledButton.styleFrom(
              backgroundColor: status == 'approved'
                  ? vetAdminGreen
                  : Colors.red.shade700,
            ),
            onPressed: () =>
                Navigator.pop(dialogContext, true),
            child: Text(
              status == 'approved' ? 'Approve' : 'Reject',
            ),
          ),
        ],
      ),
    );

    if (confirmed != true || !mounted) return;

    setState(() => _isUpdating = true);

    try {
      await _firestore
          .collection('veterinarians')
          .doc(uid)
          .update({
        'status': status,
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': FirebaseAuth.instance.currentUser?.uid,
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'approved'
                ? '$name has been approved.'
                : '$name application has been rejected.',
          ),
          backgroundColor: vetAdminGreen,
        ),
      );
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not update application: $e'),
          backgroundColor: Colors.red.shade700,
        ),
      );
    } finally {
      if (mounted) {
        setState(() => _isUpdating = false);
      }
    }
  }

  Color _statusColor(String status) {
    switch (status) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.red;
      default:
        return Colors.orange.shade800;
    }
  }

  Widget _statusBadge(String status) {
    final color = _statusColor(status);

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 11,
        vertical: 6,
      ),
      decoration: BoxDecoration(
        color: color.withValues(alpha: 0.10),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        status.toUpperCase(),
        style: TextStyle(
          color: color,
          fontSize: 10,
          fontWeight: FontWeight.bold,
          letterSpacing: 0.5,
        ),
      ),
    );
  }

  Widget _detailRow(
      IconData icon,
      String label,
      String value,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 11),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(
            icon,
            size: 18,
            color: vetAdminGreen,
          ),
          const SizedBox(width: 10),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    color: vetAdminMuted,
                    fontSize: 11,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  value.isEmpty ? 'Not provided' : value,
                  style: const TextStyle(
                    color: vetAdminInk,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildVeterinarianCard(
      QueryDocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final data = document.data();

    final name = data['name']?.toString() ?? 'Unknown';
    final email = data['email']?.toString() ?? '';
    final phone = data['phone']?.toString() ?? '';
    final clinic = data['clinicName']?.toString() ?? '';
    final qualification =
        data['qualification']?.toString() ?? '';
    final status = data['status']?.toString() ?? 'pending';

    return Card(
      elevation: 0,
      color: Colors.white,
      margin: const EdgeInsets.only(bottom: 16),
      shape: RoundedRectangleBorder(
        borderRadius: BorderRadius.circular(18),
        side: const BorderSide(
          color: Color(0xFFEAE8E1),
        ),
      ),
      child: Padding(
        padding: const EdgeInsets.all(18),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                Container(
                  height: 48,
                  width: 48,
                  decoration: BoxDecoration(
                    color: vetAdminGreen.withValues(alpha: 0.12),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: const Icon(
                    Icons.medical_services_outlined,
                    color: vetAdminGreen,
                    size: 25,
                  ),
                ),
                const SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      Text(
                        name,
                        style: const TextStyle(
                          color: vetAdminInk,
                          fontSize: 16,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 4),
                      const Text(
                        'Veterinary Professional',
                        style: TextStyle(
                          color: vetAdminMuted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                ),
                _statusBadge(status),
              ],
            ),

            const Padding(
              padding: EdgeInsets.symmetric(vertical: 16),
              child: Divider(
                color: Color(0xFFEAE8E1),
              ),
            ),

            _detailRow(
              Icons.email_outlined,
              'EMAIL ADDRESS',
              email,
            ),
            _detailRow(
              Icons.phone_outlined,
              'PHONE NUMBER',
              phone,
            ),
            _detailRow(
              Icons.local_hospital_outlined,
              'CLINIC / HOSPITAL',
              clinic,
            ),
            _detailRow(
              Icons.school_outlined,
              'QUALIFICATION',
              qualification,
            ),

            if (status == 'pending') ...[
              const SizedBox(height: 8),
              Row(
                children: [
                  Expanded(
                    child: OutlinedButton.icon(
                      onPressed: _isUpdating
                          ? null
                          : () => _updateStatus(
                        uid: document.id,
                        status: 'rejected',
                        name: name,
                      ),
                      icon: const Icon(Icons.close),
                      label: const Text('Reject'),
                      style: OutlinedButton.styleFrom(
                        foregroundColor: Colors.red.shade700,
                        side: BorderSide(
                          color: Colors.red.shade200,
                        ),
                        padding: const EdgeInsets.symmetric(
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: FilledButton.icon(
                      onPressed: _isUpdating
                          ? null
                          : () => _updateStatus(
                        uid: document.id,
                        status: 'approved',
                        name: name,
                      ),
                      icon: const Icon(Icons.check),
                      label: const Text('Approve'),
                      style: FilledButton.styleFrom(
                        backgroundColor: vetAdminGreen,
                        padding: const EdgeInsets.symmetric(
                          vertical: 13,
                        ),
                        shape: RoundedRectangleBorder(
                          borderRadius:
                          BorderRadius.circular(12),
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ],
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: vetAdminBackground,
      appBar: AppBar(
        backgroundColor: vetAdminBackground,
        foregroundColor: vetAdminInk,
        elevation: 0,
        title: const Text(
          'Veterinary Applications',
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 19,
          ),
        ),
      ),
      body: StreamBuilder<
          QuerySnapshot<Map<String, dynamic>>>(
        stream: _veterinarianStream(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return Center(
              child: Padding(
                padding: const EdgeInsets.all(24),
                child: Text(
                  'Unable to load veterinary applications.\n'
                      '${snapshot.error}',
                  textAlign: TextAlign.center,
                  style: const TextStyle(color: Colors.red),
                ),
              ),
            );
          }

          if (snapshot.connectionState ==
              ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: vetAdminGreen,
              ),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          final pending = documents.where((doc) {
            return doc.data()['status'] == 'pending';
          }).toList();

          final approved = documents.where((doc) {
            return doc.data()['status'] == 'approved';
          }).length;

          final rejected = documents.where((doc) {
            return doc.data()['status'] == 'rejected';
          }).length;

          return RefreshIndicator(
            color: vetAdminGreen,
            onRefresh: () async {
              await _firestore
                  .collection('veterinarians')
                  .get();
            },
            child: ListView(
              padding: const EdgeInsets.all(20),
              children: [
                Container(
                  padding: const EdgeInsets.all(18),
                  decoration: BoxDecoration(
                    color: vetAdminDark,
                    borderRadius: BorderRadius.circular(18),
                  ),
                  child: Column(
                    crossAxisAlignment:
                    CrossAxisAlignment.start,
                    children: [
                      const Text(
                        'Veterinary Overview',
                        style: TextStyle(
                          color: Colors.white,
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                      const SizedBox(height: 16),
                      Row(
                        children: [
                          _overviewItem(
                            'Pending',
                            pending.length.toString(),
                            Icons.hourglass_top,
                          ),
                          _overviewItem(
                            'Approved',
                            approved.toString(),
                            Icons.verified_outlined,
                          ),
                          _overviewItem(
                            'Rejected',
                            rejected.toString(),
                            Icons.cancel_outlined,
                          ),
                        ],
                      ),
                    ],
                  ),
                ),

                const SizedBox(height: 25),

                const Text(
                  'Pending Applications',
                  style: TextStyle(
                    color: vetAdminInk,
                    fontSize: 18,
                    fontWeight: FontWeight.bold,
                  ),
                ),

                const SizedBox(height: 5),

                const Text(
                  'Review and manage veterinary registration requests.',
                  style: TextStyle(
                    color: vetAdminMuted,
                    fontSize: 12,
                  ),
                ),

                const SizedBox(height: 18),

                if (pending.isEmpty)
                  Container(
                    padding: const EdgeInsets.all(30),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Column(
                      children: [
                        Icon(
                          Icons.verified_user_outlined,
                          size: 48,
                          color: vetAdminGreen,
                        ),
                        SizedBox(height: 14),
                        Text(
                          'No Pending Applications',
                          style: TextStyle(
                            color: vetAdminInk,
                            fontSize: 16,
                            fontWeight: FontWeight.bold,
                          ),
                        ),
                        SizedBox(height: 7),
                        Text(
                          'New veterinary applications will '
                              'appear here.',
                          textAlign: TextAlign.center,
                          style: TextStyle(
                            color: vetAdminMuted,
                            fontSize: 13,
                          ),
                        ),
                      ],
                    ),
                  )
                else
                  ...pending.map(_buildVeterinarianCard),
              ],
            ),
          );
        },
      ),
    );
  }

  Widget _overviewItem(
      String label,
      String count,
      IconData icon,
      ) {
    return Expanded(
      child: Column(
        children: [
          Icon(
            icon,
            color: Colors.white70,
            size: 21,
          ),
          const SizedBox(height: 8),
          Text(
            count,
            style: const TextStyle(
              color: Colors.white,
              fontSize: 22,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            label,
            style: const TextStyle(
              color: Colors.white70,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }
}
