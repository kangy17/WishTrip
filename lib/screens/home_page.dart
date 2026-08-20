import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../models/place.dart';
import '../db/database_helper.dart';
import '../themes/rainbow_theme.dart';
import 'package:firebase_core/firebase_core.dart';

class HomePage extends StatefulWidget {
  final Function(ThemeMode) onThemeChange;
  final Function(List<Place>) onWishlistUpdated;

  const HomePage({
    required this.onThemeChange,
    required this.onWishlistUpdated,
    Key? key,
  }) : super(key: key);

  @override
  State<HomePage> createState() => _HomePageState();
}

class _HomePageState extends State<HomePage> with SingleTickerProviderStateMixin {
  String? selectedCountry;
  List<Place> attractions = [];
  List<String> countries = [];
  List<Place> wishlist = [];

  late AnimationController _controller;
  late Animation<double> _fadeAnimation;

  @override
  void initState() {
    super.initState();
    _initData();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(seconds: 2),
    )..forward();
    _fadeAnimation = CurvedAnimation(parent: _controller, curve: Curves.easeIn);
  }
@override
void dispose() {
  _controller.dispose();
  super.dispose();
}

  Future<void> _initData() async {
    await _loadCountries();
    await _loadWishlist();
  }

  Future<void> _loadCountries() async {
    final list = await DatabaseHelper.instance.getAllCountries();
    setState(() => countries = list);
  }

  Future<void> _loadAttractions(String country) async {
    final list = await DatabaseHelper.instance.getPlacesByCountry(country);
    setState(() => attractions = list);
  }

  Future<void> _saveWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final titles = wishlist.map((p) => p.title).toList();
    await prefs.setStringList('wishlist', titles);
  }

  Future<void> _loadWishlist() async {
    final prefs = await SharedPreferences.getInstance();
    final titles = prefs.getStringList('wishlist') ?? [];
    final allPlaces = <Place>[];
    for (var c in await DatabaseHelper.instance.getAllCountries()) {
      allPlaces.addAll(await DatabaseHelper.instance.getPlacesByCountry(c));
    }
    setState(() {
      wishlist = allPlaces.where((p) => titles.contains(p.title)).toList();
    });
  }

  void _toggleWishlist(Place place) {
    final exists = wishlist.any((p) => p.title == place.title);
    setState(() {
      if (exists) {
        wishlist.removeWhere((p) => p.title == place.title);
      } else {
        wishlist.add(place);
      }
    });
    _saveWishlist();
    widget.onWishlistUpdated(wishlist);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildCountryDropdown(),
            Expanded(
              child: selectedCountry == null
                  ? const Center(child: Text('Пожалуйста, выберите страну'))
                  : _buildAttractionList(),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildCountryDropdown() {
    return DropdownButton<String>(
      value: selectedCountry,
      hint: const Text('Выберите страну'),
      underline: const SizedBox(),
      items: countries
          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
          .toList(),
      onChanged: (value) async {
        setState(() => selectedCountry = value);
        if (value != null) await _loadAttractions(value);
      },
    );
  }

  Widget _buildAttractionList() {
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: attractions.length,
      itemBuilder: (context, index) {
        final place = attractions[index];
        final isInWishlist = wishlist.any((p) => p.title == place.title);
        return _buildAttractionCard(place, isInWishlist);
      },
    );
  }

 Widget _buildAttractionCard(Place place, bool isInWishlist) {
  final isRainbow = Theme.of(context).primaryColor == RainbowTheme.red ||
      Theme.of(context).colorScheme.primary == RainbowTheme.red;

  BoxDecoration cardDecoration;
  if (isRainbow) {
    cardDecoration = BoxDecoration(
      gradient: LinearGradient(
        colors: [RainbowTheme.blue, RainbowTheme.yellow.withOpacity(0.7)],
        begin: Alignment.topLeft,
        end: Alignment.bottomRight,
      ),
      borderRadius: BorderRadius.circular(16),
    );
  } else {
    cardDecoration = BoxDecoration(
      color: Theme.of(context).brightness == Brightness.light
          ? Colors.white
          : const Color(0xFF2C2C2C),
      borderRadius: BorderRadius.circular(16),
    );
  }

  return Container(
    margin: const EdgeInsets.symmetric(vertical: 8),
    decoration: cardDecoration,
    child: Column(
      crossAxisAlignment: CrossAxisAlignment.start, 
      children: [
        GestureDetector(
          onTap: () => _showImageDialog(place.image),
          child: ClipRRect(
            borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
            child: Image.asset(
              place.image,
              width: double.infinity,
              height: 200,
              fit: BoxFit.cover,
            ),
          ),
        ),
        ListTile(
          contentPadding: const EdgeInsets.symmetric(horizontal: 12), 
          title: Text(
            place.title,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: 18,
              color: isRainbow ? Colors.black : null,
            ),
          ),
          subtitle: Text(
            place.location,
            style: TextStyle(color: isRainbow ? Colors.black87 : null),
          ),
        ),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Text(
            place.description,
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14,
              color: isRainbow ? Colors.black87 : Colors.grey,
            ),
          ),
        ),
        const SizedBox(height: 10),
        Padding(
          padding: const EdgeInsets.symmetric(horizontal: 12.0),
          child: Container(
            width: double.infinity, 
            decoration: isRainbow
                ? BoxDecoration(
                    gradient: LinearGradient(
                      colors: [RainbowTheme.blue, RainbowTheme.purple],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  )
                : null,
            child: ElevatedButton.icon(
              style: ElevatedButton.styleFrom(
                minimumSize: const Size(double.infinity, 45),
                shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(12)),
                backgroundColor: isRainbow
                    ? Colors.transparent
                    : Theme.of(context).brightness == Brightness.light
                        ? Colors.lightBlue[200]
                        : Colors.deepPurple[700],
                shadowColor: Colors.transparent,
              ),
              icon: Icon(
                isInWishlist ? Icons.favorite : Icons.favorite_border,
                color: isRainbow ? Colors.white : null,
              ),
              label: Text(
                isInWishlist ? "Уже в вишлисте" : "Добавить в вишлист",
                style: TextStyle(color: isRainbow ? Colors.white : null),
              ),
              onPressed: () => _toggleWishlist(place),
            ),
          ),
        ),
        const SizedBox(height: 12),
      ],
    ),
  );
}

  void _showImageDialog(String imagePath) {
    showDialog(
      context: context,
      builder: (_) => Dialog(
        backgroundColor: Colors.transparent,
        insetPadding: const EdgeInsets.all(10),
        child: Stack(
          children: [
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: Image.asset(imagePath, fit: BoxFit.contain),
            ),
            Positioned(
              top: 10,
              right: 10,
              child: IconButton(
                icon: const Icon(Icons.close, color: Colors.white, size: 30),
                onPressed: () => Navigator.of(context).pop(),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
