import 'package:flutter/material.dart';

class RescueReportScreen extends StatefulWidget {
  const RescueReportScreen({super.key});

  @override
  State<RescueReportScreen> createState() => _RescueReportScreenState();
}

class _RescueReportScreenState extends State<RescueReportScreen> {
  final _formKey = GlobalKey<FormState>();

  String? _animalType;
  String? _condition;

  final _descriptionController = TextEditingController();
  final _locationController = TextEditingController();

  @override
  void dispose() {
    _descriptionController.dispose();
    _locationController.dispose();
    super.dispose();
  }

  void _reviewReport() {
    if (_formKey.currentState!.validate()) {
      showDialog(
        context: context,
        builder: (context) => AlertDialog(
          title: const Text('Report Preview'),
          content: SingleChildScrollView(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Animal: $_animalType'),
                Text('Condition: $_condition'),
                Text('Description: ${_descriptionController.text}'),
                Text('Location: ${_locationController.text}'),
                const SizedBox(height: 16),
                const Text(
                  'This is a preview only. '
                  'The report has not been saved or submitted.',
                ),
              ],
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: const Text('Close'),
            ),
          ],
        ),
      );
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Report an Animal')),
      body: SafeArea(
        child: Form(
          key: _formKey,
          child: ListView(
            padding: const EdgeInsets.all(20),
            children: [
              const Card(
                color: Color(0xFFFFF0DD),
                child: Padding(
                  padding: EdgeInsets.all(16),
                  child: Text(
                    'Safety First: Keep a safe distance '
                    'from injured or dangerous animals. '
                    'Do not put yourself at risk.',
                  ),
                ),
              ),

              const SizedBox(height: 20),

              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Animal Type',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Dog', child: Text('Dog')),
                  DropdownMenuItem(value: 'Cat', child: Text('Cat')),
                  DropdownMenuItem(value: 'Bird', child: Text('Bird')),
                  DropdownMenuItem(value: 'Other', child: Text('Other')),
                ],
                onChanged: (value) {
                  setState(() {
                    _animalType = value;
                  });
                },
                validator: (value) =>
                    value == null ? 'Select an animal type' : null,
              ),

              const SizedBox(height: 16),

              DropdownButtonFormField<String>(
                decoration: const InputDecoration(
                  labelText: 'Animal Condition',
                  border: OutlineInputBorder(),
                ),
                items: const [
                  DropdownMenuItem(value: 'Injured', child: Text('Injured')),
                  DropdownMenuItem(value: 'Sick', child: Text('Sick')),
                  DropdownMenuItem(
                    value: 'Abandoned',
                    child: Text('Abandoned'),
                  ),
                  DropdownMenuItem(value: 'Trapped', child: Text('Trapped')),
                  DropdownMenuItem(value: 'Unknown', child: Text('Unknown')),
                ],
                onChanged: (value) {
                  setState(() {
                    _condition = value;
                  });
                },
                validator: (value) =>
                    value == null ? 'Select a condition' : null,
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _descriptionController,
                maxLines: 4,
                decoration: const InputDecoration(
                  labelText: 'Description',
                  hintText: 'Describe the animal situation',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a description';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 16),

              TextFormField(
                controller: _locationController,
                decoration: const InputDecoration(
                  labelText: 'Location',
                  hintText: 'Enter street or landmark',
                  prefixIcon: Icon(Icons.location_on),
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Enter a location';
                  }
                  return null;
                },
              ),

              const SizedBox(height: 24),

              FilledButton.icon(
                onPressed: _reviewReport,
                icon: const Icon(Icons.check_circle_outline),
                label: const Text('Review Report'),
                style: FilledButton.styleFrom(
                  backgroundColor: const Color(0xFF205A43),
                  padding: const EdgeInsets.all(16),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
