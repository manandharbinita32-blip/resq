
import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';

const Color adoptionPrimary = Color(0xFF397D83);
const Color adoptionDark = Color(0xFF243B53);
const Color adoptionBackground = Color(0xFFF4F6F8);
const Color adoptionText = Color(0xFF243447);
const Color adoptionMuted = Color(0xFF7B8794);

class AdoptionManagement extends StatefulWidget {
  const AdoptionManagement({super.key});

  @override
  State<AdoptionManagement> createState() =>
      _AdoptionManagementState();
}

class _AdoptionManagementState extends State<AdoptionManagement> {
  final CollectionReference<Map<String, dynamic>> listings =
  FirebaseFirestore.instance.collection('adoption_listings');

  Future<void> _showListingForm({
    String? documentId,
    Map<String, dynamic>? existingData,
  }) async {
    final formKey = GlobalKey<FormState>();

    final nameController =
    TextEditingController(text: existingData?['name'] ?? '');
    final typeController =
    TextEditingController(text: existingData?['type'] ?? '');
    final ageController =
    TextEditingController(text: existingData?['age'] ?? '');
    final locationController =
    TextEditingController(text: existingData?['location'] ?? '');
    final descriptionController =
    TextEditingController(text: existingData?['description'] ?? '');

    String status = existingData?['status'] ?? 'Available';
    bool saving = false;

    try {
      await showDialog(
        context: context,
        builder: (dialogContext) {
          return StatefulBuilder(
            builder: (dialogContext, setDialogState) {
              return AlertDialog(
                backgroundColor: Colors.white,
                shape: RoundedRectangleBorder(
                  borderRadius: BorderRadius.circular(20),
                ),
                title: Text(
                  documentId == null
                      ? 'Add Adoption Animal'
                      : 'Edit Animal',
                  style: const TextStyle(
                    color: adoptionDark,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                content: SizedBox(
                  width: 450,
                  child: SingleChildScrollView(
                    child: Form(
                      key: formKey,
                      child: Column(
                        mainAxisSize: MainAxisSize.min,
                        children: [
                          _field(
                            nameController,
                            'Animal Name',
                            Icons.pets_outlined,
                          ),
                          _field(
                            typeController,
                            'Animal Type',
                            Icons.category_outlined,
                          ),
                          _field(
                            ageController,
                            'Age',
                            Icons.cake_outlined,
                          ),
                          _field(
                            locationController,
                            'Location',
                            Icons.location_on_outlined,
                          ),
                          _field(
                            descriptionController,
                            'Description',
                            Icons.description_outlined,
                            maxLines: 3,
                          ),
                          const SizedBox(height: 12),
                          DropdownButtonFormField<String>(
                            initialValue: status,
                            decoration: _decoration(
                              'Adoption Status',
                              Icons.flag_outlined,
                            ),
                            items: const [
                              DropdownMenuItem(
                                value: 'Available',
                                child: Text('Available'),
                              ),
                              DropdownMenuItem(
                                value: 'Adopted',
                                child: Text('Adopted'),
                              ),
                            ],
                            onChanged: (value) {
                              if (value != null) {
                                setDialogState(() {
                                  status = value;
                                });
                              }
                            },
                          ),
                        ],
                      ),
                    ),
                  ),
                ),
                actions: [
                  TextButton(
                    onPressed: saving
                        ? null
                        : () => Navigator.pop(dialogContext),
                    child: const Text(
                      'Cancel',
                      style: TextStyle(color: adoptionMuted),
                    ),
                  ),
                  ElevatedButton(
                    onPressed: saving
                        ? null
                        : () async {
                      if (!formKey.currentState!.validate()) {
                        return;
                      }

                      setDialogState(() {
                        saving = true;
                      });

                      final data = <String, dynamic>{
                        'name': nameController.text.trim(),
                        'type': typeController.text.trim(),
                        'age': ageController.text.trim(),
                        'location': locationController.text.trim(),
                        'description':
                        descriptionController.text.trim(),
                        'status': status,
                        'updatedAt':
                        FieldValue.serverTimestamp(),
                      };

                      try {
                        if (documentId == null) {
                          data['createdAt'] =
                              FieldValue.serverTimestamp();

                          await listings.add(data);
                        } else {
                          await listings
                              .doc(documentId)
                              .update(data);
                        }

                        if (!dialogContext.mounted) return;

                        Navigator.pop(dialogContext);

                        if (!mounted) return;

                        ScaffoldMessenger.of(context).showSnackBar(
                          SnackBar(
                            content: Text(
                              documentId == null
                                  ? 'Animal added successfully.'
                                  : 'Animal updated successfully.',
                            ),
                            backgroundColor: adoptionPrimary,
                          ),
                        );
                      } catch (error) {
                        if (!dialogContext.mounted) return;

                        setDialogState(() {
                          saving = false;
                        });

                        ScaffoldMessenger.of(dialogContext)
                            .showSnackBar(
                          SnackBar(
                            content: Text('Error: $error'),
                            backgroundColor: Colors.red,
                          ),
                        );
                      }
                    },
                    style: ElevatedButton.styleFrom(
                      backgroundColor: adoptionPrimary,
                      foregroundColor: Colors.white,
                    ),
                    child: saving
                        ? const SizedBox(
                      height: 18,
                      width: 18,
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        color: Colors.white,
                      ),
                    )
                        : Text(
                      documentId == null ? 'Add Animal' : 'Save',
                    ),
                  ),
                ],
              );
            },
          );
        },
      );
    } finally {
      nameController.dispose();
      typeController.dispose();
      ageController.dispose();
      locationController.dispose();
      descriptionController.dispose();
    }
  }

  Widget _field(
      TextEditingController controller,
      String label,
      IconData icon, {
        int maxLines = 1,
      }) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 12),
      child: TextFormField(
        controller: controller,
        maxLines: maxLines,
        decoration: _decoration(label, icon),
        validator: (value) {
          if (value == null || value.trim().isEmpty) {
            return 'Please enter $label';
          }
          return null;
        },
      ),
    );
  }

  InputDecoration _decoration(String label, IconData icon) {
    return InputDecoration(
      labelText: label,
      prefixIcon: Icon(icon, color: adoptionPrimary),
      filled: true,
      fillColor: adoptionBackground,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: Color(0xFFE5E9ED)),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(color: adoptionPrimary),
      ),
    );
  }

  Future<void> _deleteListing(String id) async {
    final confirm = await showDialog<bool>(
      context: context,
      builder: (dialogContext) => AlertDialog(
        title: const Text('Delete Animal'),
        content: const Text(
          'Are you sure you want to delete this adoption listing?',
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext, false),
            child: const Text('Cancel'),
          ),
          ElevatedButton(
            onPressed: () => Navigator.pop(dialogContext, true),
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red,
              foregroundColor: Colors.white,
            ),
            child: const Text('Delete'),
          ),
        ],
      ),
    );

    if (confirm != true || !mounted) return;

    try {
      await listings.doc(id).delete();

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Adoption listing deleted.'),
          backgroundColor: adoptionPrimary,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to delete listing: $error'),
        ),
      );
    }
  }

  Future<void> _changeStatus(String id, String status) async {
    try {
      await listings.doc(id).update({
        'status': status,
        'updatedAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Animal status changed to $status.'),
          backgroundColor: adoptionPrimary,
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Unable to update status: $error'),
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: adoptionBackground,
      appBar: AppBar(
        backgroundColor: adoptionDark,
        foregroundColor: Colors.white,
        title: const Text(
          'Adoption Management',
          style: TextStyle(fontWeight: FontWeight.bold),
        ),
      ),
      floatingActionButton: FloatingActionButton.extended(
        onPressed: () => _showListingForm(),
        backgroundColor: adoptionPrimary,
        foregroundColor: Colors.white,
        icon: const Icon(Icons.add),
        label: const Text('Add Animal'),
      ),
      body: StreamBuilder<QuerySnapshot<Map<String, dynamic>>>(
        stream: listings.snapshots(),
        builder: (context, snapshot) {
          // SHOW THE ACTUAL FIREBASE ERROR
          if (snapshot.hasError) {
            debugPrint(
              'ADOPTION FIRESTORE ERROR: ${snapshot.error}',
            );

            return Center(
              child: Padding(
                padding: const EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    const Icon(
                      Icons.error_outline,
                      color: Colors.red,
                      size: 45,
                    ),
                    const SizedBox(height: 12),
                    const Text(
                      'Unable to load adoption listings',
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 17,
                      ),
                    ),
                    const SizedBox(height: 10),
                    Text(
                      'Firebase error: ${snapshot.error}',
                      textAlign: TextAlign.center,
                      style: const TextStyle(
                        color: Colors.red,
                        fontSize: 12,
                      ),
                    ),
                  ],
                ),
              ),
            );
          }

          if (snapshot.connectionState == ConnectionState.waiting) {
            return const Center(
              child: CircularProgressIndicator(
                color: adoptionPrimary,
              ),
            );
          }

          final documents = snapshot.data?.docs ?? [];

          final available = documents.where(
                (doc) =>
            (doc.data()['status'] ?? 'Available') == 'Available',
          ).length;

          final adopted = documents.length - available;

          return Column(
            children: [
              Padding(
                padding: const EdgeInsets.all(16),
                child: Row(
                  children: [
                    Expanded(
                      child: _statCard(
                        'Total Animals',
                        documents.length.toString(),
                        Icons.pets,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _statCard(
                        'Available',
                        available.toString(),
                        Icons.home_outlined,
                      ),
                    ),
                    const SizedBox(width: 10),
                    Expanded(
                      child: _statCard(
                        'Adopted',
                        adopted.toString(),
                        Icons.favorite_outline,
                      ),
                    ),
                  ],
                ),
              ),
              Expanded(
                child: documents.isEmpty
                    ? _emptyState()
                    : ListView.builder(
                  padding: const EdgeInsets.fromLTRB(
                    16,
                    0,
                    16,
                    90,
                  ),
                  itemCount: documents.length,
                  itemBuilder: (context, index) {
                    final doc = documents[index];
                    final data = doc.data();

                    final name =
                    (data['name'] ?? 'Unnamed Animal')
                        .toString();
                    final type =
                    (data['type'] ?? 'Animal').toString();
                    final age = (data['age'] ?? '').toString();
                    final location =
                    (data['location'] ?? 'Not specified')
                        .toString();
                    final description =
                    (data['description'] ?? '').toString();
                    final status =
                    (data['status'] ?? 'Available').toString();

                    final isAvailable = status == 'Available';

                    return Container(
                      margin: const EdgeInsets.only(bottom: 13),
                      padding: const EdgeInsets.all(15),
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(17),
                        border: Border.all(
                          color: const Color(0xFFE5E9ED),
                        ),
                      ),
                      child: Column(
                        crossAxisAlignment:
                        CrossAxisAlignment.start,
                        children: [
                          Row(
                            children: [
                              Container(
                                height: 58,
                                width: 58,
                                decoration: BoxDecoration(
                                  color: const Color(0xFFE8F1F1),
                                  borderRadius:
                                  BorderRadius.circular(14),
                                ),
                                child: const Icon(
                                  Icons.pets,
                                  size: 30,
                                  color: adoptionPrimary,
                                ),
                              ),
                              const SizedBox(width: 13),
                              Expanded(
                                child: Column(
                                  crossAxisAlignment:
                                  CrossAxisAlignment.start,
                                  children: [
                                    Text(
                                      name,
                                      style: const TextStyle(
                                        color: adoptionText,
                                        fontWeight: FontWeight.bold,
                                        fontSize: 16,
                                      ),
                                    ),
                                    const SizedBox(height: 4),
                                    Text(
                                      '$type${age.isNotEmpty ? ' • $age' : ''}',
                                      style: const TextStyle(
                                        color: adoptionMuted,
                                        fontSize: 12,
                                      ),
                                    ),
                                  ],
                                ),
                              ),
                              PopupMenuButton<String>(
                                onSelected: (value) {
                                  if (value == 'edit') {
                                    _showListingForm(
                                      documentId: doc.id,
                                      existingData: data,
                                    );
                                  } else if (value == 'delete') {
                                    _deleteListing(doc.id);
                                  } else if (value == 'status') {
                                    _changeStatus(
                                      doc.id,
                                      isAvailable
                                          ? 'Adopted'
                                          : 'Available',
                                    );
                                  }
                                },
                                itemBuilder: (context) => [
                                  const PopupMenuItem(
                                    value: 'edit',
                                    child: Text('Edit'),
                                  ),
                                  PopupMenuItem(
                                    value: 'status',
                                    child: Text(
                                      isAvailable
                                          ? 'Mark as Adopted'
                                          : 'Mark as Available',
                                    ),
                                  ),
                                  const PopupMenuItem(
                                    value: 'delete',
                                    child: Text('Delete'),
                                  ),
                                ],
                              ),
                            ],
                          ),
                          const SizedBox(height: 13),
                          Row(
                            children: [
                              const Icon(
                                Icons.location_on_outlined,
                                size: 16,
                                color: adoptionPrimary,
                              ),
                              const SizedBox(width: 5),
                              Expanded(
                                child: Text(
                                  location,
                                  style: const TextStyle(
                                    fontSize: 12,
                                    color: adoptionMuted,
                                  ),
                                ),
                              ),
                              Container(
                                padding: const EdgeInsets.symmetric(
                                  horizontal: 10,
                                  vertical: 5,
                                ),
                                decoration: BoxDecoration(
                                  color: isAvailable
                                      ? const Color(0xFFE8F1F1)
                                      : const Color(0xFFF8EAEA),
                                  borderRadius:
                                  BorderRadius.circular(20),
                                ),
                                child: Text(
                                  status,
                                  style: TextStyle(
                                    color: isAvailable
                                        ? adoptionPrimary
                                        : Colors.red.shade700,
                                    fontWeight: FontWeight.bold,
                                    fontSize: 10,
                                  ),
                                ),
                              ),
                            ],
                          ),
                          if (description.isNotEmpty) ...[
                            const SizedBox(height: 10),
                            Text(
                              description,
                              maxLines: 3,
                              overflow: TextOverflow.ellipsis,
                              style: const TextStyle(
                                color: adoptionMuted,
                                fontSize: 12,
                              ),
                            ),
                          ],
                          const SizedBox(height: 12),
                          Row(
                            children: [
                              Expanded(
                                child: OutlinedButton.icon(
                                  onPressed: () =>
                                      _showListingForm(
                                        documentId: doc.id,
                                        existingData: data,
                                      ),
                                  icon: const Icon(
                                    Icons.edit_outlined,
                                  ),
                                  label: const Text('Edit Details'),
                                  style: OutlinedButton.styleFrom(
                                    foregroundColor: adoptionPrimary,
                                  ),
                                ),
                              ),
                              const SizedBox(width: 9),
                              Expanded(
                                child: ElevatedButton(
                                  onPressed: () => _changeStatus(
                                    doc.id,
                                    isAvailable
                                        ? 'Adopted'
                                        : 'Available',
                                  ),
                                  style: ElevatedButton.styleFrom(
                                    backgroundColor: adoptionPrimary,
                                    foregroundColor: Colors.white,
                                  ),
                                  child: Text(
                                    isAvailable
                                        ? 'Mark Adopted'
                                        : 'Make Available',
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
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

  Widget _statCard(String title, String value, IconData icon) {
    return Container(
      padding: const EdgeInsets.symmetric(
        vertical: 15,
        horizontal: 8,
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
          Icon(icon, color: adoptionPrimary, size: 22),
          const SizedBox(height: 8),
          Text(
            value,
            style: const TextStyle(
              fontSize: 20,
              fontWeight: FontWeight.bold,
              color: adoptionDark,
            ),
          ),
          const SizedBox(height: 3),
          Text(
            title,
            textAlign: TextAlign.center,
            style: const TextStyle(
              fontSize: 10,
              color: adoptionMuted,
            ),
          ),
        ],
      ),
    );
  }

  Widget _emptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(30),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const Icon(
              Icons.pets_outlined,
              size: 65,
              color: adoptionPrimary,
            ),
            const SizedBox(height: 15),
            const Text(
              'No Adoption Listings Yet',
              style: TextStyle(
                fontSize: 18,
                fontWeight: FontWeight.bold,
                color: adoptionDark,
              ),
            ),
            const SizedBox(height: 8),
            const Text(
              'Add an animal to make it available for adoption.',
              textAlign: TextAlign.center,
              style: TextStyle(color: adoptionMuted),
            ),
            const SizedBox(height: 18),
            ElevatedButton.icon(
              onPressed: () => _showListingForm(),
              icon: const Icon(Icons.add),
              label: const Text('Add First Animal'),
              style: ElevatedButton.styleFrom(
                backgroundColor: adoptionPrimary,
                foregroundColor: Colors.white,
              ),
            ),
          ],
        ),
      ),
    );
  }
}
