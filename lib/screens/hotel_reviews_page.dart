import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import '../services/auth_storage.dart';
import '../themes/rainbow_theme.dart';

import 'package:shared_preferences/shared_preferences.dart';
import 'package:sqflite_common_ffi/sqflite_ffi.dart';
import '../db/database_helper.dart';
import '../db/firebasedatabase_helper.dart';

class HotelReviewsPage extends StatefulWidget {
  final int hotelId;
  final String hotelTitle;

  const HotelReviewsPage({
    super.key,
    required this.hotelId,
    required this.hotelTitle,
  });

  @override
  State<HotelReviewsPage> createState() => _HotelReviewsPageState();
}

class _HotelReviewsPageState extends State<HotelReviewsPage> {
  int _currentImage = 0;
  List<String> _gallery = [];
  final PageController _pageController = PageController();

  List<Map<String, dynamic>> _reviews = [];
  final TextEditingController _textController = TextEditingController();

  int _rating = 5;
  File? _attachedImage;

String? _userId;
  String? _username;
  String? _avatar;

@override
void initState() {
  super.initState();
  _loadAuth();
  _loadGallery();
  _loadReviewsFromFirebase(); 

  FirebaseDatabaseHelper.instance.syncHotelsToFirebase();
}



  Future<void> _loadAuth() async {
  final u = await AuthStorage.getUser();
  print("AuthStorage.getUser(): $u");
  if (u == null) return;

  final user = await FirebaseDatabaseHelper.instance.getUserByUsername(u);
  print("Firebase user: $user");
  if (user == null) return;

  setState(() {
_userId = user.id; 
    _username = user.displayName;
    _avatar = user.avatarPath;
  });
}

  Future<void> _loadGallery() async {
    final db = await DatabaseHelper.instance.database;
    final res = await db.query(
      'hotel_photos',
      where: 'hotel_id = ?',
      whereArgs: [widget.hotelId],
    );

    setState(() {
      _gallery = res.map((e) => e['photo'] as String).toList();
    });
  }
@override
  void dispose() {
    _pageController.dispose();
    super.dispose();
  }
  Future<void> _loadReviews() async {
    final db = await DatabaseHelper.instance.database;

    final r = await db.query(
  'hotel_reviews',
  where: 'hotel_id = ?',
  whereArgs: [widget.hotelId],
  orderBy: 'id DESC',
);

    List<Map<String, dynamic>> result = [];

    for (var review in r) {
      final photos = await db.query(
        'review_photos',
        where: 'review_id = ?',
        whereArgs: [review['id']],
      );

      result.add({
        'id': review['id'],
        'user_id': review['user_id'],
        'username': review['username'],
        'avatar': review['avatar'],
        'rating': review['rating'],
        'review': review['review'],
        'created_at': review['created_at'],
        'photos': photos.map((e) => e['photo'] as String).toList(),
      });
    }

    setState(() => _reviews = result);
  }

  Future<void> _loadReviewsFromFirebase() async {
  final reviews = await FirebaseDatabaseHelper.instance.getHotelReviews(widget.hotelId);
  setState(() => _reviews = reviews);
}

  Future<void> _pickImage() async {
    final picked = await ImagePicker().pickImage(source: ImageSource.gallery);
    if (picked != null) setState(() => _attachedImage = File(picked.path));
  }

  Future<void> _sendReview() async {
  if (_username == null || _userId == null) return;
  if (_textController.text.trim().isEmpty) return;

  final reviewDoc = await FirebaseDatabaseHelper.instance.addHotelReview(
    hotelId: widget.hotelId,
  userId: _userId!,
    username: _username!,
    avatar: _avatar,
    rating: _rating,
    review: _textController.text.trim(),
  );

  if (_attachedImage != null) {
    await FirebaseDatabaseHelper.instance.addReviewPhoto(
      reviewDoc.id,
      _attachedImage!.path,
    );
  }

  _textController.clear();
  _attachedImage = null;

  await _loadReviewsFromFirebase();
}

 Future<void> _deleteReview(String reviewId) async {
  await FirebaseDatabaseHelper.instance.deleteReviewFromFirebase(reviewId);
  await _loadReviewsFromFirebase();
}

  @override
  Widget build(BuildContext context) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRainbow =
        Theme.of(context).primaryColor == RainbowTheme.red ||
            Theme.of(context).colorScheme.primary == RainbowTheme.red;

    return Scaffold(
      backgroundColor: isRainbow
          ? RainbowTheme.yellow
          : Theme.of(context).scaffoldBackgroundColor,
      appBar: AppBar(
       
        title: Text(
          widget.hotelTitle,
          style: TextStyle(
            color: isRainbow ? Colors.black : null,
          ),
        ),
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

      body: Column(
        children: [
          _buildGallery(),

          const SizedBox(height: 8),

          Text(
            "Отзывы",
            style: TextStyle(
              fontSize: 22,
              fontWeight: FontWeight.bold,
              color: isRainbow ? RainbowTheme.red : null,
            ),
          ),

          Expanded(
            child: _reviews.isEmpty
                ? Center(
                    child: Text(
                      "Пока нет отзывов",
                      style: TextStyle(
                          color: isRainbow ? RainbowTheme.blue : null),
                    ),
                  )
                : ListView.builder(
                    padding: const EdgeInsets.all(12),
                    itemCount: _reviews.length,
                    itemBuilder: (context, i) => _buildReviewCard(_reviews[i]),
                  ),
          ),

          _buildInputBar(),
        ],
      ),
    );
  }

  Widget _buildGallery() {
    if (_gallery.isEmpty) {
      return Container(
        height: 220,
        color: Colors.grey[300],
        child: const Center(child: Text("Нет фото")),
      );
    }

    return Column(
      children: [
        SizedBox(
  height: 220,
  child: PageView.builder(
    controller: _pageController,
    itemCount: _gallery.length,
    onPageChanged: (i) => setState(() => _currentImage = i),
    itemBuilder: (context, i) =>
GestureDetector(
  onTap: () => _showImageDialog(_gallery[i]),
  child: Image.asset(_gallery[i], fit: BoxFit.cover),
),
  ),
),
Row(
  mainAxisAlignment: MainAxisAlignment.center,
  children: List.generate(
    _gallery.length,
    (i) => GestureDetector(
      onTap: () {
        _pageController.animateToPage(
          i,
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
        );
      },
      child: Container(
        margin: const EdgeInsets.all(3),
        width: 8,
        height: 8,
        decoration: BoxDecoration(
          color: i == _currentImage ? Colors.blue : Colors.grey,
          shape: BoxShape.circle,
        ),
      ),
    ),
  ),
),
      ],
    );
  }

  Widget _buildReviewCard(Map<String, dynamic> rev) {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRainbow =
        Theme.of(context).primaryColor == RainbowTheme.red ||
            Theme.of(context).colorScheme.primary == RainbowTheme.red;

    return Container(
      padding: const EdgeInsets.all(12),
      margin: const EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: isRainbow
            ? LinearGradient(
                colors: [
                  RainbowTheme.blue,
                  RainbowTheme.yellow.withOpacity(0.7),
                ],
                begin: Alignment.topLeft,
                end: Alignment.bottomRight,
              )
            : null,
        color: !isRainbow
            ? (isDark ? Colors.grey[850] : Colors.grey[200])
            : null,
      ),

      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          Row(
            children: [
              CircleAvatar(
                radius: 24,
               backgroundImage: rev['avatar'] != null
    ? (rev['avatar']!.startsWith('http')
        ? NetworkImage(rev['avatar']!)
        : FileImage(File(rev['avatar'])) as ImageProvider)
    : null,

                child: rev['avatar'] == null ? const Icon(Icons.person) : null,
              ),
              const SizedBox(width: 10),
              Expanded(
                child: Text(
                  rev['username'] ?? "User",
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: isRainbow ? Colors.black : null,
                  ),
                ),
              ),
              Row(
                children: List.generate(
                  5,
                  (i) => Icon(
                    i < rev['rating'] ? Icons.star : Icons.star_border,
                    color: Colors.orange,
                  ),
                ),
              ),
            ],
          ),

          const SizedBox(height: 8),

          Text(
            rev['review'] ?? "",
            style: TextStyle(
              color: isRainbow ? Colors.black : null,
            ),
          ),

          if (rev['photos'].isNotEmpty) ...[
            const SizedBox(height: 8),
            ClipRRect(
              borderRadius: BorderRadius.circular(12),
              child: GestureDetector(
  onTap: () => _showImageDialog(rev['photos'][0], isFile: true),
  child: Image.file(
    File(rev['photos'][0]),
    height: 180,
    width: 288,
    fit: BoxFit.cover,
  ),
),

            ),
          ],

          const SizedBox(height: 6),

          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                rev['created_at'].toString().substring(0, 10),
                style: TextStyle(
                  color: isRainbow ? Colors.black : null,
                  fontSize: 12,
                ),
              ),
              if (rev['user_id'] == _userId)
                IconButton(
                  icon: const Icon(Icons.delete, color: Colors.red),
                  onPressed: () => _deleteReview(rev['id']),
                ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildInputBar() {
    final isDark = Theme.of(context).brightness == Brightness.dark;
    final isRainbow =
        Theme.of(context).primaryColor == RainbowTheme.red ||
            Theme.of(context).colorScheme.primary == RainbowTheme.red;

    return Container(
      padding: const EdgeInsets.all(10),
      decoration: BoxDecoration(
        color: isRainbow ? RainbowTheme.yellow : null,
      ),

      child: Row(
        children: [
          IconButton(
            icon: const Icon(Icons.photo_outlined),
            color: isRainbow ? Colors.black : null,
            onPressed: _pickImage,
          ),

          Expanded(
            child: Container(
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(30),
                gradient: isRainbow
                    ? LinearGradient(
                        colors: [
                          RainbowTheme.orange,
                          RainbowTheme.yellow,
                          RainbowTheme.blue,
                          RainbowTheme.purple
                        ],
                        begin: Alignment.topLeft,
                        end: Alignment.bottomRight,
                      )
                    : null,
                color: !isRainbow
                    ? (isDark ? Colors.grey[850] : Colors.grey[200])
                    : null,
              ),
              padding: const EdgeInsets.symmetric(horizontal: 14),
              child: TextField(
                controller: _textController,
                style: TextStyle(
                  color: isRainbow ? Colors.black : null,
                ),
                decoration: InputDecoration(
                  hintText: "Написать отзыв...",
                  border: InputBorder.none,
                ),
              ),
            ),
          ),

          const SizedBox(width: 6),

          DropdownButton<int>(
            value: _rating,
            dropdownColor: isRainbow
                ? RainbowTheme.yellow
                : (isDark ? Colors.grey[900] : Colors.white),
            items: List.generate(
              5,
              (i) => DropdownMenuItem(
                value: i + 1,
                child: Text("${i + 1} ⭐"),
              ),
            ),
            onChanged: (v) => setState(() => _rating = v ?? 5),
          ),

          IconButton(
            icon: Icon(Icons.send_rounded,
                color: isRainbow ? Colors.black : Colors.blue),
            onPressed: _sendReview,
          ),
        ],
      ),
    );
  }
 void _showImageDialog(String imagePath, {bool isFile = false}) {
  showDialog(
    context: context,
    builder: (_) => Dialog(
      backgroundColor: Colors.transparent,
      insetPadding: const EdgeInsets.all(10),
      child: Stack(
        children: [
          ClipRRect(
            borderRadius: BorderRadius.circular(12),
            child: isFile
                ? Image.file(
                    File(imagePath),
                    fit: BoxFit.contain,
                  )
                : Image.asset(
                    imagePath,
                    fit: BoxFit.contain,
                  ),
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