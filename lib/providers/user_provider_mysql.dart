import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import '../models/user_model.dart';
import '../services/api_service.dart';

class UserProvider with ChangeNotifier {
  List<UserModel> _users = [];
  bool _isLoading = false;
  String? _error;

  List<UserModel> get users => _users;
  bool get isLoading => _isLoading;
  String? get error => _error;
  int get totalUsers => _users.length;
  int get maleUsers => _users.where((user) => user.gender.toLowerCase() == 'male').length;
  int get femaleUsers => _users.where((user) => user.gender.toLowerCase() == 'female').length;

  // Récupérer tous les utilisateurs
  Future<void> fetchUsers() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('🔄 Fetching users from MySQL...');

      final response = await ApiService.getUsers();

      if (response['success']) {
        final List<dynamic> usersData = response['data'] ?? [];

        _users = usersData.map((userData) {
          return UserModel(
            id: userData['id'],
            firstName: userData['firstName'] ?? '',
            lastName: userData['lastName'] ?? '',
            name: userData['name'] ?? '',
            phone: userData['phone'] ?? '',
            gender: userData['gender'] ?? 'male',
            wilaya: userData['wilaya'] ?? '',
            profileImageBase64: userData['profileImage'],
            favorites: userData['favorites'] != null
                ? List<String>.from(userData['favorites'])
                : [],
            createdAt: DateTime.parse(userData['createdAt']),
          );
        }).toList();

        debugPrint('✅ Fetched ${_users.length} users');
        _error = null;
      } else {
        _error = response['message'] ?? 'Erreur lors de la récupération des utilisateurs';
        debugPrint('❌ Error: $_error');
      }
    } catch (e) {
      _error = 'Erreur de connexion: $e';
      debugPrint('❌ Exception: $_error');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  // Mettre à jour un utilisateur
  Future<bool> updateUser(String userId, Map<String, dynamic> data) async {
    try {
      debugPrint('📝 Updating user: $userId');

      final response = await ApiService.updateUser(userId, data);

      if (response['success']) {
        int index = _users.indexWhere((user) => user.id == userId);
        if (index != -1) {
          // Recharger les utilisateurs pour avoir les données à jour
          await fetchUsers();
        }
        debugPrint('✅ User updated successfully');
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to update user: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de la mise à jour: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // Mettre à jour l'image de profil
  Future<bool> updateProfileImage(String userId, Uint8List imageBytes) async {
    try {
      String base64Image = base64Encode(imageBytes);

      final response = await ApiService.updateUser(userId, {
        'profileImage': base64Image,
      });

      if (response['success']) {
        int index = _users.indexWhere((user) => user.id == userId);
        if (index != -1) {
          _users[index] = _users[index].copyWith(profileImageBase64: base64Image);
          notifyListeners();
        }
        debugPrint('✅ Profile image updated successfully');
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to update profile image: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de la mise à jour de l\'image: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // Supprimer l'image de profil
  Future<bool> removeProfileImage(String userId) async {
    try {
      final response = await ApiService.updateUser(userId, {
        'profileImage': null,
      });

      if (response['success']) {
        int index = _users.indexWhere((user) => user.id == userId);
        if (index != -1) {
          _users[index] = _users[index].copyWith(profileImageBase64: null);
          notifyListeners();
        }
        debugPrint('✅ Profile image removed successfully');
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to remove profile image: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de la suppression de l\'image: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // Supprimer un utilisateur
  Future<bool> deleteUser(String userId) async {
    try {
      debugPrint('🗑️ Deleting user: $userId');

      final response = await ApiService.deleteUser(userId);

      if (response['success']) {
        _users.removeWhere((user) => user.id == userId);
        debugPrint('✅ User deleted successfully');
        notifyListeners();
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to delete user: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de la suppression: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // Rechercher des utilisateurs
  List<UserModel> searchUsers(String query) {
    if (query.isEmpty) return _users;
    query = query.toLowerCase();
    return _users.where((user) {
      return user.firstName.toLowerCase().contains(query) ||
          user.lastName.toLowerCase().contains(query) ||
          user.name.toLowerCase().contains(query) ||
          user.phone.contains(query) ||
          user.wilaya.toLowerCase().contains(query);
    }).toList();
  }

  // Filtrer par genre
  List<UserModel> filterByGender(String? gender) {
    if (gender == null || gender.isEmpty) return _users;
    return _users.where((user) =>
    user.gender.toLowerCase() == gender.toLowerCase()).toList();
  }

  // Filtrer par wilaya
  List<UserModel> filterByWilaya(String? wilaya) {
    if (wilaya == null || wilaya.isEmpty) return _users;
    return _users.where((user) =>
        user.wilaya.toLowerCase().contains(wilaya.toLowerCase())).toList();
  }

  // Obtenir les utilisateurs avec le plus de favoris
  List<UserModel> getUsersWithMostFavorites({int limit = 10}) {
    List<UserModel> sortedUsers = List.from(_users);
    sortedUsers.sort((a, b) => b.favoritesCount.compareTo(a.favoritesCount));
    return sortedUsers.take(limit).toList();
  }

  // Obtenir les wilayas uniques
  List<String> getUniqueWilayas() {
    Set<String> wilayas = _users.map((user) => user.wilaya).toSet();
    List<String> sortedWilayas = wilayas.toList();
    sortedWilayas.sort();
    return sortedWilayas;
  }

  // Statistiques par wilaya
  Map<String, int> getUsersCountByWilaya() {
    Map<String, int> wilayaCount = {};
    for (UserModel user in _users) {
      wilayaCount[user.wilaya] = (wilayaCount[user.wilaya] ?? 0) + 1;
    }
    return wilayaCount;
  }

  // Récupérer les produits favoris d'un utilisateur
  Future<List<String>> getUserFavoriteProducts(String userId) async {
    try {
      UserModel? user = _users.firstWhere(
            (u) => u.id == userId,
        orElse: () => throw Exception('User not found'),
      );
      return user.favorites;
    } catch (e) {
      debugPrint('Error getting user favorites: $e');
      return [];
    }
  }

  // Supprimer un produit des favoris
  Future<bool> removeFavoriteFromUser(String userId, String productId) async {
    try {
      UserModel user = _users.firstWhere((u) => u.id == userId);
      List<String> updatedFavorites = List.from(user.favorites);
      updatedFavorites.remove(productId);

      await updateUser(userId, {'favorites': updatedFavorites});
      return true;
    } catch (e) {
      debugPrint('Error removing favorite: $e');
      return false;
    }
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}