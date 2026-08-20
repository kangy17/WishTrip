import 'dart:io';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:path/path.dart' as p;
import 'package:path_provider/path_provider.dart';

import '../services/auth_storage.dart';
import '../models/user.dart';
import '../utils/password_utils.dart';
import '../db/firebasedatabase_helper.dart';

class ProfilePage extends StatefulWidget {
  const ProfilePage({super.key});

  @override
  State<ProfilePage> createState() => _ProfilePageState();
}

class _ProfilePageState extends State<ProfilePage> {
  final _formKeyReg = GlobalKey<FormState>();
  final _formKeyLogin = GlobalKey<FormState>();

  // Registration fields
  final TextEditingController _regUsername = TextEditingController();
  final TextEditingController _regDisplayName = TextEditingController();
  final TextEditingController _regPassword = TextEditingController();

  // Login fields
  final TextEditingController _loginUsername = TextEditingController();
  final TextEditingController _loginPassword = TextEditingController();

  bool _isRegister = false;
  bool _loggedIn = false;
  User? _currentUser;

  final ImagePicker _picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _checkSavedLogin(); 
  }

  Future<void> _checkSavedLogin() async {
    final savedUsername = await AuthStorage.getUser();
    if (savedUsername != null) {
final user =
    await FirebaseDatabaseHelper.instance.getUserByUsername(savedUsername);
      if (user != null) {
        setState(() {
          _loggedIn = true;
          _currentUser = user;
        });
      }
    }
  }

  @override
  void dispose() {
    _regUsername.dispose();
    _regDisplayName.dispose();
    _regPassword.dispose();
    _loginUsername.dispose();
    _loginPassword.dispose();
    super.dispose();
  }

  Future<void> _register() async {
    if (!_formKeyReg.currentState!.validate()) return;

    final username = _regUsername.text.trim();
    final displayName = _regDisplayName.text.trim();
    final password = _regPassword.text;

final existing =
    await FirebaseDatabaseHelper.instance.getUserByUsername(username);
    if (existing != null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пользователь уже существует')),
      );
      return;
    }

    final salt = generateSalt(16);
    final hash = pbkdf2Hex(password, salt, iterations: 100000, dkLen: 32);

    final user = User(
      username: username,
      displayName: displayName,
      passwordHash: hash,
      salt: salt,
      avatarPath: null,
    );

await FirebaseDatabaseHelper.instance.createUser(user);

    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(content: Text('Регистрация успешна — теперь можно войти 🎉')),
    );
    setState(() {
      _isRegister = false;
      _regUsername.clear();
      _regDisplayName.clear();
      _regPassword.clear();
    });
  }

  Future<void> _login() async {
    if (!_formKeyLogin.currentState!.validate()) return;

    final username = _loginUsername.text.trim();
    final password = _loginPassword.text;

final user =
    await FirebaseDatabaseHelper.instance.getUserByUsername(username);
    if (user == null) {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Пользователь не найден')),
      );
      return;
    }

    final hash = pbkdf2Hex(password, user.salt, iterations: 100000, dkLen: 32);
    if (hash == user.passwordHash) {
      await AuthStorage.saveUser(username);
      setState(() {
        _loggedIn = true;
        _currentUser = user;
      });
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Вход выполнен ✅')),
      );
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        const SnackBar(content: Text('Неверный пароль')),
      );
    }
  }

  Future<void> _logout() async {
    await AuthStorage.logout(); 
    setState(() {
      _loggedIn = false;
      _currentUser = null;
    });
  }

  Future<void> _pickAvatar(ImageSource src) async {
    final XFile? picked = await _picker.pickImage(source: src, imageQuality: 85);
    if (picked == null) return;

    final appDir = await getApplicationDocumentsDirectory();
    final fileName = p.basename(picked.path);
    final saved = await File(picked.path).copy('${appDir.path}/$fileName');

    if (_currentUser != null) {
      await FirebaseDatabaseHelper.instance.updateAvatar(
  _currentUser!.id.toString(),
  saved.path,
);

final updated = await FirebaseDatabaseHelper.instance
    .getUserByUsername(_currentUser!.username);

      setState(() {
        _currentUser = updated;
      });
    }
  }

  Widget _buildAuthForms(ColorScheme cs) {
    return Column(
      children: [
        ToggleButtons(
          isSelected: [_isRegister == false, _isRegister == true],
          onPressed: (idx) => setState(() => _isRegister = idx == 1),
          children: const [
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Войти'),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 16),
              child: Text('Регистрация'),
            ),
          ],
        ),
        const SizedBox(height: 16),
        if (!_isRegister)
          Form(
            key: _formKeyLogin,
            child: Column(
              children: [
                TextFormField(
                  controller: _loginUsername,
style: TextStyle(
  color: Theme.of(context).colorScheme.onSurface,
),
                  decoration: const InputDecoration(labelText: 'Логин', filled: true),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Введите логин' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _loginPassword,
style: TextStyle(
  color: Theme.of(context).colorScheme.onSurface,
),
                  decoration: const InputDecoration(labelText: 'Пароль', filled: true),
                  obscureText: true,
                  validator: (v) =>
                      v == null || v.isEmpty ? 'Введите пароль' : null,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _login,
                  child: const Text('Войти'),
                ),
              ],
            ),
          )
        else
          Form(
            key: _formKeyReg,
            child: Column(
              children: [
                TextFormField(
                  controller: _regUsername,
style: TextStyle(
  color: Theme.of(context).colorScheme.onSurface,
),
                  decoration: const InputDecoration(labelText: 'Логин', filled: true),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Введите логин' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _regDisplayName,
style: TextStyle(
  color: Theme.of(context).colorScheme.onSurface,
),
                  decoration: const InputDecoration(labelText: 'Ник (в профиле)', filled: true),
                  validator: (v) =>
                      v == null || v.trim().isEmpty ? 'Введите ник' : null,
                ),
                const SizedBox(height: 8),
                TextFormField(
                  controller: _regPassword,
style: TextStyle(
  color: Theme.of(context).colorScheme.onSurface,
),
                  decoration: const InputDecoration(labelText: 'Пароль', filled: true),
                  obscureText: true,
                  validator: (v) => v == null || v.length < 6
                      ? 'Пароль минимум 6 символов'
                      : null,
                ),
                const SizedBox(height: 12),
                ElevatedButton(
                  onPressed: _register,
                  child: const Text('Зарегистрироваться'),
                ),
              ],
            ),
          ),
      ],
    );
  }

  Widget _buildProfileView() {
    final displayName = _currentUser?.displayName ?? 'User';
    final avatarPath = _currentUser?.avatarPath;

    return Column(
      children: [
        const SizedBox(height: 24),
        Center(
          child: Stack(
            alignment: Alignment.bottomRight,
            children: [
              CircleAvatar(
                radius: 64,
                backgroundColor: Colors.grey[300],
                backgroundImage:
                    avatarPath != null ? FileImage(File(avatarPath)) : null,
                child: avatarPath == null
                    ? Text(
                        displayName.substring(0, 1).toUpperCase(),
                        style: const TextStyle(fontSize: 40),
                      )
                    : null,
              ),
              FloatingActionButton.small(
                onPressed: _showPickOptions,
                child: const Icon(Icons.edit),
              ),
            ],
          ),
        ),
        const SizedBox(height: 16),
        Text(
          displayName,
          style: const TextStyle(fontSize: 22, fontWeight: FontWeight.bold),
        ),
        const SizedBox(height: 8),
        Text('Логин: ${_currentUser?.username ?? ''}'),
        const SizedBox(height: 20),
        ElevatedButton(
          onPressed: _logout,
          child: const Text('Выйти'),
        ),
      ],
    );
  }

  void _showPickOptions() {
    showModalBottomSheet(
      context: context,
      builder: (c) => SafeArea(
        child: Wrap(
          children: [
            ListTile(
              leading: const Icon(Icons.camera_alt),
              title: const Text('Камера'),
              onTap: () {
                Navigator.of(c).pop();
                _pickAvatar(ImageSource.camera);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Галерея'),
              onTap: () {
                Navigator.of(c).pop();
                _pickAvatar(ImageSource.gallery);
              },
            ),
          ],
        ),
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final cs = Theme.of(context).colorScheme;
    return Scaffold(
  body: SafeArea(
    child: Padding(
      padding: const EdgeInsets.all(20),
      child: _loggedIn
          ? _buildProfileView()
          : SingleChildScrollView(child: _buildAuthForms(cs)),
    ),
  ),
);

  }
}
