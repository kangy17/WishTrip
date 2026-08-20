import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import 'dart:io';
import '../services/auth_storage.dart';
import '../db/firebasedatabase_helper.dart';
import 'db/database_helper.dart';
import 'models/place.dart';
import 'screens/home_page.dart';
import 'screens/weather_page.dart';
import 'screens/trip_diary_page.dart';
import 'screens/profile_page.dart';
import 'screens/map_page.dart';
import 'screens/hotel_page.dart';
import '../models/hotel.dart';
import 'themes/rainbow_theme.dart';
import 'package:firebase_core/firebase_core.dart';
import 'firebase_options.dart';
Future<void> main() async {
  WidgetsFlutterBinding.ensureInitialized();
  // Инициализация Firebase
  await Firebase.initializeApp(
    options: DefaultFirebaseOptions.currentPlatform,
  );

  if (!Platform.isAndroid && !Platform.isIOS) {
    sqfliteFfiInit();
    databaseFactory = databaseFactoryFfi;
  }

  final user = await AuthStorage.getUser();
  runApp(WishTripApp(initialRoute: user != null ? '/profile' : '/login'));
}

class WishTripApp extends StatefulWidget {
  final String initialRoute;
  const WishTripApp({super.key, required this.initialRoute});

  @override
  State<WishTripApp> createState() => _WishTripAppState();
}

class _WishTripAppState extends State<WishTripApp> {
  ThemeMode _themeMode = ThemeMode.light;
  String _customTheme = 'light';
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadTheme();
    _simulateLoading();
  }

  Future<void> _simulateLoading() async {
    await Future.delayed(const Duration(seconds: 2));
    setState(() => _isLoading = false);
  }

  Future<void> _loadTheme() async {
    final prefs = await SharedPreferences.getInstance();
    final theme = prefs.getString('themeMode') ?? 'light';

    setState(() {
      if (theme == 'dark') {
        _themeMode = ThemeMode.dark;
        _customTheme = 'dark';
      } else if (theme == 'rainbow') {
        _customTheme = 'rainbow';
      } else {
        _themeMode = ThemeMode.light;
        _customTheme = 'light';
      }
    });
  }

  Future<void> _saveTheme(String mode) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setString('themeMode', mode);
  }

  void _changeTheme(ThemeMode mode) {
    setState(() {
      _themeMode = mode;
      _customTheme = mode == ThemeMode.dark ? 'dark' : 'light';
    });
    _saveTheme(mode == ThemeMode.dark ? 'dark' : 'light');
  }

  void _changeToRainbow() {
    setState(() => _customTheme = 'rainbow');
    _saveTheme('rainbow');
  }

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'WishTrip',
      debugShowCheckedModeBanner: false,
      themeMode: _customTheme == 'rainbow' ? ThemeMode.light : _themeMode,

      theme: _customTheme == 'rainbow'
          ? RainbowTheme.theme
          : ThemeData(
              brightness: Brightness.light,
              primaryColor: Colors.blueAccent,
              scaffoldBackgroundColor: Colors.grey[50],
              colorScheme: const ColorScheme.light(
                primary: Colors.blueAccent,
                secondary: Colors.purpleAccent,
              ),
              appBarTheme: const AppBarTheme(
                backgroundColor: Colors.blueAccent,
                elevation: 0,
              ),
            ),

      darkTheme: ThemeData(
        brightness: Brightness.dark,
        primaryColor: Colors.tealAccent,
        scaffoldBackgroundColor: const Color(0xFF1A1A1A),
        colorScheme: const ColorScheme.dark(
          primary: Colors.tealAccent,
          secondary: Colors.deepPurpleAccent,
        ),
        appBarTheme: const AppBarTheme(
          backgroundColor: Color(0xFF2C2C2C),
          elevation: 0,
        ),
      ),

      home: _isLoading
          ? const SplashScreen()
          : MainNavigation(
              onThemeChange: _changeTheme,
              onRainbow: _changeToRainbow,
              customTheme: _customTheme,
            ),
    );
  }
}

// ---------- SPLASH SCREEN ----------
class SplashScreen extends StatelessWidget {
  const SplashScreen({super.key});

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: Container(
        decoration: const BoxDecoration(
          gradient: LinearGradient(
            colors: [Colors.blueAccent, Colors.purpleAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
        child: Center(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: const [
              Icon(Icons.travel_explore, color: Colors.white, size: 100),
              SizedBox(height: 20),
              Text(
                "WishTrip",
                style: TextStyle(
                  fontSize: 36,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 2,
                ),
              ),
              SizedBox(height: 20),
              CircularProgressIndicator(
                valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

// ---------- ГЛАВНАЯ НАВИГАЦИЯ ----------
class MainNavigation extends StatefulWidget {
  final Function(ThemeMode) onThemeChange;
  final Function() onRainbow;
  final String customTheme;

  const MainNavigation({
    super.key,
    required this.onThemeChange,
    required this.onRainbow,
    required this.customTheme,
  });

  @override
  State<MainNavigation> createState() => _MainNavigationState();
}

class _MainNavigationState extends State<MainNavigation> {
  int _selectedIndex = 0;
  List<Place> _wishlist = [];
  late final List<Widget> _pages;

  @override
  void initState() {
    super.initState();
    _pages = [
      HomePage(
        onThemeChange: widget.onThemeChange,
        onWishlistUpdated: (list) {
          setState(() => _wishlist = list);
        },
      ),
      WeatherPage(),
      TripDiaryPage(),
      ProfilePage(),
    ];
  }

  void _onItemTapped(int index) {
    setState(() => _selectedIndex = index);
  }

  void _openWishlist() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => WishlistPage(
          wishlist: _wishlist,
          onRemove: (place) async {
            setState(() {
              _wishlist.removeWhere((p) => p.title == place.title);
            });
            final prefs = await SharedPreferences.getInstance();
            final titles = _wishlist.map((p) => p.title).toList();
            await prefs.setStringList('wishlist', titles);
          },
          onVisitedChange: () {},
        ),
      ),
    );
  }

  void _openHotels() {
  Navigator.of(context).push(
    MaterialPageRoute(builder: (_) => HotelPage()),
  );
}

  void _openMap() {
    Navigator.of(context).push(MaterialPageRoute(builder: (_) => MapPage()));
  }

  void _openSettings() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (_) => SettingsPage(
          onThemeChange: widget.onThemeChange,
          onRainbow: widget.onRainbow,
          selected: widget.customTheme,
        ),
      ),
    );
  }

  PreferredSizeWidget _buildAppBar() {
    final isRainbow = widget.customTheme == 'rainbow';

    return AppBar(
      title: const Text(
        "WishTrip",
        style: TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
      ),
      centerTitle: true,
      actions: [
        IconButton(icon: Icon(Icons.hotel), onPressed: _openHotels),
        IconButton(icon: const Icon(Icons.map), onPressed: _openMap),
        IconButton(icon: const Icon(Icons.favorite_border), onPressed: _openWishlist),
        IconButton(icon: const Icon(Icons.settings), onPressed: _openSettings),
      ],
      flexibleSpace: Container(
        decoration: BoxDecoration(
          gradient: LinearGradient(
            colors: isRainbow
                ? [RainbowTheme.red, RainbowTheme.orange, RainbowTheme.yellow]
                : [Colors.blueAccent, Colors.purpleAccent],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          ),
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: _buildAppBar(),
      body: _pages[_selectedIndex],
bottomNavigationBar: Container(
  decoration: BoxDecoration(
    gradient: widget.customTheme == 'rainbow'
        ? LinearGradient(
            colors: [
              RainbowTheme.red,
              RainbowTheme.orange,
              RainbowTheme.yellow,
              RainbowTheme.blue,
              RainbowTheme.purple
            ],
            begin: Alignment.topLeft,
            end: Alignment.bottomRight,
          )
        : null,
    color: widget.customTheme == 'rainbow'
        ? null
        : (Theme.of(context).brightness == Brightness.light
            ? Colors.white
            : Colors.black),
  ),
  child: BottomNavigationBar(
    backgroundColor: Colors.transparent,
    elevation: 0,
    currentIndex: _selectedIndex,
    onTap: _onItemTapped,

    selectedItemColor: widget.customTheme == 'rainbow'
        ? Colors.black
        : (Theme.of(context).brightness == Brightness.light
            ? Colors.black
            : Colors.white),

    unselectedItemColor: widget.customTheme == 'rainbow'
        ? Colors.black54
        : (Theme.of(context).brightness == Brightness.light
            ? Colors.black54
            : Colors.white70),

    type: BottomNavigationBarType.fixed,

    items: const [
      BottomNavigationBarItem(icon: Icon(Icons.home), label: 'Главная'),
      BottomNavigationBarItem(icon: Icon(Icons.cloud), label: 'Погода'),
      BottomNavigationBarItem(icon: Icon(Icons.book), label: 'Дневник'),
      BottomNavigationBarItem(icon: Icon(Icons.person), label: 'Профиль'),
    ],
  ),
), );

  }
}

// ---------- WISHLIST PAGE ----------
class WishlistPage extends StatefulWidget {
  final List<Place> wishlist;
  final Function(Place) onRemove;
  final Function() onVisitedChange;

  const WishlistPage({
    super.key,
    required this.wishlist,
    required this.onRemove,
    required this.onVisitedChange,
  });

  @override
  State<WishlistPage> createState() => _WishlistPageState();
}

class _WishlistPageState extends State<WishlistPage> {
  Set<String> visitedTitles = {};
  Map<String, String> tripDates = {};

  @override
  void initState() {
    super.initState();
    _loadVisited();
    _loadDates();
  }

  // ---------- DATES ----------
  Future<void> _loadDates() async {
    final prefs = await SharedPreferences.getInstance();
    final data = prefs.getStringList('trip_dates') ?? [];

    Map<String, String> map = {};
    for (var item in data) {
      final parts = item.split('|');
      if (parts.length == 2) {
        map[parts[0]] = parts[1];
      }
    }

    setState(() => tripDates = map);
  }

  Future<void> _saveDates() async {
    final prefs = await SharedPreferences.getInstance();
    final list = tripDates.entries.map((e) => '${e.key}|${e.value}').toList();
    await prefs.setStringList('trip_dates', list);
  }

  Future<void> _pickDate(String title) async {
  final picked = await showDatePicker(
    context: context,
    initialDate: DateTime.now(),
    firstDate: DateTime.now(),
    lastDate: DateTime(2100),
  );

  if (picked != null) {
    setState(() {
      tripDates[title] = picked.toString().split(' ')[0];
    });

    await _saveDates();
  }
}

  // ---------- VISITED ----------
  Future<void> _loadVisited() async {
    final prefs = await SharedPreferences.getInstance();
    final saved = prefs.getStringList('visited') ?? [];
    setState(() => visitedTitles = saved.toSet());
  }

  Future<void> _saveVisited() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setStringList('visited', visitedTitles.toList());
    widget.onVisitedChange();
  }

  // ---------- UI ----------
  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Мой вишлист'),
        flexibleSpace: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              colors: (Theme.of(context).primaryColor == RainbowTheme.red ||
                      Theme.of(context).colorScheme.primary == RainbowTheme.red)
                  ? [
                      RainbowTheme.red,
                      RainbowTheme.orange,
                      RainbowTheme.yellow,
                      RainbowTheme.blue,
                      RainbowTheme.purple
                    ]
                  : [Colors.purpleAccent, Colors.blueAccent],
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
            ),
          ),
        ),
      ),
      body: widget.wishlist.isEmpty
          ? const Center(child: Text('Пусто. Как и планы на отпуск 😌'))
          : ListView.builder(
              itemCount: widget.wishlist.length,
              itemBuilder: (context, index) {
                final place = widget.wishlist[index];
                final isVisited = visitedTitles.contains(place.title);

                return AnimatedContainer(
                  duration: const Duration(milliseconds: 300),
                  color: isVisited ? Colors.green.withOpacity(0.2) : null,
                  child: ListTile(
                    leading: Image.asset(place.image, width: 50, fit: BoxFit.cover),
                    title: Text(place.title),
                    subtitle: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(place.location),
                        if (tripDates[place.title] != null)
                          Text(
                            '📅 ${tripDates[place.title]}',
                            style: const TextStyle(color: Colors.blue),
                          ),
                      ],
                    ),
                    trailing: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        IconButton(
                          icon: const Icon(Icons.calendar_today),
                          onPressed: () => _pickDate(place.title),
                        ),
                        Checkbox(
                          value: isVisited,
                          onChanged: (value) {
                            setState(() {
                              if (value == true) {
                                visitedTitles.add(place.title);
                              } else {
                                visitedTitles.remove(place.title);
                              }
                            });
                            _saveVisited();
                          },
                        ),
                        IconButton(
                          icon: const Icon(Icons.delete, color: Colors.red),
                          onPressed: () => widget.onRemove(place),
                        ),
                      ],
                    ),
                  ),
                );
              },
            ),
    );
  }
}

// ---------- SETTINGS PAGE ----------
class SettingsPage extends StatefulWidget {
  final Function(ThemeMode) onThemeChange;
  final Function() onRainbow;
  final String selected;

  SettingsPage({
    required this.onThemeChange,
    required this.onRainbow,
    required this.selected,
  });

  @override
  State<SettingsPage> createState() => _SettingsPageState();
}

class _SettingsPageState extends State<SettingsPage> {
  String _mode = 'light';

  @override
  void initState() {
    super.initState();
    _mode = widget.selected;
  }

  void _save(String theme) async {
    final prefs = await SharedPreferences.getInstance();
    prefs.setString('themeMode', theme);
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
  title: Text('Настройки'),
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

      body: ListView(
        children: [
          ListTile(
            title: const Text('Светлая тема'),
            leading: Radio<String>(
              value: 'light',
              groupValue: _mode,
              onChanged: (value) {
                setState(() => _mode = value!);
                widget.onThemeChange(ThemeMode.light);
                _save('light');
              },
            ),
          ),
          ListTile(
            title: const Text('Тёмная тема'),
            leading: Radio<String>(
              value: 'dark',
              groupValue: _mode,
              onChanged: (value) {
                setState(() => _mode = value!);
                widget.onThemeChange(ThemeMode.dark);
                _save('dark');
              },
            ),
          ),
          ListTile(
            title: const Text('Радужная тема'),
            leading: Radio<String>(
              value: 'rainbow',
              groupValue: _mode,
              onChanged: (value) {
                setState(() => _mode = value!);
                widget.onRainbow();
                _save('rainbow');
              },
            ),
          ),
        ],
      ),
    );
  }
}