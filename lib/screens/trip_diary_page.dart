import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_storage.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import '../themes/rainbow_theme.dart';
import '../db/database_helper.dart';
import '../db/firebasedatabase_helper.dart';

class TripDiaryPage extends StatefulWidget {
  const TripDiaryPage({super.key});

  @override
  State<TripDiaryPage> createState() => _TripDiaryPageState();
}

class _TripDiaryPageState extends State<TripDiaryPage> {
  final TextEditingController _noteController = TextEditingController();
  final List<Map<String, dynamic>> _entries = [];
  File? _selectedImage;
  bool _isLoggedIn = false;
  bool _loading = true;

  @override
  void initState() {
    super.initState();
    _checkAuth();
    _loadEntries();
  }

  Future<void> _checkAuth() async {
    final user = await AuthStorage.getUser();
    setState(() {
      _isLoggedIn = user != null;
      _loading = false;
    });
  }

  Future<void> _saveEntries() async {
    final prefs = await SharedPreferences.getInstance();
    final encoded = jsonEncode(_entries.map((e) {
      return {
        'text': e['text'],
        'image': e['image']?.path,
        'date': e['date'].toIso8601String(),
      };
    }).toList());
    await prefs.setString('trip_diary', encoded);
  }

  Future<void> _loadEntries() async {
  final username = await AuthStorage.getUser();
  if (username == null) return;

  final user = await FirebaseDatabaseHelper.instance.getUserByUsername(username);
  if (user == null) return;

  final data = await FirebaseDatabaseHelper.instance.getDiaryEntries(user.id!);

  setState(() {
    _entries.clear();
    _entries.addAll(data);
  });
}

  Future<void> _pickImage() async {
    final picker = ImagePicker();
    final picked = await picker.pickImage(source: ImageSource.gallery);
    if (picked != null) {
      setState(() => _selectedImage = File(picked.path));
    }
  }
  
  Future<void> _addEntry() async {
  if (_noteController.text.trim().isEmpty && _selectedImage == null) return;

  final username = await AuthStorage.getUser();
  if (username == null) return;
  final user = await FirebaseDatabaseHelper.instance.getUserByUsername(username);
  if (user == null) return;

  String imgPath = _selectedImage?.path ?? "";

  await FirebaseDatabaseHelper.instance.addDiaryEntry(
    userId: user.id!,
    text: _noteController.text.trim(),
    imagePath: imgPath,
    date: DateTime.now(),
  );

  _noteController.clear();
  _selectedImage = null;
  await _loadEntries();
}

  Future<void> _deleteEntry(int index) async {
  final entry = _entries[index];
  if (entry['id'] != null) {
    await FirebaseDatabaseHelper.instance.deleteDiaryEntry(entry['id']);
  }
  await _loadEntries();
}

  @override
  Widget build(BuildContext context) {
  final theme = Theme.of(context);
  final isDark = theme.brightness == Brightness.dark;
  final isRainbow = theme.primaryColor == RainbowTheme.red ||
                    theme.colorScheme.primary == RainbowTheme.red;

  if (_loading) {
    return const Scaffold(
      body: Center(child: CircularProgressIndicator()),
    );
  }

  if (!_isLoggedIn) {
    return Scaffold(
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24.0),
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.lock_outline,
                  size: 80,
                  color: isRainbow ? RainbowTheme.purple : theme.colorScheme.secondary),
              const SizedBox(height: 16),
              Text(
                'Чтобы пользоваться дневником,\nнужно войти в аккаунт 🔐',
                textAlign: TextAlign.center,
                style: theme.textTheme.titleMedium?.copyWith(
                  color: isRainbow ? RainbowTheme.red : null,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  return Scaffold(
    backgroundColor: isRainbow ? RainbowTheme.yellow.withOpacity(0.2) : theme.scaffoldBackgroundColor,
    body: SafeArea(
      child: Column(
        children: [
          Expanded(
            child: _entries.isEmpty
                ? Center(
                    child: Text(
                      'Пока нет записей 📭',
                      style: TextStyle(
                          color: isRainbow ? RainbowTheme.red : theme.hintColor,
                          fontSize: 16,
                          fontStyle: FontStyle.italic),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.only(bottom: 12),
                    itemCount: _entries.length,
                    itemBuilder: (context, index) {
                      final entry = _entries[index];
                      return Container(
                        margin: const EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                        decoration: BoxDecoration(
                          gradient: isRainbow
                              ? LinearGradient(
                                  colors: [RainbowTheme.blue, RainbowTheme.yellow.withOpacity(0.7)],
                                  begin: Alignment.topLeft,
                                  end: Alignment.bottomRight,
                                )
                              : null,
                          color: !isRainbow ? (isDark ? Colors.grey[900] : Colors.grey[100]) : null,
                          borderRadius: BorderRadius.circular(16),
                        ),
                        child: Padding(
                          padding: const EdgeInsets.all(12.0),
                          child: Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              if (entry['text']?.isNotEmpty ?? false)
                                Text(
                                  entry['text'],
                                  style: theme.textTheme.bodyMedium?.copyWith(
                                    color: isRainbow ? Colors.black : null,
                                  ),
                                ),
                              if (entry['image'] != null)
                                Padding(
                                  padding: const EdgeInsets.only(top: 8),
                                  child: ClipRRect(
                                    borderRadius: BorderRadius.circular(10),
                                    child: Container(
                                      color: isDark
                                          ? Colors.grey[800]
                                          : Colors.grey[300],
                                      constraints: const BoxConstraints(
                                        maxHeight: 250,
                                        maxWidth: 400,
                                      ),
                                      child: Image.file(
                                        entry['image'],
                                        fit: BoxFit.contain,
                                      ),
                                    ),
                                  ),
                                ),
                              const SizedBox(height: 6),
                              Row(
                                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                                children: [
                                  Text(
                                    '${entry['date'].day}.${entry['date'].month}.${entry['date'].year}',
                                    style: TextStyle(
                                        color: isRainbow ? Colors.black : theme.hintColor,
                                        fontSize: 12),
                                  ),
                                  IconButton(
                                    icon: const Icon(Icons.delete_outline),
                                    color: Colors.redAccent,
                                    onPressed: () => _deleteEntry(index),
                                  ),
                                ],
                              ),
                            ],
                          ),
                        ),
                      );
                    },
                  ),
          ),
          Container(
            padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 10),
            decoration: BoxDecoration(
              color: isRainbow ? Colors.transparent : (isDark ? Colors.grey[850] : Colors.white),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withOpacity(0.1),
                  blurRadius: 6,
                  offset: const Offset(0, -2),
                ),
              ],
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.end,
              children: [
                Expanded(
                  child: Container(
                    decoration: isRainbow
                        ? BoxDecoration(
                            gradient: LinearGradient(
                              colors: [RainbowTheme.orange, RainbowTheme.yellow, RainbowTheme.blue, RainbowTheme.purple],
                              begin: Alignment.topLeft,
                              end: Alignment.bottomRight,
                            ),
                            borderRadius: BorderRadius.circular(30),
                          )
                        : null,
                    child: TextField(
                      controller: _noteController,
                      minLines: 1,
                      maxLines: 5,
                      style: theme.textTheme.bodyMedium?.copyWith(
                        color: isRainbow ? Colors.black : null,
                      ),
                      decoration: InputDecoration(
                        hintText: 'Написать заметку...',
                        hintStyle: TextStyle(
                          color: isRainbow ? Colors.black : theme.hintColor,
                        ),
                        contentPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
                        filled: true,
                        fillColor: isRainbow ? Colors.transparent : (isDark ? Colors.grey[800] : Colors.grey[200]),
                        border: OutlineInputBorder(
                          borderRadius: BorderRadius.circular(30),
                          borderSide: BorderSide.none,
                        ),
                        suffixIcon: IconButton(
                          icon: Icon(Icons.send_rounded,
                              color: isRainbow ? Colors.black : theme.colorScheme.primary),
                          onPressed: _addEntry,
                        ),
                      ),
                    ),
                  ),
                ),
                const SizedBox(width: 6),
                Container(
                  decoration: isRainbow
                      ? BoxDecoration(
                          gradient: LinearGradient(
                            colors: [RainbowTheme.purple, RainbowTheme.blue],
                            begin: Alignment.topLeft,
                            end: Alignment.bottomRight,
                          ),
                          shape: BoxShape.circle,
                        )
                      : null,
                  child: IconButton(
                    icon: Icon(Icons.photo_outlined,
                        color: isRainbow ? Colors.black : theme.colorScheme.primary),
                    onPressed: _pickImage,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    ),
  );
}
}