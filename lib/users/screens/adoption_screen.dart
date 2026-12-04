
import 'package:flutter/material.dart';

class AdoptionScreen extends StatefulWidget {
  const AdoptionScreen({super.key});

  @override
  State<AdoptionScreen> createState() => _AdoptionScreenState();
}

class _AdoptionScreenState extends State<AdoptionScreen> {
  static const Color background = Color(0xFFF8F6F1);
  static const Color ink = Color(0xFF252923);
  static const Color muted = Color(0xFF85877F);
  static const Color rust = Color(0xFFB66F52);
  static const Color paleRust = Color(0xFFF0E5DD);
  static const Color white = Colors.white;
  static const Color border = Color(0xFFEAE6DF);

  String selectedCategory = 'All';
  String searchQuery = '';

  final Set<String> favouriteAnimals = {};
  final TextEditingController searchController = TextEditingController();

  final List<Map<String, String>> animals = [
    {
      'name': 'Milo',
      'type': 'Dog',
      'age': '2 years',
      'location': 'Kathmandu, Nepal',
      'description':
      'Friendly and playful dog looking for a loving home.',
    },
    {
      'name': 'Bella',
      'type': 'Dog',
      'age': '1 year',
      'location': 'Lalitpur, Nepal',
      'description': 'Gentle and affectionate companion.',
    },
    {
      'name': 'Whiskers',
      'type': 'Cat',
      'age': '8 months',
      'location': 'Bhaktapur, Nepal',
      'description': 'A calm and curious cat waiting for a family.',
    },
    {
      'name': 'Buddy',
      'type': 'Dog',
      'age': '3 years',
      'location': 'Kathmandu, Nepal',
      'description': 'An energetic dog who loves attention.',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  void toggleFavourite(String name) {
    final isSaved = favouriteAnimals.contains(name);

    setState(() {
      if (isSaved) {
        favouriteAnimals.remove(name);
      } else {
        favouriteAnimals.add(name);
      }
    });

    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Text(
          isSaved
              ? '$name removed from favourites.'
              : '$name added to favourites.',
        ),
        duration: const Duration(seconds: 2),
        backgroundColor: ink,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  Widget categoryChip(String category) {
    final selected = selectedCategory == category;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = category;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 180),
        padding: const EdgeInsets.symmetric(
          horizontal: 20,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: selected ? rust : white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: selected ? rust : border,
          ),
        ),
        child: Text(
          category,
          style: TextStyle(
            color: selected ? white : ink,
            fontSize: 13,
            fontWeight: FontWeight.w600,
          ),
        ),
      ),
    );
  }

  void showAnimalDetails(Map<String, String> animal) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        child: Padding(
          padding: const EdgeInsets.all(22),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                children: [
                  Expanded(
                    child: Text(
                      animal['name']!,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 23,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(dialogContext),
                    icon: const Icon(Icons.close),
                    color: muted,
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Container(
                padding: const EdgeInsets.symmetric(
                  horizontal: 12,
                  vertical: 6,
                ),
                decoration: BoxDecoration(
                  color: paleRust,
                  borderRadius: BorderRadius.circular(20),
                ),
                child: Text(
                  '${animal['type']} looking for a home',
                  style: const TextStyle(
                    color: rust,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 17),
              Text(
                animal['description']!,
                style: const TextStyle(
                  color: muted,
                  fontSize: 14,
                  height: 1.6,
                ),
              ),
              const SizedBox(height: 20),
              _detailRow(Icons.pets_outlined, animal['type']!),
              const SizedBox(height: 13),
              _detailRow(Icons.cake_outlined, animal['age']!),
              const SizedBox(height: 13),
              _detailRow(
                Icons.location_on_outlined,
                animal['location']!,
              ),
              const SizedBox(height: 20),
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(13),
                decoration: BoxDecoration(
                  color: paleRust,
                  borderRadius: BorderRadius.circular(12),
                ),
                child: const Text(
                  'Adoption enquiries will be available soon.',
                  textAlign: TextAlign.center,
                  style: TextStyle(
                    color: rust,
                    fontSize: 12,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ),
              const SizedBox(height: 12),
              SizedBox(
                width: double.infinity,
                height: 46,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(dialogContext),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: rust,
                    foregroundColor: white,
                    elevation: 0,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(12),
                    ),
                  ),
                  child: const Text(
                    'Close',
                    style: TextStyle(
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

  Widget _detailRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          height: 35,
          width: 35,
          decoration: BoxDecoration(
            color: paleRust,
            borderRadius: BorderRadius.circular(10),
          ),
          child: Icon(
            icon,
            size: 18,
            color: rust,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: ink,
              fontSize: 13,
              fontWeight: FontWeight.w500,
            ),
          ),
        ),
      ],
    );
  }

  Widget animalCard(Map<String, String> animal) {
    final name = animal['name']!;
    final isFavourite = favouriteAnimals.contains(name);
    final isCat = animal['type'] == 'Cat';

    return Container(
      margin: const EdgeInsets.only(bottom: 19),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: ink.withValues(alpha: 0.035),
            blurRadius: 12,
            offset: const Offset(0, 5),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            height: 175,
            width: double.infinity,
            decoration: const BoxDecoration(
              gradient: LinearGradient(
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
                colors: [
                  Color(0xFFF3E9E0),
                  Color(0xFFE9D8CA),
                ],
              ),
            ),
            child: Stack(
              children: [
                Positioned(
                  right: -15,
                  bottom: -35,
                  child: Icon(
                    Icons.pets,
                    size: 155,
                    color: rust.withValues(alpha: 0.07),
                  ),
                ),
                Center(
                  child: Container(
                    height: 105,
                    width: 105,
                    decoration: BoxDecoration(
                      color: white.withValues(alpha: 0.65),
                      shape: BoxShape.circle,
                    ),
                    child: Icon(
                      isCat
                          ? Icons.cruelty_free_outlined
                          : Icons.pets_outlined,
                      size: 58,
                      color: rust,
                    ),
                  ),
                ),
                Positioned(
                  top: 14,
                  left: 14,
                  child: Container(
                    padding: const EdgeInsets.symmetric(
                      horizontal: 13,
                      vertical: 7,
                    ),
                    decoration: BoxDecoration(
                      color: white,
                      borderRadius: BorderRadius.circular(20),
                    ),
                    child: Text(
                      animal['type']!.toUpperCase(),
                      style: const TextStyle(
                        color: rust,
                        fontSize: 10,
                        fontWeight: FontWeight.w700,
                        letterSpacing: 1,
                      ),
                    ),
                  ),
                ),
                Positioned(
                  top: 10,
                  right: 10,
                  child: Material(
                    color: white,
                    shape: const CircleBorder(),
                    child: IconButton(
                      onPressed: () => toggleFavourite(name),
                      icon: Icon(
                        isFavourite
                            ? Icons.favorite
                            : Icons.favorite_border,
                        color: isFavourite ? rust : ink,
                        size: 21,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.fromLTRB(17, 16, 17, 17),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    Expanded(
                      child: Text(
                        name,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 21,
                          fontWeight: FontWeight.bold,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: const Color(0xFFF5F0E8),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        animal['age']!,
                        style: const TextStyle(
                          color: Color(0xFF806B58),
                          fontSize: 11,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Text(
                  animal['description']!,
                  style: const TextStyle(
                    color: muted,
                    fontSize: 13,
                    height: 1.5,
                  ),
                ),
                const SizedBox(height: 13),
                Row(
                  children: [
                    const Icon(
                      Icons.location_on_outlined,
                      color: rust,
                      size: 17,
                    ),
                    const SizedBox(width: 5),
                    Expanded(
                      child: Text(
                        animal['location']!,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w500,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 46,
                  child: ElevatedButton(
                    onPressed: () => showAnimalDetails(animal),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: rust,
                      foregroundColor: white,
                      elevation: 0,
                      shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12),
                      ),
                    ),
                    child: const Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          'Meet this animal',
                          style: TextStyle(
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(Icons.arrow_forward, size: 16),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final filteredAnimals = animals.where((animal) {
      final categoryMatches = selectedCategory == 'All' ||
          animal['type'] == selectedCategory;

      final query = searchQuery.toLowerCase();

      final searchMatches =
          animal['name']!.toLowerCase().contains(query) ||
              animal['location']!.toLowerCase().contains(query);

      return categoryMatches && searchMatches;
    }).toList();

    return Scaffold(
      backgroundColor: background,
      appBar: AppBar(
        backgroundColor: background,
        foregroundColor: ink,
        elevation: 0,
        scrolledUnderElevation: 0,
        title: const Text(
          'Adoption',
          style: TextStyle(
            color: ink,
            fontSize: 22,
            fontWeight: FontWeight.bold,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Container(
                width: double.infinity,
                padding: const EdgeInsets.all(19),
                decoration: BoxDecoration(
                  color: paleRust,
                  borderRadius: BorderRadius.circular(18),
                ),
                child: Row(
                  children: [
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          const Text(
                            'A home. A new beginning.',
                            style: TextStyle(
                              color: ink,
                              fontSize: 19,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                          const SizedBox(height: 7),
                          Text(
                            'Meet your new companion and give an animal a second chance.',
                            style: TextStyle(
                              color: ink.withValues(alpha: 0.7),
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 12),
                    Container(
                      height: 54,
                      width: 54,
                      decoration: BoxDecoration(
                        color: white.withValues(alpha: 0.75),
                        borderRadius: BorderRadius.circular(16),
                      ),
                      child: const Icon(
                        Icons.favorite_outline,
                        color: rust,
                        size: 28,
                      ),
                    ),
                  ],
                ),
              ),

              const SizedBox(height: 25),

              const Text(
                'Find your new friend',
                style: TextStyle(
                  color: ink,
                  fontSize: 20,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const SizedBox(height: 6),
              const Text(
                'Meet animals waiting for a loving family.',
                style: TextStyle(
                  color: muted,
                  fontSize: 13,
                ),
              ),

              const SizedBox(height: 18),

              TextField(
                controller: searchController,
                onChanged: (value) {
                  setState(() {
                    searchQuery = value.trim();
                  });
                },
                decoration: InputDecoration(
                  hintText: 'Search by name or location',
                  hintStyle: const TextStyle(
                    color: muted,
                    fontSize: 13,
                  ),
                  prefixIcon: const Icon(
                    Icons.search,
                    color: rust,
                  ),
                  filled: true,
                  fillColor: white,
                  contentPadding: const EdgeInsets.symmetric(
                    vertical: 16,
                  ),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: BorderSide.none,
                  ),
                  enabledBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(color: border),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(13),
                    borderSide: const BorderSide(
                      color: rust,
                      width: 1.3,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 17),

              SingleChildScrollView(
                scrollDirection: Axis.horizontal,
                child: Row(
                  children: [
                    categoryChip('All'),
                    const SizedBox(width: 9),
                    categoryChip('Dog'),
                    const SizedBox(width: 9),
                    categoryChip('Cat'),
                  ],
                ),
              ),

              const SizedBox(height: 24),

              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Animals available',
                    style: TextStyle(
                      color: ink,
                      fontSize: 17,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                  Text(
                    '${filteredAnimals.length} found',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 12,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 15),

              if (filteredAnimals.isEmpty)
                Container(
                  width: double.infinity,
                  padding: const EdgeInsets.all(30),
                  decoration: BoxDecoration(
                    color: white,
                    borderRadius: BorderRadius.circular(17),
                    border: Border.all(color: border),
                  ),
                  child: const Column(
                    children: [
                      Icon(
                        Icons.search_off,
                        size: 42,
                        color: muted,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No animals found',
                        style: TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w600,
                          fontSize: 15,
                        ),
                      ),
                      SizedBox(height: 5),
                      Text(
                        'Try another name or category.',
                        style: TextStyle(
                          color: muted,
                          fontSize: 12,
                        ),
                      ),
                    ],
                  ),
                )
              else
                ...filteredAnimals.map(animalCard),
            ],
          ),
        ),
      ),
    );
  }
}
