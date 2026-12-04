
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color navy = Color(0xFF243B53);
const Color teal = Color(0xFF397D83);
const Color pageBackground = Color(0xFFF4F6F8);
const Color textDark = Color(0xFF243447);
const Color textGrey = Color(0xFF7B8794);
const Color borderColor = Color(0xFFE5E9ED);

class RescuerManagement extends StatefulWidget {
  const RescuerManagement({super.key});

  @override
  State<RescuerManagement> createState() => _RescuerManagementState();
}

class _RescuerManagementState extends State<RescuerManagement> {
  final TextEditingController searchController = TextEditingController();

  final CollectionReference<Map<String, dynamic>> rescuerCollection =
  FirebaseFirestore.instance.collection('rescuers');

  String selectedFilter = 'All';
  bool isUpdating = false;

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  List<Map<String, dynamic>> _filterRescuers(
      List<Map<String, dynamic>> rescuers,
      ) {
    final search = searchController.text.toLowerCase();

    return rescuers.where((rescuer) {
      final name = (rescuer['name'] ?? '').toString().toLowerCase();
      final location = (rescuer['location'] ?? '').toString().toLowerCase();
      final id = (rescuer['id'] ?? '').toString().toLowerCase();

      final matchesSearch = name.contains(search) ||
          location.contains(search) ||
          id.contains(search);

      final isActive = rescuer['active'] == true;

      final matchesFilter = selectedFilter == 'All' ||
          (selectedFilter == 'Active' && isActive) ||
          (selectedFilter == 'Inactive' && !isActive);

      return matchesSearch && matchesFilter;
    }).toList();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: pageBackground,
      appBar: AppBar(
        backgroundColor: Colors.white,
        elevation: 0,
        surfaceTintColor: Colors.white,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: navy),
          onPressed: () => Navigator.pop(context),
        ),
        title: const Text(
          'Rescuer Management',
          style: TextStyle(
            color: navy,
            fontSize: 19,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
          stream: rescuerCollection.snapshots(),
          builder: (context, snapshot) {
            if (snapshot.hasError) {
              return _buildMessage(
                icon: Icons.error_outline,
                title: 'Unable to load rescuers',
                message:
                'Please check your internet connection and Firestore settings.',
              );
            }

            if (snapshot.connectionState == ConnectionState.waiting &&
                !snapshot.hasData) {
              return const Center(
                child: CircularProgressIndicator(color: teal),
              );
            }

            final rescuers = snapshot.data?.docs.map((document) {
              return {
                ...document.data(),
                '_docId': document.id,
              };
            }).toList() ??
                [];

            final filteredRescuers = _filterRescuers(rescuers);

            final activeCount =
                rescuers.where((rescuer) => rescuer['active'] == true).length;

            final inactiveCount = rescuers.length - activeCount;

            return SingleChildScrollView(
              padding: const EdgeInsets.all(18),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildHeader(),
                  const SizedBox(height: 20),
                  _buildStatistics(
                    rescuers.length,
                    activeCount,
                    inactiveCount,
                  ),
                  const SizedBox(height: 24),
                  _buildSearch(),
                  const SizedBox(height: 18),
                  _buildFilters(),
                  const SizedBox(height: 18),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      const Text(
                        'Registered Rescuers',
                        style: TextStyle(
                          fontSize: 17,
                          fontWeight: FontWeight.bold,
                          color: textDark,
                        ),
                      ),
                      Text(
                        '${filteredRescuers.length} found',
                        style: const TextStyle(
                          color: textGrey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                  const SizedBox(height: 14),
                  if (filteredRescuers.isEmpty)
                    _buildEmptyState()
                  else
                    ...filteredRescuers.map(_buildRescuerCard),
                ],
              ),
            );
          },
        ),
      ),
    );
  }

  Widget _buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: const LinearGradient(
          colors: [navy, teal],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.circular(18),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Rescue Team',
            style: TextStyle(color: Colors.white70, fontSize: 13),
          ),
          const SizedBox(height: 7),
          const Text(
            'Manage Your Rescuers',
            style: TextStyle(
              color: Colors.white,
              fontSize: 21,
              fontWeight: FontWeight.bold,
            ),
          ),
          const SizedBox(height: 7),
          Text(
            'Monitor registered rescue team members and their availability.',
            style: TextStyle(
              color: Colors.white.withValues(alpha: 0.85),
              fontSize: 12,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildStatistics(int total, int active, int inactive) {
    return Row(
      children: [
        Expanded(
          child: _statCard(
            'Total Rescuers',
            total.toString(),
            Icons.groups_rounded,
            navy,
            const Color(0xFFE8EFF7),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            'Active',
            active.toString(),
            Icons.check_circle_rounded,
            teal,
            const Color(0xFFE8F1F1),
          ),
        ),
        const SizedBox(width: 10),
        Expanded(
          child: _statCard(
            'Inactive',
            inactive.toString(),
            Icons.pause_circle_rounded,
            const Color(0xFFD46A6A),
            const Color(0xFFF9EAEA),
          ),
        ),
      ],
    );
  }

  Widget _statCard(
      String title,
      String value,
      IconData icon,
      Color iconColor,
      Color iconBackground,
      ) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 11, vertical: 15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(14),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: const EdgeInsets.all(8),
            decoration: BoxDecoration(
              color: iconBackground,
              borderRadius: BorderRadius.circular(10),
            ),
            child: Icon(icon, color: iconColor, size: 19),
          ),
          const SizedBox(height: 12),
          Text(
            value,
            style: const TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: textDark,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            style: const TextStyle(fontSize: 10, color: textGrey),
          ),
        ],
      ),
    );
  }

  Widget _buildSearch() {
    return TextField(
      controller: searchController,
      onChanged: (_) => setState(() {}),
      decoration: InputDecoration(
        hintText: 'Search by name, ID or location...',
        hintStyle: const TextStyle(fontSize: 12, color: textGrey),
        prefixIcon: const Icon(Icons.search, color: teal),
        filled: true,
        fillColor: Colors.white,
        contentPadding: const EdgeInsets.symmetric(vertical: 14),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: borderColor),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(13),
          borderSide: const BorderSide(color: teal, width: 1.5),
        ),
      ),
    );
  }

  Widget _buildFilters() {
    final filters = ['All', 'Active', 'Inactive'];

    return Row(
      children: filters.map((filter) {
        final selected = selectedFilter == filter;

        return Expanded(
          child: Padding(
            padding: const EdgeInsets.only(right: 8),
            child: GestureDetector(
              onTap: () {
                setState(() {
                  selectedFilter = filter;
                });
              },
              child: Container(
                padding: const EdgeInsets.symmetric(vertical: 11),
                decoration: BoxDecoration(
                  color: selected ? navy : Colors.white,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(
                    color: selected ? navy : borderColor,
                  ),
                ),
                alignment: Alignment.center,
                child: Text(
                  filter,
                  style: TextStyle(
                    color: selected ? Colors.white : textGrey,
                    fontWeight: FontWeight.w600,
                    fontSize: 12,
                  ),
                ),
              ),
            ),
          ),
        );
      }).toList(),
    );
  }

  Widget _buildRescuerCard(Map<String, dynamic> rescuer) {
    final bool isActive = rescuer['active'] == true;
    final String name =
    (rescuer['name'] ?? 'Unknown Rescuer').toString();
    final String rescuerId = (rescuer['id'] ?? 'No ID').toString();
    final String location =
    (rescuer['location'] ?? 'Not provided').toString();
    final String cases = (rescuer['cases'] ?? 0).toString();

    final initials = name
        .split(' ')
        .where((part) => part.isNotEmpty)
        .map((part) => part[0])
        .take(2)
        .join();

    return Container(
      margin: const EdgeInsets.only(bottom: 13),
      padding: const EdgeInsets.all(15),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
      ),
      child: Column(
        children: [
          Row(
            children: [
              CircleAvatar(
                radius: 25,
                backgroundColor: const Color(0xFFE8F1F1),
                child: Text(
                  initials,
                  style: const TextStyle(
                    color: teal,
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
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
                        fontSize: 14,
                        fontWeight: FontWeight.bold,
                        color: textDark,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      rescuerId,
                      style: const TextStyle(
                        fontSize: 11,
                        color: textGrey,
                      ),
                    ),
                  ],
                ),
              ),
              _statusBadge(isActive),
            ],
          ),
          const SizedBox(height: 15),
          const Divider(height: 1, color: borderColor),
          const SizedBox(height: 13),
          Row(
            children: [
              const Icon(
                Icons.location_on_outlined,
                size: 16,
                color: textGrey,
              ),
              const SizedBox(width: 5),
              Expanded(
                child: Text(
                  location,
                  style: const TextStyle(fontSize: 11, color: textGrey),
                ),
              ),
              const Icon(
                Icons.assignment_outlined,
                size: 16,
                color: textGrey,
              ),
              const SizedBox(width: 5),
              Text(
                '$cases cases',
                style: const TextStyle(fontSize: 11, color: textGrey),
              ),
            ],
          ),
          const SizedBox(height: 14),
          Row(
            children: [
              Expanded(
                child: OutlinedButton.icon(
                  onPressed: () => _showRescuerDetails(rescuer),
                  icon: const Icon(Icons.visibility_outlined, size: 16),
                  label: const Text('View Details'),
                  style: OutlinedButton.styleFrom(
                    foregroundColor: navy,
                    side: const BorderSide(color: borderColor),
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    textStyle: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
              const SizedBox(width: 9),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: isUpdating
                      ? null
                      : () => _confirmStatusChange(rescuer),
                  icon: Icon(
                    isActive ? Icons.pause : Icons.check,
                    size: 16,
                  ),
                  label: Text(isActive ? 'Deactivate' : 'Activate'),
                  style: ElevatedButton.styleFrom(
                    backgroundColor:
                    isActive ? const Color(0xFFF9EAEA) : teal,
                    foregroundColor:
                    isActive ? const Color(0xFFD46A6A) : Colors.white,
                    elevation: 0,
                    padding: const EdgeInsets.symmetric(vertical: 11),
                    textStyle: const TextStyle(fontSize: 11),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _statusBadge(bool isActive) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 6),
      decoration: BoxDecoration(
        color: isActive
            ? const Color(0xFFE8F1F1)
            : const Color(0xFFF9EAEA),
        borderRadius: BorderRadius.circular(20),
      ),
      child: Text(
        isActive ? 'Active' : 'Inactive',
        style: TextStyle(
          color: isActive ? teal : const Color(0xFFD46A6A),
          fontSize: 10,
          fontWeight: FontWeight.bold,
        ),
      ),
    );
  }

  Widget _buildEmptyState() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(30),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        border: Border.all(color: borderColor),
      ),
      child: const Column(
        children: [
          Icon(Icons.search_off, size: 40, color: textGrey),
          SizedBox(height: 10),
          Text(
            'No rescuers found',
            style: TextStyle(
              color: textDark,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 5),
          Text(
            'No matching records are available in Firestore.',
            textAlign: TextAlign.center,
            style: TextStyle(color: textGrey, fontSize: 12),
          ),
        ],
      ),
    );
  }

  Widget _buildMessage({
    required IconData icon,
    required String title,
    required String message,
  }) {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Icon(icon, size: 45, color: textGrey),
            const SizedBox(height: 12),
            Text(
              title,
              style: const TextStyle(
                color: textDark,
                fontWeight: FontWeight.bold,
                fontSize: 16,
              ),
            ),
            const SizedBox(height: 7),
            Text(
              message,
              textAlign: TextAlign.center,
              style: const TextStyle(color: textGrey, fontSize: 12),
            ),
          ],
        ),
      ),
    );
  }

  void _showRescuerDetails(Map<String, dynamic> rescuer) {
    showModalBottomSheet(
      context: context,
      backgroundColor: Colors.white,
      isScrollControlled: true,
      shape: const RoundedRectangleBorder(
        borderRadius: BorderRadius.vertical(top: Radius.circular(22)),
      ),
      builder: (context) {
        return Padding(
          padding: const EdgeInsets.fromLTRB(22, 24, 22, 30),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Center(
                child: Container(
                  width: 42,
                  height: 4,
                  decoration: BoxDecoration(
                    color: borderColor,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
              ),
              const SizedBox(height: 22),
              Text(
                (rescuer['name'] ?? 'Unknown Rescuer').toString(),
                style: const TextStyle(
                  color: navy,
                  fontSize: 21,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 5),
              Text(
                'Rescuer ID: ${rescuer['id'] ?? 'Not provided'}',
                style: const TextStyle(color: textGrey, fontSize: 12),
              ),
              const SizedBox(height: 20),
              _detailRow(
                Icons.location_on_outlined,
                'Location',
                (rescuer['location'] ?? 'Not provided').toString(),
              ),
              _detailRow(
                Icons.phone_outlined,
                'Phone',
                (rescuer['phone'] ?? 'Not provided').toString(),
              ),
              _detailRow(
                Icons.email_outlined,
                'Email',
                (rescuer['email'] ?? 'Not provided').toString(),
              ),
              _detailRow(
                Icons.volunteer_activism_outlined,
                'Speciality',
                (rescuer['speciality'] ?? 'Not provided').toString(),
              ),
              _detailRow(
                Icons.assignment_outlined,
                'Completed Cases',
                (rescuer['cases'] ?? 0).toString(),
              ),
              const SizedBox(height: 15),
              SizedBox(
                width: double.infinity,
                child: OutlinedButton(
                  onPressed: () => Navigator.pop(context),
                  child: const Text('Close'),
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _detailRow(IconData icon, String label, String value) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 17),
      child: Row(
        children: [
          Icon(icon, color: teal, size: 19),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              label,
              style: const TextStyle(color: textGrey, fontSize: 12),
            ),
          ),
          Flexible(
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: const TextStyle(
                color: textDark,
                fontSize: 12,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ],
      ),
    );
  }

  void _confirmStatusChange(Map<String, dynamic> rescuer) {
    final bool currentlyActive = rescuer['active'] == true;
    final String name = (rescuer['name'] ?? 'This rescuer').toString();
    final String documentId = (rescuer['_docId'] ?? '').toString();

    showDialog(
      context: context,
      builder: (dialogContext) {
        return AlertDialog(
          title: Text(
            currentlyActive ? 'Deactivate Rescuer?' : 'Activate Rescuer?',
          ),
          content: Text(
            currentlyActive
                ? 'Do you want to deactivate $name?'
                : 'Do you want to activate $name?',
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
                if (documentId.isEmpty) {
                  Navigator.pop(dialogContext);
                  return;
                }

                setState(() {
                  isUpdating = true;
                });

                try {
                  await rescuerCollection.doc(documentId).update({
                    'active': !currentlyActive,
                  });

                  if (!mounted) return;

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text(
                        '$name is now ${!currentlyActive ? 'Active' : 'Inactive'}.',
                      ),
                      backgroundColor: teal,
                    ),
                  );
                } on FirebaseException catch (error) {
                  if (!mounted) return;

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Firebase error: ${error.message}'),
                      backgroundColor: Colors.red,
                    ),
                  );
                } catch (error) {
                  if (!mounted) return;

                  if (dialogContext.mounted) {
                    Navigator.pop(dialogContext);
                  }

                  ScaffoldMessenger.of(context).showSnackBar(
                    SnackBar(
                      content: Text('Unable to update rescuer: $error'),
                      backgroundColor: Colors.red,
                    ),
                  );
                } finally {
                  if (mounted) {
                    setState(() {
                      isUpdating = false;
                    });
                  }
                }
              },
              child: const Text('Confirm'),
            ),
          ],
        );
      },
    );
  }
}
