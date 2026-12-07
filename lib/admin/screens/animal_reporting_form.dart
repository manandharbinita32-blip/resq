
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';

class AnimalReportingForm extends StatefulWidget {
  const AnimalReportingForm({super.key});

  @override
  State<AnimalReportingForm> createState() =>
      _AnimalReportingFormState();
}

class _AnimalReportingFormState extends State<AnimalReportingForm> {
  final _formKey = GlobalKey<FormState>();

  final TextEditingController locationController =
  TextEditingController();

  final TextEditingController descriptionController =
  TextEditingController();

  final ImagePicker picker = ImagePicker();

  String? selectedAnimal;
  String? selectedCondition;

  File? selectedImage;
  bool isSaving = false;

  static const Color primaryColor = Color(0xFF397D83);
  static const int maxImageBytes = 500 * 1024;

  // SELECT ANIMAL PHOTO
  Future<void> pickImage() async {
    try {
      final XFile? image = await picker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 40,
        maxWidth: 900,
        maxHeight: 900,
      );

      if (image == null) return;

      final file = File(image.path);
      final bytes = await file.length();

      if (bytes > maxImageBytes) {
        if (!mounted) return;

        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text(
              'Photo is too large. Please choose a smaller photo.',
            ),
          ),
        );
        return;
      }

      setState(() {
        selectedImage = file;
      });
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Could not select photo: $e'),
        ),
      );
    }
  }

  // SUBMIT ANIMAL REPORT
  Future<void> submitReport() async {
    if (!_formKey.currentState!.validate()) return;

    if (selectedImage == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please select an animal photo.'),
        ),
      );
      return;
    }

    // Get currently signed-in Firebase user
    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Please log in before submitting a report.',
          ),
          backgroundColor: Colors.red,
        ),
      );
      return;
    }

    setState(() {
      isSaving = true;
    });

    try {
      final imageBytes = await selectedImage!.readAsBytes();
      final imageBase64 = base64Encode(imageBytes);

      // Save report in Firestore
      await FirebaseFirestore.instance
          .collection('animal_reports')
          .add({
        'userId': user.uid,
        'animalType': selectedAnimal,
        'condition': selectedCondition,
        'location': locationController.text.trim(),
        'description': descriptionController.text.trim(),
        'imageBase64': imageBase64,
        'status': 'Reported',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text(
            'Animal report submitted successfully!',
          ),
          backgroundColor: Colors.green,
        ),
      );

      _formKey.currentState!.reset();

      setState(() {
        selectedAnimal = null;
        selectedCondition = null;
        selectedImage = null;
      });

      locationController.clear();
      descriptionController.clear();
    } catch (e) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Failed to submit report: $e'),
          backgroundColor: Colors.red,
        ),
      );
    } finally {
      if (mounted) {
        setState(() {
          isSaving = false;
        });
      }
    }
  }

  @override
  void dispose() {
    locationController.dispose();
    descriptionController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF4F6F8),
      appBar: AppBar(
        title: const Text(
          'Report an Animal',
          style: TextStyle(
            fontWeight: FontWeight.bold,
          ),
        ),
        backgroundColor: primaryColor,
        foregroundColor: Colors.white,
        elevation: 0,
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(20),
        child: Form(
          key: _formKey,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Text(
                'Help an animal in need',
                style: TextStyle(
                  fontSize: 23,
                  fontWeight: FontWeight.bold,
                  color: Color(0xFF243B53),
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Provide the animal details and a photo '
                    'so rescuers can understand the situation.',
                style: TextStyle(
                  color: Colors.grey,
                  fontSize: 14,
                ),
              ),

              const SizedBox(height: 24),

              const Text(
                'Animal Photo',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                  fontSize: 16,
                ),
              ),

              const SizedBox(height: 10),

              GestureDetector(
                onTap: pickImage,
                child: Container(
                  width: double.infinity,
                  height: 190,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(14),
                    border: Border.all(
                      color: primaryColor.withValues(alpha: 0.4),
                    ),
                  ),
                  child: selectedImage == null
                      ? const Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_a_photo_outlined,
                        size: 45,
                        color: primaryColor,
                      ),
                      SizedBox(height: 10),
                      Text(
                        'Tap to select animal photo',
                        style: TextStyle(
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Choose a small photo from your gallery',
                        style: TextStyle(
                          color: Colors.grey,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  )
                      : ClipRRect(
                    borderRadius: BorderRadius.circular(14),
                    child: Image.file(
                      selectedImage!,
                      width: double.infinity,
                      height: 190,
                      fit: BoxFit.cover,
                    ),
                  ),
                ),
              ),

              if (selectedImage != null)
                Align(
                  alignment: Alignment.centerRight,
                  child: TextButton.icon(
                    onPressed: () {
                      setState(() {
                        selectedImage = null;
                      });
                    },
                    icon: const Icon(Icons.delete_outline),
                    label: const Text('Remove photo'),
                  ),
                ),

              const SizedBox(height: 22),

              const Text(
                'Animal Type',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: null,
                decoration: inputDecoration('Select animal type'),
                items: [
                  'Dog',
                  'Cat',
                  'Cow',
                  'Bird',
                  'Other',
                ].map((animal) {
                  return DropdownMenuItem(
                    value: animal,
                    child: Text(animal),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedAnimal = value;
                  });
                },
                validator: (value) =>
                value == null
                    ? 'Please select animal type'
                    : null,
              ),

              const SizedBox(height: 20),

              const Text(
                'Animal Condition',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              DropdownButtonFormField<String>(
                initialValue: null,
                decoration: inputDecoration('Select condition'),
                items: [
                  'Injured',
                  'Sick',
                  'Abandoned',
                  'Trapped',
                  'Healthy',
                  'Other',
                ].map((condition) {
                  return DropdownMenuItem(
                    value: condition,
                    child: Text(condition),
                  );
                }).toList(),
                onChanged: (value) {
                  setState(() {
                    selectedCondition = value;
                  });
                },
                validator: (value) =>
                value == null
                    ? 'Please select condition'
                    : null,
              ),

              const SizedBox(height: 20),

              const Text(
                'Location',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: locationController,
                decoration: inputDecoration(
                  'Enter animal location',
                  icon: Icons.location_on_outlined,
                ),
                validator: (value) =>
                value == null || value.trim().isEmpty
                    ? 'Please enter location'
                    : null,
              ),

              const SizedBox(height: 20),

              const Text(
                'Description',
                style: TextStyle(
                  fontWeight: FontWeight.bold,
                ),
              ),

              const SizedBox(height: 8),

              TextFormField(
                controller: descriptionController,
                maxLines: 4,
                decoration: inputDecoration(
                  'Describe the animal and situation',
                ),
                validator: (value) =>
                value == null || value.trim().isEmpty
                    ? 'Please enter a description'
                    : null,
              ),

              const SizedBox(height: 28),

              SizedBox(
                width: double.infinity,
                height: 52,
                child: ElevatedButton.icon(
                  onPressed: isSaving ? null : submitReport,
                  icon: isSaving
                      ? const SizedBox(
                    height: 20,
                    width: 20,
                    child: CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : const Icon(Icons.send),
                  label: Text(
                    isSaving
                        ? 'Submitting...'
                        : 'Submit Report',
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: primaryColor,
                    foregroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 20),
            ],
          ),
        ),
      ),
    );
  }

  // COMMON INPUT DECORATION
  InputDecoration inputDecoration(
      String hint, {
        IconData? icon,
      }) {
    return InputDecoration(
      hintText: hint,
      prefixIcon: icon == null ? null : Icon(icon),
      filled: true,
      fillColor: Colors.white,
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(12),
        borderSide: const BorderSide(
          color: Color(0xFFE0E5E9),
        ),
      ),
    );
  }
}
