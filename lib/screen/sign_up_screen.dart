import 'package:flutter/material.dart';

class SignUpScreen extends StatefulWidget {
  const SignUpScreen({super.key});

  @override
  State<SignUpScreen> createState() => _SignUpScreenState();
}

class _SignUpScreenState extends State<SignUpScreen> {
  final _formKey = GlobalKey<FormState>();
  final TextEditingController _nameController = TextEditingController();
  final TextEditingController _usernameController = TextEditingController();
  final TextEditingController _passwordController = TextEditingController();

  bool _obscurePassword = true;

  // TODO: 1. Membuat metode _signUp
  void _signUp() {
    if (_formKey.currentState!.validate()) {
      final name = _nameController.text.trim();
      final username = _usernameController.text.trim();
      final password = _passwordController.text.trim();

      // Sementara hanya dicetak, penyimpanan akan dibuat di pertemuan 22
      print('name: $name, username: $username, password: $password');
    }
  }

  // TODO: 2. Membuat metode dispose
  @override
  void dispose() {
    _nameController.dispose();
    _usernameController.dispose();
    _passwordController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: const Text('Sign Up')),
      body: SingleChildScrollView(
        padding: const EdgeInsets.all(16.0),
        child: Form(
          key: _formKey,
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              TextFormField(
                controller: _nameController,
                decoration: const InputDecoration(
                  labelText: 'Nama Lengkap',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Nama tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _usernameController,
                decoration: const InputDecoration(
                  labelText: 'Username',
                  border: OutlineInputBorder(),
                ),
                validator: (value) {
                  if (value == null || value.trim().isEmpty) {
                    return 'Username tidak boleh kosong';
                  }
                  return null;
                },
              ),
              const SizedBox(height: 16),
              TextFormField(
                controller: _passwordController,
                obscureText: _obscurePassword,
                decoration: InputDecoration(
                  labelText: 'Password',
                  border: const OutlineInputBorder(),
                  suffixIcon: IconButton(
                    icon: Icon(
                      _obscurePassword
                          ? Icons.visibility_off
                          : Icons.visibility,
                    ),
                    onPressed: () {
                      setState(() {
                        _obscurePassword = !_obscurePassword;
                      });
                    },
                  ),
                ),
                validator: (value) {
                  final password = value?.trim() ?? '';

                  if (password.isEmpty) {
                    return 'Password tidak boleh kosong';
                  }

                  if (password.length < 8 ||
                      !password.contains(RegExp(r'[A-Z]')) ||
                      !password.contains(RegExp(r'[a-z]')) ||
                      !password.contains(RegExp(r'[0-9]')) ||
                      !password.contains(RegExp(r'[!@#$%^&*(),.?":{}|<>]'))) {
                    return 'Minimal 8 karakter, kombinasi A-Z, a-z, 0-9, dan karakter khusus';
                  }

                  return null;
                },
              ),
              const SizedBox(height: 24),
              ElevatedButton(onPressed: _signUp, child: const Text('Daftar')),
            ],
          ),
        ),
      ),
    );
  }
}