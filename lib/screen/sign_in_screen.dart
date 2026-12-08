import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';

class SignInScreen extends StatefulWidget {
  const SignInScreen({super.key});

  @override
  State<SignInScreen> createState() => _SignInScreenState();
}

class _SignInScreenState extends State<SignInScreen> {
  // TODO: 1. Deklarasikan variabel
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  String _errorText = '';
  bool _isSignedIn = false;
  bool _obscurePassword = true;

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

      final decryptedUsername = encrypter.decrypt64(encryptedUsername, iv: iv);
      final decryptedPassword = encrypter.decrypt64(encryptedPassword, iv: iv);

      return {'username': decryptedUsername, 'password': decryptedPassword};
    } catch (e) {
      print('Error decrypting stored data: $e');
      return {};
    }
  }

  Future<void> _signIn() async {
    final username = _usernameController.text.trim();
    final password = _passwordController.text.trim();
    print('Sign in attempt');

    if (username.isEmpty || password.isEmpty) {
      print('Username and password cannot be empty');
      setState(() {
        _errorText = 'Nama pengguna dan kata sandi tidak boleh kosong.';
      });
      return;
    }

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
      setState(() {
        _errorText = '';
        _isSignedIn = true;
      });
      await prefs.setBool('isSignedIn', true);
      print('Sign in succeeded, isSignedIn: $_isSignedIn');

      if (!mounted) return;

      // Hapus semua halaman di tumpukan navigasi, lalu buka layar utama
      final navigator = Navigator.of(context);
      navigator.popUntil((route) => route.isFirst);
      navigator.pushReplacementNamed('/');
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
      // TODO: 2. Pasang AppBar
      appBar: AppBar(title: const Text('Sign In')),
      // TODO: 3. Pasang body
      body: Center(
        child: SingleChildScrollView(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Form(
              child: Column(
                // TODO: 4. Atur alignment
                mainAxisAlignment: MainAxisAlignment.center,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  // TODO: 5. Pasang TextFormField nama pengguna
                  TextFormField(
                    controller: _usernameController,
                    decoration: const InputDecoration(
                      labelText: 'Nama Pengguna',
                      border: OutlineInputBorder(),
                    ),
                  ),
                  // TODO: 6. Pasang TextFormField kata sandi
                  const SizedBox(height: 20),
                  TextFormField(
                    controller: _passwordController,
                    decoration: InputDecoration(
                      labelText: 'Kata Sandi',
                      errorText: _errorText.isNotEmpty ? _errorText : null,
                      border: const OutlineInputBorder(),
                      suffixIcon: IconButton(
                        onPressed: () {
                          setState(() {
                            _obscurePassword = !_obscurePassword;
                          });
                        },
                        icon: Icon(
                          _obscurePassword
                              ? Icons.visibility_off
                              : Icons.visibility,
                        ),
                      ),
                    ),
                    obscureText: _obscurePassword,
                  ),
                  // TODO: 7. Pasang ElevatedButton Sign In
                  const SizedBox(height: 20),
                  ElevatedButton(
                    onPressed: _signIn,
                    child: const Text('Sign In'),
                  ),
                  // TODO: 8. Pasang TextButton Sign Up
                  const SizedBox(height: 10),
                  TextButton(
                    onPressed: () {
                      Navigator.pushNamed(context, '/signup');
                    },
                    child: const Text('Belum punya akun? Daftar di sini.'),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }
}