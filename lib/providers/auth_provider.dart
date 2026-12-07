import 'package:encrypt/encrypt.dart' as encrypt;
import 'package:flutter/foundation.dart';
import 'package:shared_preferences/shared_preferences.dart';

class AuthProvider extends ChangeNotifier {
  bool _isSignedIn = false;
  String _username = '';
  bool _isInitialized = false;

  bool get isSignedIn => _isSignedIn;
  String get username => _username;
  bool get isInitialized => _isInitialized;

  AuthProvider() {
    _loadAuthState();
  }

  Future<void> _loadAuthState() async {
    final prefs = await SharedPreferences.getInstance();
    final savedSignedIn = prefs.getBool('isSignedIn') ?? false;

    if (savedSignedIn) {
      final encryptedUsername = prefs.getString('username') ?? '';
      final keyString = prefs.getString('key') ?? '';
      final ivString = prefs.getString('iv') ?? '';

      if (encryptedUsername.isNotEmpty &&
          keyString.isNotEmpty &&
          ivString.isNotEmpty) {
        try {
          final key = encrypt.Key.fromBase64(keyString);
          final iv = encrypt.IV.fromBase64(ivString);
          final encrypter = encrypt.Encrypter(encrypt.AES(key));
          _username = encrypter.decrypt64(encryptedUsername, iv: iv);
          _isSignedIn = true;
        } catch (e) {
          debugPrint('Error memuat sesi login: $e');
          _isSignedIn = false;
        }
      }
    }

    _isInitialized = true;
    notifyListeners();
  }

  Future<void> signIn(String username) async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', true);
    _isSignedIn = true;
    _username = username;
    notifyListeners();
  }

  Future<void> signOut() async {
    final prefs = await SharedPreferences.getInstance();
    await prefs.setBool('isSignedIn', false);
    _isSignedIn = false;
    _username = '';
    notifyListeners();
  }
}