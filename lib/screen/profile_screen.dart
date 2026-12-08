import 'dart:io';

import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';
import 'package:shared_preferences/shared_preferences.dart';

class ProfileScreen extends StatefulWidget {
  const ProfileScreen({super.key});

  @override
  State<ProfileScreen> createState() => _ProfileScreenState();
}

class _ProfileScreenState extends State<ProfileScreen> {
  bool _isSignedIn = false;
  String _fullName = '';
  String _username = '';
  int _favoriteCount = 0;
  String _profileImagePath = '';

  final picker = ImagePicker();

  @override
  void initState() {
    super.initState();
    _loadUserData();
  }

  // Mengambil status login, data pengguna, jumlah favorit, dan foto profil
  Future<void> _loadUserData() async {
    final prefs = await SharedPreferences.getInstance();
    final signedIn = prefs.getBool('isSignedIn') ?? false;

    String fullName = '';
    String username = '';

    final encryptedFullname = prefs.getString('fulname') ?? '';
    final encryptedUsername = prefs.getString('username') ?? '';
    final keyString = prefs.getString('key') ?? '';
    final ivString = prefs.getString('iv') ?? '';

    if (signedIn &&
        encryptedFullname.isNotEmpty &&
        encryptedUsername.isNotEmpty &&
        keyString.isNotEmpty &&
        ivString.isNotEmpty) {
      try {
        final key = encrypt.Key.fromBase64(keyString);
        final iv = encrypt.IV.fromBase64(ivString);
        final encrypter = encrypt.Encrypter(encrypt.AES(key));

        fullName = encrypter.decrypt64(encryptedFullname, iv: iv);
        username = encrypter.decrypt64(encryptedUsername, iv: iv);
      } catch (e) {
        debugPrint('Error decrypting profile data: $e');
      }
    }

    final favoriteCount = prefs
        .getKeys()
        .where((k) => k.startsWith('favorite_') && (prefs.getBool(k) ?? false))
        .length;

    final profileImagePath = prefs.getString('profile_image_path') ?? '';

    if (!mounted) return;
    setState(() {
      _isSignedIn = signedIn;
      _fullName = fullName;
      _username = username;
      _favoriteCount = favoriteCount;
      _profileImagePath = profileImagePath;
    });
  }

  // Mengambil gambar dari kamera/galeri lalu menyimpan path-nya
  Future<void> _getImage(ImageSource source) async {
    final pickedFile = await picker.pickImage(source: source);
    if (pickedFile != null) {
      final prefs = await SharedPreferences.getInstance();
      await prefs.setString('profile_image_path', pickedFile.path);

      if (!mounted) return;
      setState(() {
        _profileImagePath = pickedFile.path;
      });
    }
  }

  // Menampilkan pilihan sumber gambar
  void _showPicker() {
    showModalBottomSheet(
      context: context,
      builder: (context) {
        return Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            const ListTile(
              title: Text(
                'Image Source',
                style: TextStyle(fontWeight: FontWeight.bold),
              ),
            ),
            ListTile(
              leading: const Icon(Icons.photo_library),
              title: const Text('Gallery'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.gallery);
              },
            ),
            ListTile(
              leading: const Icon(Icons.photo_camera),
              title: const Text('Camera'),
              onTap: () {
                Navigator.of(context).pop();
                _getImage(ImageSource.camera);
              },
            ),
          ],
        );
      },
    );
  }

  // Gambar untuk avatar: foto pilihan pengguna atau placeholder
  ImageProvider get _avatarImage {
    if (_isSignedIn && _profileImagePath.isNotEmpty) {
      if (kIsWeb) return NetworkImage(_profileImagePath);
      final file = File(_profileImagePath);
      if (file.existsSync()) return FileImage(file);
    }
    return const AssetImage('images/placeholder_image.png');
  }

  // Mengubah nama lengkap: dienkripsi dulu sebelum disimpan
  Future<void> _editFullName() async {
    final controller = TextEditingController(text: _fullName);

    final newName = await showDialog<String>(
      context: context,
      builder: (context) => AlertDialog(
        title: const Text('Ubah Nama'),
        content: TextField(
          controller: controller,
          autofocus: true,
          decoration: const InputDecoration(
            labelText: 'Nama Lengkap',
            border: OutlineInputBorder(),
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: const Text('Batal'),
          ),
          TextButton(
            onPressed: () => Navigator.pop(context, controller.text.trim()),
            child: const Text('Simpan'),
          ),
        ],
      ),
    );

    if (newName == null || newName.isEmpty) return;

    final prefs = await SharedPreferences.getInstance();
    final keyString = prefs.getString('key') ?? '';
    final ivString = prefs.getString('iv') ?? '';
    if (keyString.isEmpty || ivString.isEmpty) return;

    final key = encrypt.Key.fromBase64(keyString);
    final iv = encrypt.IV.fromBase64(ivString);
    final encrypter = encrypt.Encrypter(encrypt.AES(key));

    await prefs.setString(
      'fulname',
      encrypter.encrypt(newName, iv: iv).base64,
    );

    if (!mounted) return;
    setState(() {
      _fullName = newName;
    });
  }

  // Sign out (materi 24): isSignedIn jadi false,
  // name, username, password diisi String kosong lalu disimpan
  Future<void> _signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    await prefs.setString('fulname', '');
    await prefs.setString('username', '');
    await prefs.setString('password', '');

    if (!mounted) return;
    setState(() {
      _isSignedIn = false;
      _fullName = '';
      _username = '';
    });
  }

  @override
  Widget build(BuildContext context) {
    final dividerColor = Colors.deepPurple.withValues(alpha: 0.2);

    return Scaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            // Header + foto profil (menimpa batas header)
            Stack(
              children: [
                Container(
                  width: double.infinity,
                  height: 200,
                  color: Colors.deepPurple,
                ),
                Padding(
                  padding: const EdgeInsets.only(top: 150),
                  child: Align(
                    alignment: Alignment.topCenter,
                    child: Stack(
                      children: [
                        Container(
                          padding: const EdgeInsets.all(4),
                          decoration: BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                            border: Border.all(
                              color: Colors.deepPurple,
                              width: 2,
                            ),
                          ),
                          child: CircleAvatar(
                            radius: 50,
                            backgroundColor: Colors.white,
                            backgroundImage: _avatarImage,
                             onBackgroundImageError: (_, _) {},
                          ),
                        ),
                        // Tombol kamera pada foto profil
                        if (_isSignedIn)
                          Positioned(
                            bottom: 0,
                            right: 0,
                            child: Container(
                              decoration: BoxDecoration(
                                color: Colors.deepPurple,
                                shape: BoxShape.circle,
                                border: Border.all(
                                  color: Colors.white,
                                  width: 2,
                                ),
                              ),
                              child: IconButton(
                                icon: const Icon(
                                  Icons.camera_alt,
                                  color: Colors.white,
                                  size: 20,
                                ),
                                onPressed: _showPicker,
                              ),
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            const SizedBox(height: 20),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Column(
                children: [
                  Divider(color: dividerColor, height: 1),
                  ProfileInfoItem(
                    icon: Icons.lock,
                    iconColor: Colors.amber,
                    label: 'Pengguna',
                    value: _username,
                  ),
                  Divider(color: dividerColor, height: 1),
                  ProfileInfoItem(
                    icon: Icons.person,
                    iconColor: Colors.deepPurple,
                    label: 'Nama',
                    value: _fullName,
                    onEdit: _isSignedIn ? _editFullName : null,
                  ),
                  Divider(color: dividerColor, height: 1),
                  ProfileInfoItem(
                    icon: Icons.favorite,
                    iconColor: Colors.red,
                    label: 'Favorit',
                    value: _isSignedIn ? '$_favoriteCount' : '',
                  ),
                  Divider(color: dividerColor, height: 1),
                  const SizedBox(height: 20),
                  TextButton(
                    onPressed: () {
                      if (_isSignedIn) {
                        _signOut();
                      } else {
                        Navigator.pushNamed(context, '/signin');
                      }
                    },
                    child: Text(
                      _isSignedIn ? 'Sign Out' : 'Sign In',
                      style: const TextStyle(
                        fontSize: 18,
                        fontWeight: FontWeight.bold,
                        color: Colors.deepPurple,
                      ),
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

// Widget Komponen ProfileInfoItem
class ProfileInfoItem extends StatelessWidget {
  final IconData icon;
  final Color iconColor;
  final String label;
  final String value;
  final VoidCallback? onEdit;

  const ProfileInfoItem({
    super.key,
    required this.icon,
    required this.iconColor,
    required this.label,
    required this.value,
    this.onEdit,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8.0),
      child: Row(
        children: [
          SizedBox(
            width: MediaQuery.of(context).size.width / 3,
            child: Row(
              children: [
                Icon(icon, color: iconColor),
                const SizedBox(width: 8),
                Text(
                  label,
                  style: const TextStyle(
                    fontWeight: FontWeight.bold,
                    fontSize: 16,
                  ),
                ),
              ],
            ),
          ),
          Expanded(
            child: Text(
              ': $value',
              style: const TextStyle(fontSize: 16),
            ),
          ),
          if (onEdit != null)
            IconButton(
              icon: const Icon(Icons.edit, color: Colors.deepPurple),
              onPressed: onEdit,
            ),
        ],
      ),
    );
  }
}