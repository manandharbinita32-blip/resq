
import 'package:flutter/material.dart';

// =======================================================
// RESQ ADOPTION - USER THEME
// =======================================================

class AdoptionScreen extends StatefulWidget {
  const AdoptionScreen({super.key});

  @override
  State<AdoptionScreen> createState() => _AdoptionScreenState();
}

class _AdoptionScreenState extends State<AdoptionScreen> {
  static const Color background = Color(0xFFF3F6F3);
  static const Color ink = Color(0xFF123F33);
  static const Color muted = Color(0xFF718078);
  static const Color green = Color(0xFF185B45);
  static const Color lightGreen = Color(0xFFE8F3ED);
  static const Color teal = Color(0xFF397D83);
  static const Color lightTeal = Color(0xFFE5F0EF);
  static const Color white = Colors.white;
  static const Color border = Color(0xFFE2EAE5);

  String selectedCategory = 'All';
  String searchQuery = '';

  final Set<String> favouriteAnimals = {};
  final TextEditingController searchController =
  TextEditingController();

  // Sample adoption animals with photos
  final List<Map<String, String>> animals = [
    {
      'name': 'Milo',
      'type': 'Dog',
      'age': '2 years',
      'location': 'Kathmandu, Nepal',
      'description':
      'Friendly and playful dog looking for a loving home.',
      'image':
      'https://images.unsplash.com/photo-1552053831-71594a27632d?auto=format&fit=crop&w=1000&q=85',
    },
    {
      'name': 'Bella',
      'type': 'Dog',
      'age': '1 year',
      'location': 'Lalitpur, Nepal',
      'description':
      'Gentle and affectionate companion who loves spending time with people.',
      'image':
      'https://images.unsplash.com/photo-1543466835-00a7907e9de1?auto=format&fit=crop&w=1000&q=85',
    },
    {
      'name': 'Whiskers',
      'type': 'Cat',
      'age': '8 months',
      'location': 'Bhaktapur, Nepal',
      'description':
      'A calm and curious cat waiting for a caring family.',
      'image':
      'https://images.unsplash.com/photo-1573865526739-10659fec78a5?auto=format&fit=crop&w=1000&q=85',
    },
    {
      'name': 'Buddy',
      'type': 'Dog',
      'age': '3 years',
      'location': 'Kathmandu, Nepal',
      'description':
      'An energetic and loving dog who enjoys attention and playtime.',
      'image':
      'https://images.unsplash.com/photo-1548199973-03cce0bbc87b?auto=format&fit=crop&w=1000&q=85',
    },
  ];

  @override
  void dispose() {
    searchController.dispose();
    super.dispose();
  }

  // =======================================================
  // FAVOURITES
  // =======================================================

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
        backgroundColor: green,
        behavior: SnackBarBehavior.floating,
      ),
    );
  }

  // =======================================================
  // CATEGORY FILTER
  // =======================================================

  Widget categoryChip(String category) {
    final selected = selectedCategory == category;

    return GestureDetector(
      onTap: () {
        setState(() {
          selectedCategory = category;
        });
      },
      child: AnimatedContainer(
        duration: const Duration(milliseconds: 200),
        padding: const EdgeInsets.symmetric(
          horizontal: 22,
          vertical: 11,
        ),
        decoration: BoxDecoration(
          color: selected ? green : white,
          borderRadius: BorderRadius.circular(25),
          border: Border.all(
            color: selected ? green : border,
          ),
        ),
        child: Text(
          category,
          style: TextStyle(
            color: selected ? white : ink,
            fontSize: 13,
            fontWeight: FontWeight.w700,
          ),
        ),
      ),
    );
  }

  // =======================================================
  // ANIMAL PHOTO
  // =======================================================

  Widget animalImage(
      String imageUrl, {
        double height = 190,
      }) {
    return Image.network(
      imageUrl,
      height: height,
      width: double.infinity,
      fit: BoxFit.cover,
      loadingBuilder: (context, child, progress) {
        if (progress == null) return child;

        return Container(
          height: height,
          color: lightGreen,
          alignment: Alignment.center,
          child: const CircularProgressIndicator(
            color: green,
            strokeWidth: 2,
          ),
        );
      },
      errorBuilder: (context, error, stackTrace) {
        return Container(
          height: height,
          color: lightGreen,
          alignment: Alignment.center,
          child: const Icon(
            Icons.pets_rounded,
            size: 65,
            color: green,
          ),
        );
      },
    );
  }

  // =======================================================
  // DETAIL ROW
  // =======================================================

  Widget detailRow(IconData icon, String text) {
    return Row(
      children: [
        Container(
          height: 37,
          width: 37,
          decoration: BoxDecoration(
            color: lightGreen,
            borderRadius: BorderRadius.circular(11),
          ),
          child: Icon(
            icon,
            size: 19,
            color: green,
          ),
        ),
        const SizedBox(width: 12),
        Expanded(
          child: Text(
            text,
            style: const TextStyle(
              color: ink,
              fontSize: 13,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  // =======================================================
  // ANIMAL DETAILS
  // =======================================================

  void showAnimalDetails(Map<String, String> animal) {
    showDialog(
      context: context,
      builder: (dialogContext) => Dialog(
        backgroundColor: white,
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(22),
        ),
        clipBehavior: Clip.antiAlias,
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Stack(
                children: [
                  animalImage(
                    animal['image']!,
                    height: 210,
                  ),
                  Positioned(
                    top: 10,
                    right: 10,
                    child: CircleAvatar(
                      backgroundColor: white,
                      child: IconButton(
                        onPressed: () =>
                            Navigator.pop(dialogContext),
                        icon: const Icon(
                          Icons.close,
                          color: ink,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
              Padding(
                padding: const EdgeInsets.all(21),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      animal['name']!,
                      style: const TextStyle(
                        color: ink,
                        fontSize: 24,
                        fontWeight: FontWeight.w800,
                      ),
                    ),
                    const SizedBox(height: 9),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 12,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: lightGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        '${animal['type']} looking for a home',
                        style: const TextStyle(
                          color: green,
                          fontSize: 12,
                          fontWeight: FontWeight.w700,
                        ),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      animal['description']!,
                      style: const TextStyle(
                        color: muted,
                        fontSize: 13,
                        height: 1.6,
                      ),
                    ),
                    const SizedBox(height: 20),
                    detailRow(
                      Icons.pets_outlined,
                      animal['type']!,
                    ),
                    const SizedBox(height: 13),
                    detailRow(
                      Icons.cake_outlined,
                      animal['age']!,
                    ),
                    const SizedBox(height: 13),
                    detailRow(
                      Icons.location_on_outlined,
                      animal['location']!,
                    ),
                    const SizedBox(height: 20),
                    Container(
                      width: double.infinity,
                      padding: const EdgeInsets.all(13),
                      decoration: BoxDecoration(
                        color: lightTeal,
                        borderRadius: BorderRadius.circular(12),
                      ),
                      child: const Text(
                        'Adoption enquiries will be available soon.',
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: teal,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                    const SizedBox(height: 13),
                    SizedBox(
                      width: double.infinity,
                      height: 47,
                      child: ElevatedButton(
                        onPressed: () =>
                            Navigator.pop(dialogContext),
                        style: ElevatedButton.styleFrom(
                          backgroundColor: green,
                          foregroundColor: white,
                          elevation: 0,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12),
                          ),
                        ),
                        child: const Text(
                          'Close',
                          style: TextStyle(
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  // =======================================================
  // ANIMAL CARD
  // =======================================================

  Widget animalCard(Map<String, String> animal) {
    final name = animal['name']!;
    final isFavourite = favouriteAnimals.contains(name);
    final isCat = animal['type'] == 'Cat';

    return Container(
      margin: const EdgeInsets.only(bottom: 20),
      decoration: BoxDecoration(
        color: white,
        borderRadius: BorderRadius.circular(19),
        border: Border.all(color: border),
        boxShadow: [
          BoxShadow(
            color: ink.withValues(alpha: 0.045),
            blurRadius: 12,
            offset: const Offset(0, 4),
          ),
        ],
      ),
      clipBehavior: Clip.antiAlias,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            height: 190,
            width: double.infinity,
            child: Stack(
              fit: StackFit.expand,
              children: [
                animalImage(
                  animal['image']!,
                  height: 190,
                ),
                Positioned(
                  top: 13,
                  left: 13,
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
                        color: green,
                        fontSize: 10,
                        fontWeight: FontWeight.w800,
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
                        color: isFavourite ? Colors.red : green,
                        size: 21,
                      ),
                    ),
                  ),
                ),
              ],
            ),
          ),

          Padding(
            padding: const EdgeInsets.fromLTRB(17, 16, 17, 18),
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
                          fontWeight: FontWeight.w800,
                        ),
                      ),
                    ),
                    Container(
                      padding: const EdgeInsets.symmetric(
                        horizontal: 11,
                        vertical: 7,
                      ),
                      decoration: BoxDecoration(
                        color: isCat ? lightTeal : lightGreen,
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Text(
                        animal['age']!,
                        style: TextStyle(
                          color: isCat ? teal : green,
                          fontSize: 11,
                          fontWeight: FontWeight.w700,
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
                      color: green,
                      size: 18,
                    ),
                    const SizedBox(width: 6),
                    Expanded(
                      child: Text(
                        animal['location']!,
                        style: const TextStyle(
                          color: ink,
                          fontSize: 12,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 16),
                SizedBox(
                  width: double.infinity,
                  height: 47,
                  child: ElevatedButton(
                    onPressed: () => showAnimalDetails(animal),
                    style: ElevatedButton.styleFrom(
                      backgroundColor: green,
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
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        SizedBox(width: 8),
                        Icon(
                          Icons.arrow_forward,
                          size: 17,
                        ),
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

  // =======================================================
  // MAIN SCREEN
  // =======================================================

  @override
  Widget build(BuildContext context) {
    final filteredAnimals = animals.where((animal) {
      final categoryMatches = selectedCategory == 'All' ||
          animal['type'] == selectedCategory;

      final query = searchQuery.toLowerCase();

      final searchMatches =
          animal['name']!.toLowerCase().contains(query) ||
              animal['location']!.toLowerCase().contains(query) ||
              animal['description']!.toLowerCase().contains(query);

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
            fontWeight: FontWeight.w800,
          ),
        ),
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.fromLTRB(20, 8, 20, 30),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // TOP BANNER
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
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            'RESQ ADOPTION',
                            style: TextStyle(
                              color: green,
                              fontSize: 10,
                              fontWeight: FontWeight.w800,
                              letterSpacing: 1.7,
                            ),
                          ),
                          SizedBox(height: 10),
                          Text(
                            'A home. A new beginning.',
                            style: TextStyle(
                              color: ink,
                              fontSize: 20,
                              fontWeight: FontWeight.w800,
                            ),
                          ),
                          SizedBox(height: 8),
                          Text(
                            'Give an animal a second chance at happiness.',
                            style: TextStyle(
                              color: muted,
                              fontSize: 12,
                              height: 1.5,
                            ),
                          ),
                        ],
                      ),
                    ),
                    const SizedBox(width: 10),
                    Container(
                      height: 58,
                      width: 58,
                      decoration: BoxDecoration(
                        color: white,
                        borderRadius: BorderRadius.circular(17),
                      ),
                      child: const Icon(
                        Icons.favorite_rounded,
                        color: green,
                        size: 29,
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
                  fontWeight: FontWeight.w800,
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

              // SEARCH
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
                    color: green,
                  ),
                  suffixIcon: searchQuery.isNotEmpty
                      ? IconButton(
                    onPressed: () {
                      searchController.clear();
                      setState(() {
                        searchQuery = '';
                      });
                    },
                    icon: const Icon(
                      Icons.close,
                      color: muted,
                    ),
                  )
                      : null,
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
                      color: green,
                      width: 1.5,
                    ),
                  ),
                ),
              ),

              const SizedBox(height: 17),

              // FILTERS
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

              const SizedBox(height: 25),

              // ANIMAL COUNT
              Row(
                children: [
                  const Text(
                    'Animals available',
                    style: TextStyle(
                      color: ink,
                      fontSize: 18,
                      fontWeight: FontWeight.w800,
                    ),
                  ),
                  const Spacer(),
                  Text(
                    '${filteredAnimals.length} FOUND',
                    style: const TextStyle(
                      color: muted,
                      fontSize: 10,
                      fontWeight: FontWeight.w800,
                      letterSpacing: 1,
                    ),
                  ),
                ],
              ),

              const SizedBox(height: 16),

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
                        Icons.search_off_rounded,
                        size: 42,
                        color: muted,
                      ),
                      SizedBox(height: 12),
                      Text(
                        'No animals found',
                        style: TextStyle(
                          color: ink,
                          fontWeight: FontWeight.w700,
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
