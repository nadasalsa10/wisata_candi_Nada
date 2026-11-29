import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:shared_preferences/shared_preferences.dart';
import 'package:wisata_candi_nada/providers/auth_provider.dart';
import 'package:wisata_candi_nada/screen/sign_up_screen.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;
  String _errorText = '';

  // Mengambil data terenkripsi dari SharedPreferences lalu mendekripsinya
  Future<Map<String, String>> _retrieveAndDecryptDataFromPrefs(
    SharedPreferences prefs,
  ) async {
    try {
      final encryptedUsername = prefs.getString('username') ?? '';
      final encryptedPassword = prefs.getString('password') ?? '';
      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';

      // Belum ada data yang tersimpan
      if (encryptedUsername.isEmpty ||
          encryptedPassword.isEmpty ||
          keyString.isEmpty ||
          ivString.isEmpty) {
        return {};
      }

      final encrypt.Key key = encrypt.Key.fromBase64(keyString);
      final iv = encrypt.IV.fromBase64(ivString);
      final encrypter = encrypt.Encrypter(encrypt.AES(key));

      final decryptedUsername =
          encrypter.decrypt64(encryptedUsername, iv: iv);
      final decryptedPassword =
          encrypter.decrypt64(encryptedPassword, iv: iv);

      return {
        'username': decryptedUsername,
        'password': decryptedPassword,
      };
    } catch (e) {
      print('Error decrypting stored data: $e');
      return {};
    }
  }

  Future<void> _signIn() async {
    setState(() {
      _errorText = '';
    });

    if (!_formKey.currentState!.validate()) {
      return;
    }

    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();

    print('Sign in attempt');

    final prefs = await SharedPreferences.getInstance();
    final data = await _retrieveAndDecryptDataFromPrefs(prefs);

    if (!mounted) return;

    if (data.isEmpty) {
      print('No stored credentials found');
      setState(() {
        _errorText = 'Belum ada akun terdaftar. Silakan daftar terlebih dahulu.';
      });
      return;
    }

    if (username == data['username'] && password == data['password']) {
      await prefs.setBool('isSignedIn', true);
      print('Sign in succeeded');

      if (!mounted) return;

      // Tutup semua layar di atas, lalu tampilkan Home
      Navigator.of(context).popUntil((route) => route.isFirst);
      context.read<AuthProvider>().signIn(username);
    } else {
      print('Username or password is incorrect');
      setState(() {
        _errorText = 'Nama pengguna atau kata sandi salah.';
      });
    }
  }

  @override
  void dispose() {
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(
        title: const Text('Sign In'),
      ),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              const SizedBox(height: 32),
              // Kolom isian nama pengguna
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Pengguna',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama pengguna tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              // Kolom isian kata sandi
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Kata Sandi',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword ? Icons.visibility_off : Icons.visibility,
                      color: Colors.red,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Kata sandi tidak boleh kosong';
                  }
                  return null;
                },
              ),
              if (_errorText.isNotEmpty) ...[
                const SizedBox(height: 8),
                Align(
                  alignment: Alignment.centerLeft,
                  child: Text(
                    _errorText,
                    style: const TextStyle(color: Colors.red, fontSize: 12),
                  ),
                ),
              ],
              const SizedBox(height: 24),
              // Tombol Sign In
              ElevatedButton(
                onPressed: _signIn,
                child: const Text('Sign In'),
              ),
              const SizedBox(height: 16),
              // Tautan ke halaman daftar
              TextButton(
                onPressed: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const SignUpScreen(),
                    ),
                  );
                },
                child: const Text('Belum punya akun? Daftar di sini'),
              ),
            ],
          ),
        ),
      ),
    );
  }
}