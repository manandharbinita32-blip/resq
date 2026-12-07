
import 'package:flutter/material.dart';
import '../services/directory_service.dart';

// =======================================================
// RESQ USER THEME - MATCHING ADMIN & VETERINARY
// =======================================================

const Color background = Color(0xFFF3F6F3);
const Color ink = Color(0xFF123F33);
const Color muted = Color(0xFF718078);
const Color primaryGreen = Color(0xFF185B45);
const Color lightGreen = Color(0xFFE8F3ED);
const Color teal = Color(0xFF397D83);
const Color lightTeal = Color(0xFFE5F0EF);
const Color cardColor = Colors.white;
const Color borderColor = Color(0xFFE2EAE5);
const Color orange = Color(0xFFD58A52);

class DirectoryScreen extends StatefulWidget {
  const DirectoryScreen({super.key});

  @override
  State<DirectoryScreen> createState() => _DirectoryScreenState();
}

class _DirectoryScreenState extends State<DirectoryScreen> {
  String selectedCategory = 'All';
  String searchQuery = '';

  final DirectoryService _directoryService = DirectoryService();
  final TextEditingController _searchController =
  TextEditingController();

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  // =======================================================
  // FILTER SERVICES
  // =======================================================

  List<Map<String, dynamic>> filterServices(
      List<Map<String, dynamic>> services,
      ) {
    return services.where((service) {
      final categoryMatches = selectedCategory == 'All' ||
          service['category'] == selectedCategory;

      final query = searchQuery.toLowerCase();

      final name =
      (service['name'] ?? '').toString().toLowerCase();

      final location =
      (service['location'] ?? '').toString().toLowerCase();

      final description =
      (service['description'] ?? '').toString().toLowerCase();

      final searchMatches = query.isEmpty ||
          name.contains(query) ||
          location.contains(query) ||
          description.contains(query);

      return categoryMatches && searchMatches;
    }).toList();
  }

  // =======================================================
  // CATEGORY FILTER BUTTON
  // =======================================================

  Widget categoryButton(String category) {
    final isSelected = selectedCategory == category;

    return Expanded(
      child: GestureDetector(
        onTap: () {
          setState(() {
            selectedCategory = category;
          });
        },
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 200),
          padding: const EdgeInsets.symmetric(vertical: 13),
          decoration: BoxDecoration(
            color: isSelected ? primaryGreen : cardColor,
            borderRadius: BorderRadius.circular(13),
            border: Border.all(
              color: isSelected ? primaryGreen : borderColor,
            ),
          ),
          child: Text(
            category,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 12,
              fontWeight: FontWeight.w700,
              color: isSelected ? Colors.white : ink,
            ),
          ),
        ),
      ),
    );
  }

  // =======================================================
  // SEARCH FIELD
  // =======================================================

  Widget buildSearchField() {
    return TextField(
      controller: _searchController,
      onChanged: (value) {
        setState(() {
          searchQuery = value.trim();
        });
      },
      decoration: InputDecoration(
        hintText: 'Search by name, location or service...',
        hintStyle: const TextStyle(
          fontSize: 12,
          color: muted,
        ),
        prefixIcon: const Icon(
          Icons.search_rounded,
          color: primaryGreen,
          size: 22,
        ),
        suffixIcon: searchQuery.isNotEmpty
            ? IconButton(
          onPressed: () {
            _searchController.clear();
            setState(() {
              searchQuery = '';
            });
          },
          icon: const Icon(
            Icons.close_rounded,
            color: muted,
            size: 19,
          ),
        )
            : null,
        filled: true,
        fillColor: cardColor,
        contentPadding: const EdgeInsets.symmetric(
          vertical: 16,
          horizontal: 15,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: BorderSide.none,
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(color: borderColor),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(14),
          borderSide: const BorderSide(
            color: primaryGreen,
            width: 1.5,
          ),
        ),
      ),
    );
  }

  // =======================================================
  // SERVICE ICON
  // =======================================================

  Widget buildServiceIcon(bool isVeterinary) {
    return Container(
      height: 55,
      width: 55,
      decoration: BoxDecoration(
        color: isVeterinary ? lightTeal : lightGreen,
        borderRadius: BorderRadius.circular(16),
      ),
      child: Icon(
        isVeterinary
            ? Icons.medical_services_outlined
            : Icons.pets_rounded,
        color: isVeterinary ? teal : primaryGreen,
        size: 27,
      ),
    );
  }

  // =======================================================
  // SERVICE CARD
  // =======================================================

  Widget serviceCard(Map<String, dynamic> service) {
    final isVeterinary = service['category'] == 'Veterinary';

    final name =
        service['name']?.toString() ?? 'Unnamed Service';

    final category =
        service['category']?.toString() ?? 'Other';

    final description =
        service['description']?.toString() ?? '';

    final location =
        service['location']?.toString() ??
            'Location not available';

    final phone =
        service['phone']?.toString() ?? 'Phone not available';

    final categoryColor = isVeterinary ? teal : primaryGreen;
    final categoryBackground =
    isVeterinary ? lightTeal : lightGreen;

    return Container(
      margin: const EdgeInsets.only(bottom: 15),
      padding: const EdgeInsets.all(17),
      decoration: BoxDecoration(
        color: cardColor,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: borderColor),
        boxShadow: [
          BoxShadow(
            color: ink.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              buildServiceIcon(isVeterinary),
              const SizedBox(width: 13),

              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 15,
                        fontWeight: FontWeight.w800,
                        height: 1.3,
                      ),
                    ),
                    const SizedBox(height: 8),

                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 10,
                        vertical: 5,
                      ),
                      decoration: BoxDecoration(
                        color: categoryBackground,
                        borderRadius: BorderRadius.circular(7),
                      ),
                      child: Text(
                        category,
                        style: TextStyle(
                          color: categoryColor,
                          fontSize: 10,
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                  ],
                ),
              ),

              Icon(
                Icons.arrow_outward_rounded,
                color: categoryColor,
                size: 19,
              ),
            ],
          ),

          if (description.isNotEmpty) ...[
            const SizedBox(height: 16),
            Text(
              description,
              style: const TextStyle(
                color: muted,
                fontSize: 12,
                height: 1.6,
              ),
            ),
          ],

          const SizedBox(height: 16),
          const Divider(color: borderColor, height: 1),
          const SizedBox(height: 15),

          Row(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const Icon(
                Icons.location_on_outlined,
                color: primaryGreen,
                size: 19,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  location,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 12,
                    height: 1.4,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 12),

          Row(
            children: [
              const Icon(
                Icons.phone_outlined,
                color: primaryGreen,
                size: 18,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  phone,
                  style: const TextStyle(
                    color: ink,
                    fontSize: 12,
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  // =======================================================
  // EMPTY STATE
  // =======================================================

  Widget buildEmptyState() {
    return Center(
      child: Padding(
        padding: const EdgeInsets.all(25),
        child: Container(
          width: double.infinity,
          padding: const EdgeInsets.all(27),
          decoration: BoxDecoration(
            color: cardColor,
            borderRadius: BorderRadius.circular(20),
            border: Border.all(color: borderColor),
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              Container(
                height: 70,
                width: 70,
                decoration: BoxDecoration(
                  color: lightGreen,
                  borderRadius: BorderRadius.circular(21),
                ),
                child: const Icon(
                  Icons.search_off_rounded,
                  color: primaryGreen,
                  size: 34,
                ),
              ),
              const SizedBox(height: 18),

              const Text(
                'No services found',
                style: TextStyle(
                  color: ink,
                  fontSize: 19,
                  fontWeight: FontWeight.w800,
                ),
              ),

              const SizedBox(height: 8),

              const Text(
                'Try another category or search term to find available animal care services.',
                textAlign: TextAlign.center,
                style: TextStyle(
                  color: muted,
                  fontSize: 12,
                  height: 1.6,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =======================================================
  // MAIN SCREEN
  // =======================================================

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
          'Nearby Services',
          style: TextStyle(
            color: ink,
            fontSize: 22,
            fontWeight: FontWeight.w800,
            letterSpacing: -0.5,
          ),
        ),
      ),

      body: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: const EdgeInsets.fromLTRB(20, 8, 20, 19),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // DIRECTORY BANNER
                  Container(
                    width: double.infinity,
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: lightGreen,
                      borderRadius: BorderRadius.circular(19),
                      border: Border.all(
                        color: const Color(0xFFD5E8DC),
                      ),
                    ),
                    child: Row(
                      children: [
                        const Expanded(
                          child: Column(
                            crossAxisAlignment:
                            CrossAxisAlignment.start,
                            children: [
                              Text(
                                'RESQ DIRECTORY',
                                style: TextStyle(
                                  color: primaryGreen,
                                  fontSize: 10,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: 1.8,
                                ),
                              ),
                              SizedBox(height: 10),
                              Text(
                                'Care, close\nto you.',
                                style: TextStyle(
                                  color: ink,
                                  fontSize: 24,
                                  height: 1.15,
                                  fontWeight: FontWeight.w800,
                                  letterSpacing: -0.5,
                                ),
                              ),
                              SizedBox(height: 8),
                              Text(
                                'Find support for animals in need.',
                                style: TextStyle(
                                  color: muted,
                                  fontSize: 12,
                                ),
                              ),
                            ],
                          ),
                        ),

                        const SizedBox(width: 10),

                        Container(
                          height: 62,
                          width: 62,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(18),
                          ),
                          child: const Icon(
                            Icons.medical_services_outlined,
                            color: primaryGreen,
                            size: 30,
                          ),
                        ),
                      ],
                    ),
                  ),

                  const SizedBox(height: 18),

                  buildSearchField(),

                  const SizedBox(height: 15),

                  Row(
                    children: [
                      categoryButton('All'),
                      const SizedBox(width: 9),
                      categoryButton('Veterinary'),
                      const SizedBox(width: 9),
                      categoryButton('Rescuer'),
                    ],
                  ),
                ],
              ),
            ),

            // FIRESTORE SERVICES
            Expanded(
              child: StreamBuilder<List<Map<String, dynamic>>>(
                stream: _directoryService.getServices(),
                builder: (context, snapshot) {
                  if (snapshot.connectionState ==
                      ConnectionState.waiting) {
                    return const Center(
                      child: CircularProgressIndicator(
                        color: primaryGreen,
                        strokeWidth: 2.5,
                      ),
                    );
                  }

                  if (snapshot.hasError) {
                    return const Center(
                      child: Text(
                        'Unable to load services. Please try again.',
                        style: TextStyle(
                          color: muted,
                          fontSize: 13,
                        ),
                      ),
                    );
                  }

                  final services = snapshot.data ?? [];

                  final filteredServices =
                  filterServices(services);

                  if (filteredServices.isEmpty) {
                    return buildEmptyState();
                  }

                  return ListView(
                    padding: const EdgeInsets.fromLTRB(
                      20,
                      0,
                      20,
                      25,
                    ),
                    children: [
                      Row(
                        children: [
                          const Text(
                            'Available services',
                            style: TextStyle(
                              color: ink,
                              fontSize: 18,
                              fontWeight: FontWeight.w800,
                              letterSpacing: -0.3,
                            ),
                          ),

                          const Spacer(),

                          Text(
                            '${filteredServices.length} FOUND',
                            style: const TextStyle(
                              color: muted,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1,
                            ),
                          ),
                        ],
                      ),

                      const SizedBox(height: 15),

                      ...filteredServices.map(serviceCard),
                    ],
                  );
                },
              ),
            ),
          ],
        ),
      ),
    );
  }
}
