
import 'dart:convert';
import 'dart:io';

import 'package:flutter/material.dart';
import 'package:cloud_firestore/cloud_firestore.dart';
import 'package:firebase_auth/firebase_auth.dart';
import 'package:image_picker/image_picker.dart';
import 'package:http/http.dart' as http;

class ReportScreen extends StatefulWidget {
  const ReportScreen({super.key});

  @override
  State<ReportScreen> createState() => _ReportScreenState();
}

class _ReportScreenState extends State<ReportScreen> {
  static const Color background = Color(0xFFF8F6F1);
  static const Color ink = Color(0xFF252923);
  static const Color muted = Color(0xFF85877F);
  static const Color rust = Color(0xFFB66F52);
  static const Color paleRust = Color(0xFFF0E5DD);
  static const Color white = Colors.white;
  static const Color softGrey = Color(0xFFEAE8E2);

  static const String cloudName = 'h0wfxxpq';
  static const String uploadPreset = 'resq_reports';

  final locationController = TextEditingController();
  final descriptionController = TextEditingController();
  final otherAnimalController = TextEditingController();
  final otherConditionController = TextEditingController();

  final ImagePicker imagePicker = ImagePicker();

  XFile? selectedImage;

  String selectedAnimal = 'Dog';
  String selectedCondition = 'Injured';

  bool isSubmitting = false;

  @override
  void dispose() {
    locationController.dispose();
    descriptionController.dispose();
    otherAnimalController.dispose();
    otherConditionController.dispose();
    super.dispose();
  }

  Future<void> pickImage() async {
    try {
      final XFile? image = await imagePicker.pickImage(
        source: ImageSource.gallery,
        imageQuality: 80,
      );

      if (image != null && mounted) {
        setState(() {
          selectedImage = image;
        });
      }
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Could not select photo: $error')),
      );
    }
  }

  Future<String> uploadImageToCloudinary() async {
    if (selectedImage == null) return '';

    final uri = Uri.parse(
      'https://api.cloudinary.com/v1_1/$cloudName/image/upload',
    );

    final request = http.MultipartRequest('POST', uri);
    request.fields['upload_preset'] = uploadPreset;

    request.files.add(
      await http.MultipartFile.fromPath(
        'file',
        selectedImage!.path,
      ),
    );

    final response = await request.send();
    final responseBody = await response.stream.bytesToString();

    if (response.statusCode == 200) {
      final data = jsonDecode(responseBody);
      return data['secure_url'];
    }

    throw Exception('Cloudinary upload failed: $responseBody');
  }

  Future<void> submitReport() async {
    if (locationController.text.trim().isEmpty ||
        descriptionController.text.trim().isEmpty ||
        (selectedAnimal == 'Other' &&
            otherAnimalController.text.trim().isEmpty) ||
        (selectedCondition == 'Other' &&
            otherConditionController.text.trim().isEmpty)) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please complete the required fields.'),
        ),
      );
      return;
    }

    final user = FirebaseAuth.instance.currentUser;

    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Please log in before submitting a report.'),
        ),
      );
      return;
    }

    setState(() => isSubmitting = true);

    try {
      String photoUrl = '';

      if (selectedImage != null) {
        photoUrl = await uploadImageToCloudinary();
      }

      await FirebaseFirestore.instance.collection('reports').add({
        'userId': user.uid,
        'animalType': selectedAnimal == 'Other'
            ? otherAnimalController.text.trim()
            : selectedAnimal,
        'condition': selectedCondition == 'Other'
            ? otherConditionController.text.trim()
            : selectedCondition,
        'location': locationController.text.trim(),
        'description': descriptionController.text.trim(),
        'photoUrl': photoUrl,
        'status': 'Reported',
        'createdAt': FieldValue.serverTimestamp(),
      });

      if (!mounted) return;

      locationController.clear();
      descriptionController.clear();
      otherAnimalController.clear();
      otherConditionController.clear();

      setState(() {
        selectedAnimal = 'Dog';
        selectedCondition = 'Injured';
        selectedImage = null;
      });

      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(
          content: Text('Your animal report was submitted successfully.'),
        ),
      );
    } catch (error) {
      if (!mounted) return;

      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text('Failed to submit report: $error')),
      );
    } finally {
      if (mounted) {
        setState(() => isSubmitting = false);
      }
    }
  }

  // Smaller, lighter ResQ introduction banner
  Widget buildHeader() {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(21),
      decoration: BoxDecoration(
        color: paleRust,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(
          color: const Color(0xFFE7D5C9),
        ),
      ),
      child: Row(
        children: [
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'RESQ COMMUNITY',
                  style: TextStyle(
                    color: rust,
                    fontSize: 11,
                    fontWeight: FontWeight.w800,
                    letterSpacing: 2,
                  ),
                ),
                const SizedBox(height: 12),
                const Text(
                  'Help an animal\nin need.',
                  style: TextStyle(
                    color: ink,
                    fontSize: 27,
                    height: 1.15,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.7,
                  ),
                ),
                const SizedBox(height: 9),
                const Text(
                  'Share the details and help connect an animal with care.',
                  style: TextStyle(
                    color: Color(0xFF77766F),
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(width: 10),
          Container(
            height: 64,
            width: 64,
            decoration: BoxDecoration(
              color: white.withValues(alpha: 0.75),
              borderRadius: BorderRadius.circular(18),
            ),
            child: const Icon(
              Icons.pets_rounded,
              color: rust,
              size: 34,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildStepIndicator() {
    final steps = [
      ['01', 'PHOTO'],
      ['02', 'DETAILS'],
      ['03', 'LOCATION'],
      ['04', 'DESCRIPTION'],
    ];

    return Container(
      padding: const EdgeInsets.symmetric(
        horizontal: 14,
        vertical: 16,
      ),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(16),
        border: Border.all(color: softGrey),
      ),
      child: Row(
        children: List.generate(steps.length, (index) {
          return Expanded(
            child: Column(
              children: [
                Text(
                  steps[index][0],
                  style: TextStyle(
                    color: index == 0 ? rust : muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w800,
                  ),
                ),
                const SizedBox(height: 6),
                Container(
                  height: 3,
                  margin: const EdgeInsets.symmetric(horizontal: 3),
                  decoration: BoxDecoration(
                    color: index == 0 ? rust : softGrey,
                    borderRadius: BorderRadius.circular(10),
                  ),
                ),
                const SizedBox(height: 7),
                Text(
                  steps[index][1],
                  maxLines: 1,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 9,
                    fontWeight: FontWeight.w700,
                    letterSpacing: 0.3,
                  ),
                ),
              ],
            ),
          );
        }),
      ),
    );
  }

  Widget sectionHeading(
      String number,
      String title,
      String subtitle,
      ) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 13),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Container(
            height: 42,
            width: 42,
            alignment: Alignment.center,
            decoration: BoxDecoration(
              color: paleRust,
              borderRadius: BorderRadius.circular(13),
            ),
            child: Text(
              number,
              style: const TextStyle(
                color: rust,
                fontSize: 15,
                fontWeight: FontWeight.w800,
              ),
            ),
          ),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  title,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 19,
                    fontWeight: FontWeight.w800,
                    letterSpacing: -0.4,
                  ),
                ),
                const SizedBox(height: 3),
                Text(
                  subtitle,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildPhotoUpload() {
    return GestureDetector(
      onTap: isSubmitting ? null : pickImage,
      child: Container(
        width: double.infinity,
        height: 205,
        decoration: BoxDecoration(
          color: const Color(0xFFF1EAE3),
          borderRadius: BorderRadius.circular(19),
          border: Border.all(
            color: const Color(0xFFE3D2C6),
            width: 1.2,
          ),
        ),
        child: selectedImage == null
            ? Stack(
          children: [
            Positioned(
              right: 15,
              top: 13,
              child: Icon(
                Icons.pets_rounded,
                size: 92,
                color: rust.withValues(alpha: 0.10),
              ),
            ),
            Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Container(
                    height: 59,
                    width: 59,
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(18),
                    ),
                    child: const Icon(
                      Icons.add_a_photo_outlined,
                      color: rust,
                      size: 27,
                    ),
                  ),
                  const SizedBox(height: 13),
                  const Text(
                    'Add an animal photo',
                    style: TextStyle(
                      color: ink,
                      fontSize: 16,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const SizedBox(height: 6),
                  const Text(
                    'Choose a clear photo from your gallery',
                    style: TextStyle(
                      color: muted,
                      fontSize: 12,
                    ),
                  ),
                  const SizedBox(height: 12),
                  Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 15,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: rust,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: const Text(
                      'CHOOSE PHOTO',
                      style: TextStyle(
                        color: white,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        )
            : ClipRRect(
          borderRadius: BorderRadius.circular(18),
          child: Stack(
            fit: StackFit.expand,
            children: [
              Image.file(
                File(selectedImage!.path),
                fit: BoxFit.cover,
              ),
              Positioned(
                top: 12,
                right: 12,
                child: GestureDetector(
                  onTap: () {
                    setState(() => selectedImage = null);
                  },
                  child: Container(
                    padding: const EdgeInsets.all(9),
                    decoration: const BoxDecoration(
                      color: white,
                      shape: BoxShape.circle,
                    ),
                    child: const Icon(
                      Icons.close,
                      color: ink,
                      size: 19,
                    ),
                  ),
                ),
              ),
              Positioned(
                bottom: 0,
                left: 0,
                right: 0,
                child: Container(
                  color: Colors.black54,
                  padding: const EdgeInsets.all(11),
                  child: const Text(
                    'Tap to change photo',
                    textAlign: TextAlign.center,
                    style: TextStyle(
                      color: white,
                      fontSize: 13,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget fieldLabel(String label) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 9),
      child: Text(
        label,
        style: const TextStyle(
          color: ink,
          fontSize: 14,
          fontWeight: FontWeight.w700,
        ),
      ),
    );
  }

  InputDecoration fieldDecoration(
      String hint,
      IconData icon,
      ) {
    return InputDecoration(
      hintText: hint,
      hintStyle: const TextStyle(
        color: muted,
        fontSize: 13,
      ),
      prefixIcon: Icon(
        icon,
        color: rust,
        size: 21,
      ),
      filled: true,
      fillColor: background,
      contentPadding: const EdgeInsets.symmetric(
        horizontal: 15,
        vertical: 17,
      ),
      border: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: BorderSide.none,
      ),
      enabledBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(color: softGrey),
      ),
      focusedBorder: OutlineInputBorder(
        borderRadius: BorderRadius.circular(13),
        borderSide: const BorderSide(
          color: rust,
          width: 1.5,
        ),
      ),
    );
  }

  Widget formPanel({required Widget child}) {
    return Container(
      width: double.infinity,
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(18),
        border: Border.all(color: softGrey),
      ),
      child: child,
    );
  }

  Widget buildOtherField(
      String label,
      String hint,
      TextEditingController controller,
      ) {
    return Padding(
      padding: const EdgeInsets.only(top: 16),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel(label),
          TextField(
            controller: controller,
            decoration: fieldDecoration(
              hint,
              Icons.edit_outlined,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildAnimalDetails() {
    return formPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel('What animal did you find?'),
          DropdownButtonFormField<String>(
            value: selectedAnimal,
            isExpanded: true,
            decoration: fieldDecoration(
              'Select animal',
              Icons.pets_outlined,
            ),
            items: ['Dog', 'Cat', 'Other']
                .map(
                  (animal) => DropdownMenuItem(
                value: animal,
                child: Text(animal),
              ),
            )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => selectedAnimal = value);
              }
            },
          ),
          if (selectedAnimal == 'Other')
            buildOtherField(
              'Specify animal type',
              'e.g. Cow, goat, bird...',
              otherAnimalController,
            ),
          const SizedBox(height: 21),
          fieldLabel('What is the animal\'s condition?'),
          DropdownButtonFormField<String>(
            value: selectedCondition,
            isExpanded: true,
            decoration: fieldDecoration(
              'Select condition',
              Icons.health_and_safety_outlined,
            ),
            items: [
              'Injured',
              'Sick',
              'Abandoned',
              'Lost',
              'Trapped',
              'Other',
            ]
                .map(
                  (condition) => DropdownMenuItem(
                value: condition,
                child: Text(condition),
              ),
            )
                .toList(),
            onChanged: (value) {
              if (value != null) {
                setState(() => selectedCondition = value);
              }
            },
          ),
          if (selectedCondition == 'Other')
            buildOtherField(
              'Specify condition',
              'Describe the animal condition...',
              otherConditionController,
            ),
        ],
      ),
    );
  }

  Widget buildLocation() {
    return formPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel('Where did you find the animal?'),
          TextField(
            controller: locationController,
            decoration: fieldDecoration(
              'Enter street, area or landmark',
              Icons.location_on_outlined,
            ),
          ),
          const SizedBox(height: 10),
          const Row(
            children: [
              Icon(
                Icons.info_outline_rounded,
                color: muted,
                size: 15,
              ),
              SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Add a nearby landmark to help rescuers find the animal.',
                  style: TextStyle(
                    color: muted,
                    fontSize: 11,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget buildDescription() {
    return formPanel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          fieldLabel('Tell us what happened'),
          TextField(
            controller: descriptionController,
            maxLines: 5,
            decoration: InputDecoration(
              hintText:
              'Describe the animal, its condition and the help it needs...',
              hintStyle: const TextStyle(
                color: muted,
                fontSize: 13,
                height: 1.5,
              ),
              filled: true,
              fillColor: background,
              contentPadding: const EdgeInsets.all(15),
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: BorderSide.none,
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(color: softGrey),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(13),
                borderSide: const BorderSide(
                  color: rust,
                  width: 1.5,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      height: 58,
      child: ElevatedButton(
        onPressed: isSubmitting ? null : submitReport,
        style: ElevatedButton.styleFrom(
          backgroundColor: rust,
          foregroundColor: white,
          disabledBackgroundColor: rust.withValues(alpha: 0.5),
          elevation: 0,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(14),
          ),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            if (isSubmitting)
              const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: white,
                  strokeWidth: 2,
                ),
              )
            else
              const Icon(Icons.arrow_forward_rounded, size: 20),
            const SizedBox(width: 10),
            Text(
              isSubmitting ? 'Submitting report...' : 'Submit animal report',
              style: const TextStyle(
                fontSize: 16,
                fontWeight: FontWeight.w800,
              ),
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        surfaceTintColor: background,
        titleSpacing: 20,
        title: const Text(
          'Report an Animal',
          style: TextStyle(
            color: ink,
            fontSize: 23,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.6,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 10, 20, 35),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildHeader(),
              const SizedBox(height: 20),
              buildStepIndicator(),
              const SizedBox(height: 30),

              sectionHeading(
                '01',
                'Animal photo',
                'A picture helps rescuers identify the animal.',
              ),
              buildPhotoUpload(),

              const SizedBox(height: 29),

              sectionHeading(
                '02',
                'Animal details',
                'Tell us a little about the animal.',
              ),
              buildAnimalDetails(),

              const SizedBox(height: 29),

              sectionHeading(
                '03',
                'Location',
                'Help the rescue team find the animal.',
              ),
              buildLocation(),

              const SizedBox(height: 29),

              sectionHeading(
                '04',
                'What happened?',
                'Share any important details about the situation.',
              ),
              buildDescription(),

              const SizedBox(height: 28),
              buildSubmitButton(),
              const SizedBox(height: 17),

              const Center(
                child: Text(
                  'Every small action can make a difference.',
                  style: TextStyle(
                    color: muted,
                    fontSize: 12,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
