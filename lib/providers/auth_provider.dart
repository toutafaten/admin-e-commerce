import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:shared_preferences/shared_preferences.dart';
import '../services/api_service.dart';

class AuthProvider with ChangeNotifier {
  bool _isAuthenticated = false;
  bool _isLoading = true; // ← true au départ pour afficher le loader
  String? _token;
  String? _errorMessage;
  Map<String, dynamic>? _adminData;

  bool get isAuthenticated => _isAuthenticated;
  bool get isLoading => _isLoading;
  String? get errorMessage => _errorMessage;
  Map<String, dynamic>? get adminData => _adminData;
  String? get token => _token;

  AuthProvider() {
    _restoreSession();
  }

  // ✅ RESTAURER SESSION AU DÉMARRAGE (sans appel serveur)
  Future<void> _restoreSession() async {
    try {
      final prefs = await SharedPreferences.getInstance();
      final savedToken = prefs.getString('admin_token');
      final loginTimestamp = prefs.getInt('login_timestamp');
      final adminDataJson = prefs.getString('admin_data');

      if (savedToken != null && loginTimestamp != null) {
        // Vérifier expiration locale (7 jours)
        final loginDate = DateTime.fromMillisecondsSinceEpoch(loginTimestamp);
        final daysSince = DateTime.now().difference(loginDate).inDays;

        if (daysSince < 7) {
          _token = savedToken;
          _isAuthenticated = true;
          if (adminDataJson != null) {
            _adminData = jsonDecode(adminDataJson);
          }
          debugPrint('✅ Session restaurée (${daysSince}j)');
        } else {
          debugPrint('⏰ Token expiré (${daysSince}j)');
          await _clearSavedData(prefs);
        }
      }
    } catch (e) {
      debugPrint('❌ Erreur restauration: $e');
      // NE PAS effacer la session en cas d'erreur
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // ✅ CONNEXION
  Future<bool> login(String email, String password) async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final response = await ApiService.login(email, password);

      if (response['success'] == true) {
        final data = response['data'];
        _token = data['token'];
        _adminData = {
          'id': data['id'],
          'name': data['name'],
          'email': data['email'],
          'phone': data['phone'],
        };
        _isAuthenticated = true;

        // Sauvegarder localement
        final prefs = await SharedPreferences.getInstance();
        await prefs.setString('admin_token', _token!);
        await prefs.setString('admin_data', jsonEncode(_adminData));
        await prefs.setInt('login_timestamp', DateTime.now().millisecondsSinceEpoch);

        debugPrint('✅ Connexion réussie: ${_adminData!['name']}');
        _isLoading = false;
        notifyListeners();
        return true;
      } else {
        _errorMessage = response['message'] ?? 'Erreur de connexion';
        _isLoading = false;
        notifyListeners();
        return false;
      }
    } catch (e) {
      _errorMessage = 'Erreur réseau: $e';
      _isLoading = false;
      notifyListeners();
      return false;
    }
  }

  // ✅ DÉCONNEXION
  Future<void> signOut() async {
    try {
      if (_token != null) {
        await ApiService.logout(_token!);
      }
    } catch (e) {
      debugPrint('❌ Erreur logout serveur: $e');
    }

    final prefs = await SharedPreferences.getInstance();
    await _clearSavedData(prefs);

    _isAuthenticated = false;
    _token = null;
    _adminData = null;
    _errorMessage = null;

    notifyListeners();
  }

  // ✅ EFFACER DONNÉES SAUVEGARDÉES
  Future<void> _clearSavedData(SharedPreferences prefs) async {
    await prefs.remove('admin_token');
    await prefs.remove('admin_data');
    await prefs.remove('login_timestamp');
  }

  void clearError() {
    _errorMessage = null;
    notifyListeners();
  }
}