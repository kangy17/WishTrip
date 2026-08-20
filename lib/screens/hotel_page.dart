import 'package:flutter/material.dart';
import '../themes/rainbow_theme.dart';
import 'hotel_reviews_page.dart'; 
import '../models/hotel.dart';
import '../db/database_helper.dart';

class HotelPage extends StatefulWidget {
  @override
  State<HotelPage> createState() => _HotelPageState();
}

class _HotelPageState extends State<HotelPage> with SingleTickerProviderStateMixin {
  String? selectedCountry;
  String? selectedCity;

  List<Hotel> hotels = [];
  List<String> countries = [];
  List<String> cities = [];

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

  Future<void> _initData() async {
    await _loadCountries();
  }

  Future<void> _loadCountries() async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.rawQuery('SELECT DISTINCT country FROM hotels');
    setState(() {
      countries = result.map((e) => e['country'] as String).toList();
    });
  }

  Future<void> _loadCities(String country) async {
    final db = await DatabaseHelper.instance.database;
    final result = await db.rawQuery(
      'SELECT DISTINCT city FROM hotels WHERE country = ?',
      [country],
    );
    setState(() {
      cities = result.map((e) => e['city'] as String).toList();
    });
  }

  Future<void> _loadHotels() async {
    final db = await DatabaseHelper.instance.database;

    String where = '';
    List<dynamic> args = [];

    if (selectedCountry != null) {
      where += 'country = ?';
      args.add(selectedCountry);
    }

    if (selectedCity != null) {
      if (where.isNotEmpty) where += ' AND ';
      where += 'city = ?';
      args.add(selectedCity);
    }

    final result = await db.query(
      'hotels',
      where: where.isEmpty ? null : where,
      whereArgs: args.isEmpty ? null : args,
    );

    setState(() {
      hotels = result.map((e) => Hotel.fromMap(e)).toList();
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: Text('Отели'),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: (Theme.of(context).primaryColor == RainbowTheme.red ||
                       Theme.of(context).colorScheme.primary == RainbowTheme.red)
                  ? [RainbowTheme.red, RainbowTheme.orange, RainbowTheme.yellow, RainbowTheme.blue, RainbowTheme.purple]
                  : [Colors.purpleAccent, Colors.blueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: FadeTransition(
        opacity: _fadeAnimation,
        child: Column(
          children: [
            const SizedBox(height: 10),
            _buildCountryDropdown(),
            if (selectedCountry != null) _buildCityDropdown(),
            Expanded(
              child: selectedCountry == null
                  ? const Center(child: Text('Пожалуйста, выберите страну'))
                  : _buildHotelList(),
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
        setState(() {
          selectedCountry = value;
          selectedCity = null; // сброс города
          cities = [];
          hotels = [];
        });

        if (value != null) {
          await _loadCities(value);
          await _loadHotels();
        }
      },
    );
  }

  Widget _buildCityDropdown() {
    return DropdownButton<String>(
      value: selectedCity,
      hint: const Text('Выберите город'),
      underline: const SizedBox(),
      items: cities
          .map((c) => DropdownMenuItem(value: c, child: Text(c)))
          .toList(),
      onChanged: (value) async {
        setState(() => selectedCity = value);
        await _loadHotels();
      },
    );
  }

  Widget _buildHotelList() {
    return ListView.builder(
      padding: const EdgeInsets.all(10),
      itemCount: hotels.length,
      itemBuilder: (context, index) {
        final hotel = hotels[index];
        return _buildHotelCard(hotel);
      },
    );
  }

  Widget _buildHotelCard(Hotel hotel) {
    final isRainbow = Theme.of(context).primaryColor == RainbowTheme.red ||
        Theme.of(context).colorScheme.primary == RainbowTheme.red;

    BoxDecoration cardDecoration = isRainbow
        ? BoxDecoration(
            gradient: LinearGradient(
              colors: [RainbowTheme.blue, RainbowTheme.yellow.withOpacity(0.7)],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
            borderRadius: BorderRadius.circular(16),
          )
        : BoxDecoration(
            color: Theme.of(context).brightness == Brightness.light
                ? Colors.white
                : const Color(0xFF2C2C2C),
            borderRadius: BorderRadius.circular(16),
          );

    return Container(
      margin: const EdgeInsets.symmetric(vertical: 8),
      decoration: cardDecoration,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          GestureDetector(
            onTap: () => _showImageDialog(hotel.mainPhoto),
            child: ClipRRect(
              borderRadius: const BorderRadius.vertical(top: Radius.circular(16)),
              child: Image.asset(
                hotel.mainPhoto,
                width: double.infinity,
                height: 200,
                fit: BoxFit.cover,
              ),
            ),
          ),
          ListTile(
            contentPadding: const EdgeInsets.symmetric(horizontal: 12),
            title: Text(
              hotel.title,
              style: TextStyle(
                fontWeight: FontWeight.bold,
                fontSize: 18,
                color: isRainbow ? Colors.black : null,
              ),
            ),
            subtitle: Text(
              '${hotel.city}, ${hotel.country}',
              style: TextStyle(color: isRainbow ? Colors.black87 : null),
            ),
          ),
          Padding(
  padding: const EdgeInsets.symmetric(horizontal: 12.0),
  child: Center(
    child: ElevatedButton(
      onPressed: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => HotelReviewsPage(
              hotelId: hotel.id ?? 0,
              hotelTitle: hotel.title,
            ),
          ),
        );
      },
      style: ElevatedButton.styleFrom(
        minimumSize: const Size(150, 45),
        backgroundColor: isRainbow
            ? Colors.transparent
            : Theme.of(context).brightness == Brightness.light
                ? Colors.lightBlue[200]
                : Colors.deepPurple[700],
        shape: RoundedRectangleBorder(
          borderRadius: BorderRadius.circular(12),
        ),
        shadowColor: Colors.transparent,
      ),
      child: const Text('Отзывы'),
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