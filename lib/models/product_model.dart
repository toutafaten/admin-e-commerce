import '../services/api_service.dart';

class ProductModel {
  String? id;
  String? nameEn;        // Optionnel
  String nameAr;         // Obligatoire
  String? descriptionEn; // Optionnel
  String? descriptionAr; // Optionnel
  double price;
  int quantity;
  double unit;

  // ⬇️⬇️⬇️ MODIFIÉ: Maintenant ce sont des URLs, PAS du Base64!
  List<String> images;   // URLs: ["uploads/products/img_xxx.jpg", ...]

  DateTime createdAt;

  ProductModel({
    this.id,
    this.nameEn,
    required this.nameAr,
    this.descriptionEn,
    this.descriptionAr,
    required this.price,
    required this.quantity,
    required this.unit,
    required this.images,
    required this.createdAt,
  });

  // ================================================
  // ✅ POUR ENVOI API (CREATE/UPDATE)
  // ================================================
  Map<String, dynamic> toMap() {
    return {
      'nameEn': nameEn ?? '',
      'nameAr': nameAr,
      'descriptionEn': descriptionEn ?? '',
      'descriptionAr': descriptionAr ?? '',
      'price': price,
      'quantity': quantity,
      'unit': unit,
      'images': images, // ⬅️ URLs, pas Base64!
      'createdAt': createdAt.toIso8601String(),
    };
  }

  // ================================================
  // ✅ DEPUIS API (GET)
  // ================================================
  factory ProductModel.fromJson(Map<String, dynamic> json) {
    return ProductModel(
      id: json['id'] as String?,
      nameEn: json['nameEn'] as String?,
      nameAr: json['nameAr'] as String? ?? '',
      descriptionEn: json['descriptionEn'] as String?,
      descriptionAr: json['descriptionAr'] as String?,
      price: _parseDouble(json['price']),
      quantity: _parseInt(json['quantity']),
      unit: _parseDouble(json['unit']),
      images: _parseImages(json['images']),
      createdAt: _parseDateTime(json['createdAt']),
    );
  }

  // ================================================
  // ✅ DEPUIS FIRESTORE (Si vous l'utilisez encore)
  // ================================================
  factory ProductModel.fromFirestore(Map<String, dynamic> data, String id) {
    return ProductModel(
      id: id,
      nameEn: data['nameEn'] as String?,
      nameAr: data['nameAr'] as String? ?? '',
      descriptionEn: data['descriptionEn'] as String?,
      descriptionAr: data['descriptionAr'] as String?,
      price: _parseDouble(data['price']),
      quantity: _parseInt(data['quantity']),
      unit: _parseDouble(data['unit']),
      images: _parseImages(data['images']),
      createdAt: _parseDateTime(data['createdAt']),
    );
  }

  // ================================================
  // 🔧 HELPERS DE PARSING (Gestion des types)
  // ================================================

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
    if (value is double) return value.toInt();
    if (value is String) return int.tryParse(value) ?? 0;
    return 0;
  }

  static List<String> _parseImages(dynamic value) {
    if (value == null) return [];
    if (value is List) {
      return value.map((e) => e.toString()).toList();
    }
    return [];
  }

  static DateTime _parseDateTime(dynamic value) {
    if (value == null) return DateTime.now();
    if (value is DateTime) return value;
    if (value is String) {
      try {
        return DateTime.parse(value);
      } catch (e) {
        return DateTime.now();
      }
    }
    return DateTime.now();
  }

  // ================================================
  // 📝 GETTERS POUR NOM ET DESCRIPTION
  // ================================================

  String getName(bool isArabic) {
    if (isArabic) {
      return nameAr;
    }
    return nameEn ?? nameAr; // Si nameEn est null, retourne nameAr
  }

  String getDescription(bool isArabic) {
    if (isArabic) {
      return descriptionAr ?? '';
    }
    return descriptionEn ?? descriptionAr ?? '';
  }

  // ================================================
  // 🖼️ FONCTIONS POUR LES IMAGES
  // ================================================

  /// Obtenir URL complète d'une image par index
  String getImageUrl(int index) {
    if (index >= 0 && index < images.length) {
      final imagePath = images[index];

      // Si c'est déjà une URL complète, la retourner telle quelle
      if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
        return imagePath;
      }

      // Sinon, construire l'URL complète
      return ApiService.getImageUrl(imagePath);
    }
    return '';
  }

  /// Obtenir toutes les URLs complètes des images
  List<String> getFullImageUrls() {
    return images.asMap().entries.map((entry) {
      return getImageUrl(entry.key);
    }).toList();
  }

  /// Vérifier si le produit a des images
  bool hasImages() {
    return images.isNotEmpty;
  }

  /// Obtenir la première image URL
  String? getFirstImageUrl() {
    if (hasImages()) {
      return getImageUrl(0);
    }
    return null;
  }

  /// Obtenir le nombre d'images
  int getImageCount() {
    return images.length;
  }

  // ================================================
  // 📦 FONCTIONS POUR LE STOCK
  // ================================================

  /// Vérifier si en stock
  bool isInStock() {
    return quantity > 0;
  }

  /// Vérifier si stock faible
  bool isLowStock({int threshold = 10}) {
    return quantity > 0 && quantity < threshold;
  }

  /// Vérifier si rupture de stock
  bool isOutOfStock() {
    return quantity == 0;
  }

  /// Obtenir le statut du stock
  String getStockStatus(bool isArabic) {
    if (isOutOfStock()) {
      return isArabic ? 'نفذ من المخزون' : 'Out of Stock';
    } else if (isLowStock()) {
      return isArabic ? 'مخزون منخفض' : 'Low Stock';
    } else {
      return isArabic ? 'متوفر' : 'In Stock';
    }
  }

  /// Obtenir la valeur totale en stock
  double getTotalStockValue() {
    return price * quantity;
  }

  // ================================================
  // 💰 FONCTIONS POUR LE PRIX
  // ================================================

  /// Format prix pour affichage
  String getFormattedPrice({bool showCurrency = true}) {
    String formattedPrice = price.toStringAsFixed(2);
    if (showCurrency) {
      return '$formattedPrice DA';
    }
    return formattedPrice;
  }

  /// Obtenir prix avec réduction
  double getPriceWithDiscount(double discountPercent) {
    return price * (1 - discountPercent / 100);
  }

  /// Format prix avec réduction
  String getFormattedDiscountedPrice(double discountPercent) {
    final discountedPrice = getPriceWithDiscount(discountPercent);
    return '${discountedPrice.toStringAsFixed(2)} DA';
  }

  // ================================================
  // 🔄 COPIER AVEC MODIFICATIONS
  // ================================================

  ProductModel copyWith({
    String? id,
    String? nameEn,
    String? nameAr,
    String? descriptionEn,
    String? descriptionAr,
    double? price,
    int? quantity,
    double? unit,
    List<String>? images,
    DateTime? createdAt,
  }) {
    return ProductModel(
      id: id ?? this.id,
      nameEn: nameEn ?? this.nameEn,
      nameAr: nameAr ?? this.nameAr,
      descriptionEn: descriptionEn ?? this.descriptionEn,
      descriptionAr: descriptionAr ?? this.descriptionAr,
      price: price ?? this.price,
      quantity: quantity ?? this.quantity,
      unit: unit ?? this.unit,
      images: images ?? this.images,
      createdAt: createdAt ?? this.createdAt,
    );
  }

  // ================================================
  // ✅ VALIDATION
  // ================================================

  /// Valider le produit
  bool isValid() {
    return nameAr.isNotEmpty &&
        price >= 0 &&
        quantity >= 0 &&
        unit > 0;
  }

  /// Obtenir les erreurs de validation
  List<String> getValidationErrors(bool isArabic) {
    List<String> errors = [];

    if (nameAr.isEmpty) {
      errors.add(isArabic ? 'الاسم العربي مطلوب' : 'Arabic name is required');
    }

    if (price < 0) {
      errors.add(isArabic ? 'السعر يجب أن يكون موجب' : 'Price must be positive');
    }

    if (quantity < 0) {
      errors.add(isArabic ? 'الكمية يجب أن تكون موجبة' : 'Quantity must be positive');
    }

    if (unit <= 0) {
      errors.add(isArabic ? 'الوحدة يجب أن تكون أكبر من صفر' : 'Unit must be greater than zero');
    }

    return errors;
  }

  // ================================================
  // 🔍 RECHERCHE
  // ================================================

  /// Vérifier si le produit correspond à la recherche
  bool matchesSearch(String query, bool isArabic) {
    if (query.isEmpty) return true;

    final lowercaseQuery = query.toLowerCase();
    final name = getName(isArabic).toLowerCase();
    final description = getDescription(isArabic).toLowerCase();
    final priceStr = price.toString();

    return name.contains(lowercaseQuery) ||
        description.contains(lowercaseQuery) ||
        priceStr.contains(lowercaseQuery);
  }

  // ================================================
  // 🎨 AFFICHAGE ET DEBUG
  // ================================================

  /// Format pour affichage debug
  @override
  String toString() {
    return '''
ProductModel(
  id: $id,
  nameAr: $nameAr,
  nameEn: $nameEn,
  price: $price DA,
  quantity: $quantity,
  unit: $unit,
  images: ${images.length} images,
  stock: ${getStockStatus(false)},
  createdAt: ${createdAt.toString().substring(0, 19)},
)''';
  }

  /// Affichage compact
  String toShortString() {
    return '$nameAr (${getFormattedPrice()}) - Qty: $quantity';
  }

  // ================================================
  // ⚖️ ÉGALITÉ ET HASHCODE
  // ================================================

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;

    return other is ProductModel &&
        other.id == id &&
        other.nameAr == nameAr &&
        other.price == price &&
        other.quantity == quantity;
  }

  @override
  int get hashCode {
    return id.hashCode ^
    nameAr.hashCode ^
    price.hashCode ^
    quantity.hashCode;
  }

  // ================================================
  // 📋 CONVERSION EN MAP COMPLET (pour debug)
  // ================================================

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'nameEn': nameEn,
      'nameAr': nameAr,
      'descriptionEn': descriptionEn,
      'descriptionAr': descriptionAr,
      'price': price,
      'quantity': quantity,
      'unit': unit,
      'images': images,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}

// ================================================
// 🛠️ HELPER CLASS POUR LES IMAGES
// ================================================

class ProductImageHelper {
  /// Vérifier si une URL d'image est valide
  static bool isValidImageUrl(String url) {
    return url.isNotEmpty &&
        (url.startsWith('http://') ||
            url.startsWith('https://') ||
            url.startsWith('uploads/'));
  }

  /// Extraire le nom du fichier depuis l'URL
  static String? getFilenameFromUrl(String url) {
    try {
      final uri = Uri.parse(url);
      final segments = uri.pathSegments;
      return segments.isNotEmpty ? segments.last : null;
    } catch (e) {
      return null;
    }
  }

  /// Obtenir l'extension du fichier
  static String? getFileExtension(String filename) {
    final parts = filename.split('.');
    return parts.length > 1 ? parts.last.toLowerCase() : null;
  }

  /// Vérifier si c'est une image valide
  static bool isValidImageExtension(String filename) {
    final validExtensions = ['jpg', 'jpeg', 'png', 'webp', 'gif'];
    final extension = getFileExtension(filename);
    return extension != null && validExtensions.contains(extension);
  }

  /// Obtenir le type MIME depuis l'extension
  static String? getMimeType(String filename) {
    final extension = getFileExtension(filename);

    switch (extension) {
      case 'jpg':
      case 'jpeg':
        return 'image/jpeg';
      case 'png':
        return 'image/png';
      case 'webp':
        return 'image/webp';
      case 'gif':
        return 'image/gif';
      default:
        return null;
    }
  }

  /// Formater la taille du fichier
  static String formatFileSize(int bytes) {
    if (bytes < 1024) {
      return '$bytes B';
    } else if (bytes < 1024 * 1024) {
      return '${(bytes / 1024).toStringAsFixed(2)} KB';
    } else {
      return '${(bytes / (1024 * 1024)).toStringAsFixed(2)} MB';
    }
  }
}

// ================================================
// 📊 HELPER CLASS POUR FILTRES ET TRI
// ================================================

class ProductFilters {
  /// Filtrer les produits en stock
  static List<ProductModel> filterInStock(List<ProductModel> products) {
    return products.where((p) => p.isInStock()).toList();
  }

  /// Filtrer les produits en rupture
  static List<ProductModel> filterOutOfStock(List<ProductModel> products) {
    return products.where((p) => p.isOutOfStock()).toList();
  }

  /// Filtrer les produits en stock faible
  static List<ProductModel> filterLowStock(List<ProductModel> products, {int threshold = 10}) {
    return products.where((p) => p.isLowStock(threshold: threshold)).toList();
  }

  /// Filtrer par prix min/max
  static List<ProductModel> filterByPrice(
      List<ProductModel> products,
      double minPrice,
      double maxPrice
      ) {
    return products.where((p) =>
    p.price >= minPrice && p.price <= maxPrice
    ).toList();
  }

  /// Trier par prix (croissant)
  static List<ProductModel> sortByPriceAsc(List<ProductModel> products) {
    final sorted = List<ProductModel>.from(products);
    sorted.sort((a, b) => a.price.compareTo(b.price));
    return sorted;
  }

  /// Trier par prix (décroissant)
  static List<ProductModel> sortByPriceDesc(List<ProductModel> products) {
    final sorted = List<ProductModel>.from(products);
    sorted.sort((a, b) => b.price.compareTo(a.price));
    return sorted;
  }

  /// Trier par quantité
  static List<ProductModel> sortByQuantity(List<ProductModel> products) {
    final sorted = List<ProductModel>.from(products);
    sorted.sort((a, b) => b.quantity.compareTo(a.quantity));
    return sorted;
  }

  /// Trier par date (plus récent d'abord)
  static List<ProductModel> sortByDateDesc(List<ProductModel> products) {
    final sorted = List<ProductModel>.from(products);
    sorted.sort((a, b) => b.createdAt.compareTo(a.createdAt));
    return sorted;
  }

  /// Trier par nom (A-Z)
  static List<ProductModel> sortByNameAsc(List<ProductModel> products, bool isArabic) {
    final sorted = List<ProductModel>.from(products);
    sorted.sort((a, b) =>
        a.getName(isArabic).compareTo(b.getName(isArabic))
    );
    return sorted;
  }
}