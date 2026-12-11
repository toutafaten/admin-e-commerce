import 'dart:convert';
import 'dart:typed_data';

class UserModel {
  final String id;
  final String firstName;
  final String lastName;
  final String name;
  final String phone;
  final String gender;
  final String wilaya;
  final String? profileImageBase64;
  final List<String> favorites;
  final DateTime createdAt;
  final DateTime? updatedAt;

  UserModel({
    required this.id,
    required this.firstName,
    required this.lastName,
    required this.name,
    required this.phone,
    required this.gender,
    required this.wilaya,
    this.profileImageBase64,
    required this.favorites,
    required this.createdAt,
    this.updatedAt,
  });

  /// Convertir depuis JSON (API MySQL)
  factory UserModel.fromJson(Map<String, dynamic> json) {
    // Gérer createdAt
    DateTime createdAt;
    if (json['createdAt'] is String) {
      createdAt = DateTime.parse(json['createdAt']).toLocal();
    } else if (json['createdAt'] is int) {
      createdAt = DateTime.fromMillisecondsSinceEpoch(json['createdAt']);
    } else {
      createdAt = DateTime.now();
    }

    // Gérer updatedAt
    DateTime? updatedAt;
    if (json['updatedAt'] != null) {
      if (json['updatedAt'] is String) {
        updatedAt = DateTime.parse(json['updatedAt']).toLocal();
      } else if (json['updatedAt'] is int) {
        updatedAt = DateTime.fromMillisecondsSinceEpoch(json['updatedAt']);
      }
    }

    // Convertir favorites (peut être une chaîne JSON ou une liste)
    List<String> favoritesList = [];
    if (json['favorites'] is String) {
      try {
        final favoritesJson = jsonDecode(json['favorites']);
        if (favoritesJson is List) {
          favoritesList = List<String>.from(favoritesJson.map((x) => x.toString()));
        }
      } catch (e) {
        print('Erreur parsing favorites: $e');
      }
    } else if (json['favorites'] is List) {
      favoritesList = List<String>.from(json['favorites'].map((x) => x.toString()));
    }

    return UserModel(
      id: json['id']?.toString() ?? '',
      firstName: json['firstName'] ?? '',
      lastName: json['lastName'] ?? '',
      name: json['name'] ?? '',
      phone: json['phone'] ?? '',
      gender: json['gender'] ?? '',
      wilaya: json['wilaya'] ?? '',
      profileImageBase64: json['profileImage'],
      favorites: favoritesList,
      createdAt: createdAt,
      updatedAt: updatedAt,
    );
  }

  /// Convertir en Map pour l'API
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstName': firstName,
      'lastName': lastName,
      'name': name,
      'phone': phone,
      'gender': gender,
      'wilaya': wilaya,
      'profileImage': profileImageBase64,
      'favorites': jsonEncode(favorites),
      'createdAt': createdAt.toIso8601String(),
      'updatedAt': updatedAt?.toIso8601String(),
    };
  }

  /// Copier avec modifications
  UserModel copyWith({
    String? id,
    String? firstName,
    String? lastName,
    String? name,
    String? phone,
    String? gender,
    String? wilaya,
    String? profileImageBase64,
    List<String>? favorites,
    DateTime? createdAt,
    DateTime? updatedAt,
  }) {
    return UserModel(
      id: id ?? this.id,
      firstName: firstName ?? this.firstName,
      lastName: lastName ?? this.lastName,
      name: name ?? this.name,
      phone: phone ?? this.phone,
      gender: gender ?? this.gender,
      wilaya: wilaya ?? this.wilaya,
      profileImageBase64: profileImageBase64 ?? this.profileImageBase64,
      favorites: favorites ?? this.favorites,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
    );
  }

  /// Nom complet
  String getFullName() => '$firstName $lastName'.trim();

  /// Nom affiché
  String getDisplayName() => name.isNotEmpty ? name : getFullName();

  /// Vérifie si image existe
  bool get hasProfileImage =>
      profileImageBase64 != null && profileImageBase64!.isNotEmpty;

  /// Nombre de favoris
  int get favoritesCount => favorites.length;

  /// Vérifie si un produit est en favoris
  bool isFavorite(String productId) => favorites.contains(productId);

  /// Ajouter un favori
  UserModel addFavorite(String productId) {
    if (favorites.contains(productId)) return this;
    return copyWith(favorites: [...favorites, productId]);
  }

  /// Supprimer un favori
  UserModel removeFavorite(String productId) {
    return copyWith(
      favorites: favorites.where((id) => id != productId).toList(),
    );
  }

  /// Mettre à jour les informations
  UserModel updateProfile({
    String? firstName,
    String? lastName,
    String? name,
    String? phone,
    String? gender,
    String? wilaya,
    String? profileImageBase64,
  }) {
    return copyWith(
      firstName: firstName,
      lastName: lastName,
      name: name,
      phone: phone,
      gender: gender,
      wilaya: wilaya,
      profileImageBase64: profileImageBase64,
      updatedAt: DateTime.now(),
    );
  }

  /// Décoder l'image base64
  Uint8List? getProfileImageBytes() {
    if (profileImageBase64 == null || profileImageBase64!.isEmpty) {
      return null;
    }
    return ImageHelper.decodeImage(profileImageBase64!);
  }

  /// Convertir pour l'affichage
  Map<String, dynamic> toDisplayMap() {
    return {
      'id': id,
      'name': getDisplayName(),
      'phone': phone,
      'wilaya': wilaya,
      'favoritesCount': favoritesCount,
      'hasProfileImage': hasProfileImage,
      'createdAt': createdAt.toLocal().toString(),
    };
  }

  /// Vérifier l'égalité
  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
          other is UserModel &&
              runtimeType == other.runtimeType &&
              id == other.id;

  @override
  int get hashCode => id.hashCode;

  @override
  String toString() {
    return 'UserModel{id: $id, name: ${getDisplayName()}, phone: $phone, wilaya: $wilaya, favorites: ${favorites.length}}';
  }
}

/// Helper pour encoder/décoder les images
class ImageHelper {
  /// Encoder une image en base64
  static String encodeImage(List<int> bytes) => base64Encode(bytes);

  /// Décoder une image base64
  static Uint8List decodeImage(String base64String) {
    try {
      // Vérifier si c'est un format data:image/
      if (base64String.startsWith('data:image/')) {
        final parts = base64String.split(',');
        if (parts.length == 2) {
          return base64Decode(parts[1]);
        }
      }
      // Sinon décoder directement
      return base64Decode(base64String);
    } catch (e) {
      print('Erreur décodage image: $e');
      return Uint8List(0);
    }
  }

  /// Vérifier si une string est une image base64 valide
  static bool isValidBase64Image(String? str) {
    if (str == null || str.isEmpty) return false;

    try {
      // Vérifier le format data:image/
      if (str.startsWith('data:image/')) {
        final parts = str.split(',');
        if (parts.length == 2) {
          base64Decode(parts[1]);
          return true;
        }
      }

      // Vérifier base64 standard
      base64Decode(str);
      return true;
    } catch (e) {
      return false;
    }
  }
}