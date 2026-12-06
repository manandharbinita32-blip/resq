
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';

const Color vetPrimary = Color(0xFF397D83);
const Color vetDark = Color(0xFF243B53);
const Color vetBackground = Color(0xFFF4F6F8);
const Color vetMuted = Color(0xFF7B8794);
const Color vetBorder = Color(0xFFE5E9ED);

class VeterinaryManagement extends StatelessWidget {
  const VeterinaryManagement({super.key});

  Future<void> _updateStatus(
      BuildContext context,
      String vetId,
      String status,
      ) async {
    final action = status == 'approved' ? 'approve' : 'reject';

    final confirmed = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: Text('${status == 'approved' ? 'Approve' : 'Reject'} application?'),
        content: Text(
          'Are you sure you want to $action this veterinary application?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor:
              status == 'approved' ? vetPrimary : Colors.redAccent,
              foregroundColor: Colors.white,
            ),
            child: Text(status == 'approved' ? 'Approve' : 'Reject'),
          ),
        ],
      ),
    );

    if (confirmed != true) return;

    try {
      await FirebaseFirestore.instance
          .collection('veterinarians')
          .doc(vetId)
          .update({
        'status': status,
        'reviewedAt': FieldValue.serverTimestamp(),
        'reviewedBy': FirebaseAuth.instance.currentUser?.uid,
      });

      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(
            status == 'approved'
                ? 'Veterinary application approved.'
                : 'Veterinary application rejected.',
          ),
          backgroundColor: vetPrimary,
        ),
      );
    } catch (e) {
      if (!context.mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update application: $e'),
          backgroundColor: Colors.redAccent,
        ),
      );
    }
  }

  Color _statusColor(String status) {
    switch (status.toLowerCase()) {
      case 'approved':
        return Colors.green;
      case 'rejected':
        return Colors.redAccent;
      default:
        return Colors.orange;
    }
  }

  Widget _detail(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(top: 9),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 17, color: vetPrimary),
          const SizedBox(width: 9),
          Expanded(
            child: Text(
              '$label: $value',
              style: const TextStyle(
                fontSize: 13,
                color: vetDark,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _applicationCard(
      BuildContext context,
      QueryDocumentSnapshot<Map<String, dynamic>> document,
      ) {
    final data = document.data();
    final name = (data['name'] ?? 'Name not provided').toString();
    final email = (data['email'] ?? 'Email not provided').toString();
    final phone = (data['phone'] ?? 'Not provided').toString();
    final clinic = (data['clinicName'] ?? 'Not provided').toString();
    final qualification =
    (data['qualification'] ?? 'Not provided').toString();
    final status = (data['status'] ?? 'pending').toString();

    final isPending = status.toLowerCase() == 'pending';
    final statusColor = _statusColor(status);

    return Container(
      margin: const EdgeInsets.only(bottom: 14),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(17),
        border: Border.all(color: vetBorder),
        boxShadow: [
          BoxShadow(
            color: vetDark.withValues(alpha: 0.04),
            blurRadius: 9,
            offset: const Offset(0, 3),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 24,
                backgroundColor: const Color(0xFFE8F1F1),
                child: const Icon(
                  Icons.medical_services_outlined,
                  color: vetPrimary,
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.bold,
                        color: vetDark,
                      ),
                    ),
                    const SizedBox(height: 3),
                    Text(
                      email,
                      style: const TextStyle(
                        fontSize: 12,
                        color: vetMuted,
                      ),
                    ),
                  ],
                ),
              ),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 10,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: statusColor.withValues(alpha: 0.12),
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  status.toUpperCase(),
                  style: TextStyle(
                    color: statusColor,
                    fontWeight: FontWeight.bold,
                    fontSize: 10,
                  ),
                ),
              ),
            ],
          ),
          const SizedBox(height: 13),
          const Divider(color: vetBorder),
          _detail(Icons.phone_outlined, 'Phone', phone),
          _detail(Icons.local_hospital_outlined, 'Clinic', clinic),
          _detail(Icons.school_outlined, 'Qualification', qualification),
          if (isPending) ...[
            const SizedBox(height: 17),
            Row(
              children: [
                Expanded(
                  child: OutlinedButton.icon(
                    onPressed: () => _updateStatus(
                      context,
                      document.id,
                      'rejected',
                    ),
                    icon: const Icon(Icons.close, size: 17),
                    label: const Text('Reject'),
                    style: OutlinedButton.styleFrom(
                      foregroundColor: Colors.redAccent,
                      side: const BorderSide(color: Colors.redAccent),
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
                const SizedBox(width: 11),
                Expanded(
                  child: ElevatedButton.icon(
                    onPressed: () => _updateStatus(
                      context,
                      document.id,
                      'approved',
                    ),
                    icon: const Icon(Icons.check, size: 17),
                    label: const Text('Approve'),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: vetPrimary,
                      foregroundColor: Colors.white,
                      padding: const EdgeInsets.symmetric(vertical: 12),
                    ),
                  ),
                ),
              ],
            ),
          ],
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: vetBackground,
      appBar: AppBar(
        backgroundColor: vetDark,
        foregroundColor: Colors.white,
        title: const Text(
          'Veterinary Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: FirebaseFirestore.instance
            .collection('veterinarians')
            .snapshots(),
        builder: (context, snapshot) {
          if (snapshot.hasError) {
            return const Center(
              child: Padding(
                padding: EdgeInsets.all(24),
                child: Text(
                  'Unable to load veterinary applications. '
                      'Please check your connection and Firestore rules.',
                  textAlign: TextAlign.center,
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(child: CircularProgressIndicator());
          }

          final applications = snapshot.data?.docs ?? [];

          final pendingCount = applications.where((doc) {
            return (doc.data()['status'] ?? 'pending')
                .toString()
                .toLowerCase() ==
                'pending';
          }).length;

          return ListView(
            padding: const EdgeInsets.all(18),
            children: [
              Container(
                padding: const EdgeInsets.all(18),
                decoration: BoxDecoration(
                  gradient: const LinearGradient(
                    colors: [vetDark, vetPrimary],
                    begin: Alignment.topLeft,
                    end: Alignment.bottomRight,
                  ),
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    const Icon(
                      Icons.medical_services_outlined,
                      color: Colors.white,
                      size: 35,
                    ),
                    const SizedBox(width: 14),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'Veterinary Applications',
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 17,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 5),
                          Text(
                            '${applications.length} total applications • '
                                '$pendingCount pending review',
                            style: const TextStyle(
                              color: Colors.white70,
                              fontSize: 12,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
              const SizedBox(height: 22),
              const Text(
                'Registered Veterinarians',
                style: TextStyle(
                  color: vetDark,
                  fontSize: 18,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 13),
              if (applications.isEmpty)
                Container(
                  padding: const EdgeInsets.all(28),
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(16),
                    border: Border.all(color: vetBorder),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.medical_services_outlined,
                        size: 42,
                        color: vetMuted,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No veterinary applications yet.',
                        style: TextStyle(
                          color: vetMuted,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...applications.map(
                      (document) => _applicationCard(context, document),
                ),
            ],
          );
        },
      ),
    );
  }
}
