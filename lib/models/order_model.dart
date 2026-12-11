import 'package:flutter/foundation.dart';

class Order {
  final String id;
  final String customerName;
  final String phone;
  final String address;
  final String email;
  final List<OrderProduct> products;
  final double totalPrice;
  final String status;
  final DateTime createdAt;
  final DateTime? updatedAt;
  final String? notes;
  final String? userId;
  // 📍 Coordonnées GPS envoyées par l'app client (optionnelles)
  final double? latitude;
  final double? longitude;

  // Nouvelles propriétés pour les informations utilisateur
  final String? userFirstName;
  final String? userLastName;
  final String? userPhone;
  final String? userWilaya;

  Order({
    required this.id,
    required this.customerName,
    required this.phone,
    required this.address,
    this.email = '',
    required this.products,
    required this.totalPrice,
    required this.status,
    required this.createdAt,
    this.updatedAt,
    this.notes,
    this.userId,
    this.latitude,
    this.longitude,
    // Nouvelles propriétés
    this.userFirstName,
    this.userLastName,
    this.userPhone,
    this.userWilaya,
  });

  // ✅ Indique si une position GPS a été envoyée avec la commande
  bool get hasLocation => latitude != null && longitude != null;

  // Conversion vers JSON
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'customerName': customerName,
      'phone': phone,
      'address': address,
      'email': email,
      'products': products.map((product) => product.toJson()).toList(),
      'totalPrice': totalPrice,
      'status': status,
      'createdAt': createdAt.millisecondsSinceEpoch,
      'updatedAt': updatedAt?.millisecondsSinceEpoch,
      'notes': notes,
      'userId': userId,
      'latitude': latitude,
      'longitude': longitude,
      // Nouvelles propriétés dans le JSON
      'userFirstName': userFirstName,
      'userLastName': userLastName,
      'userPhone': userPhone,
      'userWilaya': userWilaya,
    };
  }

  // Création depuis JSON
  factory Order.fromJson(Map<String, dynamic> json) {
    try {
      // Gestion des dates
      DateTime parseDate(dynamic dateField) {
        if (dateField == null) return DateTime.now();
        if (dateField is int) return DateTime.fromMillisecondsSinceEpoch(dateField);
        if (dateField is String) return DateTime.tryParse(dateField) ?? DateTime.now();
        if (dateField is DateTime) return dateField;
        return DateTime.now();
      }

      // Gestion des produits
      List<OrderProduct> parseProducts(List<dynamic>? productsJson) {
        if (productsJson == null) return [];
        return productsJson.map((productJson) {
          return OrderProduct.fromJson(productJson);
        }).toList();
      }

      return Order(
        id: json['id'] ?? '',
        customerName: json['customerName'] ?? json['name'] ?? 'Unknown Customer',
        phone: json['phone'] ?? '',
        address: json['address'] ?? '',
        email: json['email'] ?? '',
        products: parseProducts(json['products'] as List<dynamic>?),
        totalPrice: _parseDouble(json['totalPrice'] ?? json['totalAmount'] ?? 0),
        status: json['status'] ?? 'pending',
        createdAt: parseDate(json['createdAt']),
        updatedAt: json['updatedAt'] != null ? parseDate(json['updatedAt']) : null,
        notes: json['notes'],
        userId: json['userId'],
        latitude: _parseNullableDouble(json['latitude']),
        longitude: _parseNullableDouble(json['longitude']),
        // Nouvelles propriétés depuis le JSON
        userFirstName: json['userFirstName'],
        userLastName: json['userLastName'],
        userPhone: json['userPhone'],
        userWilaya: json['userWilaya'],
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error parsing Order from JSON: $e');
        print('JSON data: $json');
      }
      rethrow;
    }
  }

  // Méthode pour créer une copie avec des valeurs modifiées
  Order copyWith({
    String? id,
    String? userId,
    String? customerName,
    String? phone,
    String? address,
    String? email,
    List<OrderProduct>? products,
    double? totalPrice,
    String? status,
    DateTime? createdAt,
    DateTime? updatedAt,
    String? notes,
    String? userFirstName,
    String? userLastName,
    String? userPhone,
    String? userWilaya,
    double? latitude,
    double? longitude,
  }) {
    return Order(
      id: id ?? this.id,
      userId: userId ?? this.userId,
      customerName: customerName ?? this.customerName,
      phone: phone ?? this.phone,
      address: address ?? this.address,
      email: email ?? this.email,
      products: products ?? this.products,
      totalPrice: totalPrice ?? this.totalPrice,
      status: status ?? this.status,
      createdAt: createdAt ?? this.createdAt,
      updatedAt: updatedAt ?? this.updatedAt,
      notes: notes ?? this.notes,
      userFirstName: userFirstName ?? this.userFirstName,
      userLastName: userLastName ?? this.userLastName,
      userPhone: userPhone ?? this.userPhone,
      userWilaya: userWilaya ?? this.userWilaya,
      latitude: latitude ?? this.latitude,
      longitude: longitude ?? this.longitude,
    );
  }

  // Getter pour le nom complet de l'utilisateur
  String get fullUserName {
    if (userFirstName != null && userLastName != null) {
      return '${userFirstName!.trim()} ${userLastName!.trim()}'.trim();
    } else if (userFirstName != null) {
      return userFirstName!.trim();
    } else if (userLastName != null) {
      return userLastName!.trim();
    }
    return customerName; // Fallback
  }

  // Getter pour le téléphone principal (utilisateur ou commande)
  String get primaryPhone {
    return userPhone?.isNotEmpty == true ? userPhone! : phone;
  }

  // Getter pour savoir si on a des infos utilisateur
  bool get hasUserInfo {
    return userFirstName != null || userLastName != null || userPhone != null || userWilaya != null;
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  // ✅ Comme _parseDouble mais retourne null si la valeur est absente/invalide
  // (utile pour latitude/longitude, qui sont optionnelles)
  static double? _parseNullableDouble(dynamic value) {
    if (value == null) return null;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value);
    return null;
  }

  // ✅ Somme fiable du total de la commande, basée sur le calcul correct
  // de chaque ligne (quantité × unité × prix), plutôt que sur la valeur
  // brute envoyée par le serveur.
  double get calculatedTotalPrice =>
      products.fold(0.0, (sum, product) => sum + product.correctTotalPrice);

  @override
  String toString() {
    return 'Order(id: $id, customer: $customerName, user: $fullUserName, total: $totalPrice, status: $status, products: ${products.length})';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is Order && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}

class OrderProduct {
  final String productId;
  final String nameEn;
  final String nameAr;
  final double price;
  final int quantity;
  final double unit;
  final double totalPrice;

  OrderProduct({
    required this.productId,
    required this.nameEn,
    required this.nameAr,
    required this.price,
    required this.quantity,
    required this.unit,
    required this.totalPrice,
  });

  // Conversion vers JSON
  Map<String, dynamic> toJson() {
    return {
      'productId': productId,
      'nameEn': nameEn,
      'nameAr': nameAr,
      'price': price,
      'quantity': quantity,
      'unit': unit,
      'totalPrice': totalPrice,
    };
  }

  // Création depuis JSON
  factory OrderProduct.fromJson(Map<String, dynamic> json) {
    try {
      return OrderProduct(
        productId: json['productId'] ?? '',
        nameEn: json['nameEn'] ?? 'Unknown Product',
        nameAr: json['nameAr'] ?? 'منتج غير معروف',
        price: _parseDouble(json['price'] ?? json['priceAtPurchase'] ?? 0),
        quantity: _parseInt(json['quantity'] ?? 1),
        unit: _parseDouble(json['unit'] ?? 1.0),
        totalPrice: _parseDouble(json['totalPrice'] ?? json['itemTotal'] ?? 0),
      );
    } catch (e) {
      if (kDebugMode) {
        print('Error parsing OrderProduct from JSON: $e');
        print('Product JSON data: $json');
      }
      rethrow;
    }
  }

  // Méthode pour créer une copie avec des valeurs modifiées
  OrderProduct copyWith({
    String? productId,
    String? nameEn,
    String? nameAr,
    double? price,
    int? quantity,
    double? unit,
    double? totalPrice,
  }) {
    return OrderProduct(
      productId: productId ?? this.productId,
      nameEn: nameEn ?? this.nameEn,
      nameAr: nameAr ?? this.nameAr,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      totalPrice: totalPrice ?? this.totalPrice,
    );
  }

  static double _parseDouble(dynamic value) {
    if (value == null) return 0.0;
    if (value is double) return value;
    if (value is int) return value.toDouble();
    if (value is String) return double.tryParse(value) ?? 0.0;
    return 0.0;
  }

  static int _parseInt(dynamic value) {
    if (value == null) return 0;
    if (value is int) return value;
    if (value is double) return value.round();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  // ✅ Calcul correct et fiable du total ligne : الكمية × الوحدة × سعر البيع
  // On ne fait plus confiance au champ "totalPrice" envoyé par le serveur
  // (qui ne faisait parfois que quantity × price, sans la unité), on le
  // recalcule toujours nous-mêmes ici, exactement comme côté app client.
  double get correctTotalPrice => quantity * unit * price;

  @override
  String toString() {
    return 'OrderProduct(nameEn: $nameEn, quantity: $quantity, total: $totalPrice)';
  }
}