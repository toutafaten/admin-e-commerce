import 'package:shared_preferences/shared_preferences.dart';
import 'dart:convert';
import 'package:http/http.dart' as http;
import 'package:flutter/foundation.dart';
import 'dart:typed_data';
import 'package:flutter_image_compress/flutter_image_compress.dart';
import 'dart:io';

class ApiService {
  // ⬇️⬇️⬇️ MODIFIEZ CETTE URL
  static const String baseUrl = 'https://tamer.icu/admin_api';
  static const String uploadUrl = 'https://tamer.icu/admin_api/auth/upload_image.php';
  static const Duration timeoutDuration = Duration(seconds: 30);

  // ===========================================================================
  // 🔥 MÉTHODE GÉNÉRIQUE POUR TOUTES LES REQUÊTES
  // ===========================================================================

  static Future<Map<String, dynamic>> _request(
      String endpoint, {
        String method = "GET",
        Map<String, dynamic>? body,
        Map<String, String>? extraHeaders,
      }) async {
    final url = Uri.parse('$baseUrl/$endpoint');

    // 🔐 Envoyer le token admin (nécessaire pour déclencher les notifications push)
    final prefs = await SharedPreferences.getInstance();
    final adminToken = prefs.getString('admin_token');

    final headers = {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
      if (adminToken != null && adminToken.isNotEmpty)
        'Authorization': 'Bearer $adminToken',
      if (extraHeaders != null) ...extraHeaders,
    };

    http.Response response;

    try {
      if (kDebugMode) {
        print("\n🔵 ===== API CALL =====");
        print("➡ URL: $url");
        print("➡ Method: $method");
        print("➡ Headers: $headers");
        if (body != null) print("➡ Body: $body");
      }

      switch (method) {
        case "POST":
          response = await http
              .post(url, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(timeoutDuration);
          break;

        case "PUT":
          response = await http
              .put(url, headers: headers, body: jsonEncode(body ?? {}))
              .timeout(timeoutDuration);
          break;

        case "DELETE":
          response = await http
              .delete(url, headers: headers)
              .timeout(timeoutDuration);
          break;

        default:
          response = await http.get(url, headers: headers).timeout(timeoutDuration);
      }

      if (kDebugMode) {
        print("📡 Status: ${response.statusCode}");
        print("📦 Body: ${response.body}");
      }

      if (response.body.isEmpty) {
        return {'success': false, 'message': "Réponse vide du serveur"};
      }

      if (response.body.trim().startsWith("<")) {
        return {
          'success': false,
          'message': "Erreur HTML serveur (PHP crash ?)",
        };
      }

      final data = jsonDecode(response.body);

      return {
        'success': data['success'] ?? false,
        'data': data['data'],
        'message': data['message'] ?? "",
      };
    } catch (e) {
      if (kDebugMode) print("💥 API Exception: $e");
      return {
        'success': false,
        'message': "Erreur réseau: $e",
      };
    }
  }

  // ===========================================================================
  // 📸 COMPRESSION D'IMAGE FLUTTER (AVANT UPLOAD)
  // ===========================================================================

  static Future<Uint8List?> compressImage(
      Uint8List imageBytes, {
        int quality = 70,
        int minWidth = 800,
        int minHeight = 800,
      }) async {
    try {
      if (kDebugMode) {
        print("\n🔄 ===== COMPRESSING IMAGE =====");
        print("➡ Original size: ${(imageBytes.length / 1024).toStringAsFixed(2)} KB");
      }

      // Compresser l'image
      final compressedBytes = await FlutterImageCompress.compressWithList(
        imageBytes,
        quality: quality,
        minWidth: minWidth,
        minHeight: minHeight,
        format: CompressFormat.jpeg, // Toujours convertir en JPEG
      );

      if (kDebugMode) {
        print("✅ Compressed size: ${(compressedBytes.length / 1024).toStringAsFixed(2)} KB");
        final reduction = ((imageBytes.length - compressedBytes.length) / imageBytes.length) * 100;
        print("📊 Reduction: ${reduction.toStringAsFixed(1)}%");
      }

      return compressedBytes;
    } catch (e) {
      if (kDebugMode) print("❌ Compression error: $e");
      return null;
    }
  }

  // Alternative: Compresser depuis un fichier
  static Future<Uint8List?> compressImageFile(
      String filePath, {
        int quality = 70,
        int minWidth = 800,
        int minHeight = 800,
      }) async {
    try {
      if (kDebugMode) {
        print("\n🔄 ===== COMPRESSING IMAGE FILE =====");
        print("➡ File: $filePath");
      }

      final file = File(filePath);
      final fileSize = await file.length();

      if (kDebugMode) {
        print("➡ Original size: ${(fileSize / 1024).toStringAsFixed(2)} KB");
      }

      // Compresser le fichier
      final compressedBytes = await FlutterImageCompress.compressWithFile(
        filePath,
        quality: quality,
        minWidth: minWidth,
        minHeight: minHeight,
        format: CompressFormat.jpeg,
      );

      if (compressedBytes == null) {
        if (kDebugMode) print("❌ Compression returned null");
        return null;
      }

      if (kDebugMode) {
        print("✅ Compressed size: ${(compressedBytes.length / 1024).toStringAsFixed(2)} KB");
        final reduction = ((fileSize - compressedBytes.length) / fileSize) * 100;
        print("📊 Reduction: ${reduction.toStringAsFixed(1)}%");
      }

      return compressedBytes;
    } catch (e) {
      if (kDebugMode) print("❌ Compression error: $e");
      return null;
    }
  }

  // ===========================================================================
  // 📤 UPLOAD D'IMAGE (AVEC COMPRESSION AUTOMATIQUE)
  // ===========================================================================

  static Future<Map<String, dynamic>> uploadImage(
      Uint8List imageBytes,
      String filename, {
        bool autoCompress = true,
        int quality = 70,
      }) async {
    try {
      if (kDebugMode) {
        print("\n📤 ===== UPLOAD IMAGE =====");
        print("➡ URL: $uploadUrl");
        print("➡ Filename: $filename");
        print("➡ Original size: ${(imageBytes.length / 1024).toStringAsFixed(2)} KB");
        print("➡ Auto compress: $autoCompress");
      }

      Uint8List bytesToUpload = imageBytes;

      // Compression automatique avant upload si activée
      if (autoCompress) {
        final compressed = await compressImage(imageBytes, quality: quality);
        if (compressed != null) {
          bytesToUpload = compressed;
          if (kDebugMode) {
            print("✅ Using compressed version for upload");
          }
        } else {
          if (kDebugMode) {
            print("⚠️ Compression failed, uploading original");
          }
        }
      }

      // Vérifier la taille finale
      double finalSizeKB = bytesToUpload.length / 1024;
      if (kDebugMode) {
        print("➡ Upload size: ${finalSizeKB.toStringAsFixed(2)} KB");
      }

      // Limite de 5MB après compression
      if (finalSizeKB > 5000) {
        return {
          'success': false,
          'message': 'Image trop grande après compression (${finalSizeKB.toStringAsFixed(0)} KB). Max: 5 MB',
        };
      }

      var request = http.MultipartRequest('POST', Uri.parse(uploadUrl));

      // Ajouter le fichier image
      request.files.add(
        http.MultipartFile.fromBytes(
          'image',
          bytesToUpload,
          filename: filename,
        ),
      );

      // Envoyer la requête
      var streamedResponse = await request.send().timeout(timeoutDuration);
      var response = await http.Response.fromStream(streamedResponse);

      if (kDebugMode) {
        print("📡 Upload Status: ${response.statusCode}");
        print("📦 Upload Body: ${response.body}");
      }

      if (response.statusCode == 200) {
        final decodedResponse = json.decode(response.body);

        if (decodedResponse['success']) {
          if (kDebugMode) {
            print("✅ Image uploaded: ${decodedResponse['data']['url']}");
          }
        } else {
          if (kDebugMode) {
            print("❌ Upload failed: ${decodedResponse['message']}");
          }
        }

        return decodedResponse;
      } else {
        if (kDebugMode) {
          print("❌ Upload failed with status: ${response.statusCode}");
        }
        return {
          'success': false,
          'message': 'Upload failed: ${response.statusCode}'
        };
      }
    } catch (e) {
      if (kDebugMode) print("❌ Upload error: $e");
      return {
        'success': false,
        'message': 'Upload error: $e'
      };
    }
  }

  // ===========================================================================
  // 🖼️ CONSTRUIRE URL COMPLÈTE POUR IMAGE
  // ===========================================================================

  static String getImageUrl(String relativePath) {
    if (relativePath.isEmpty) return '';

    // Si c'est déjà une URL complète
    if (relativePath.startsWith('http://') || relativePath.startsWith('https://')) {
      return relativePath;
    }

    // Construire l'URL complète
    String serverUrl = baseUrl.split('/admin_api')[0];
    String fullUrl = '$serverUrl/admin_api/$relativePath';

    return fullUrl;
  }

  // ===========================================================================
  // ✅ VÉRIFIER SI URL VALIDE
  // ===========================================================================

  static bool isValidImageUrl(String url) {
    return url.isNotEmpty &&
        (url.startsWith('http://') ||
            url.startsWith('https://') ||
            url.startsWith('uploads/'));
  }

  // ===========================================================================
  // 🔍 TESTER CONNEXION SERVEUR
  // ===========================================================================

  static Future<bool> testConnection() async {
    try {
      if (kDebugMode) print('🔄 Testing server connection...');

      final response = await http.get(
        Uri.parse('$baseUrl/auth/products.php?page=0&limit=1'),
      ).timeout(Duration(seconds: 10));

      if (response.statusCode == 200) {
        if (kDebugMode) print('✅ Server connection OK');
        return true;
      } else {
        if (kDebugMode) print('❌ Server returned: ${response.statusCode}');
        return false;
      }
    } catch (e) {
      if (kDebugMode) print('❌ Connection test failed: $e');
      return false;
    }
  }

  // ===========================================================================
  // 🔐 AUTHENTIFICATION
  // ===========================================================================

  static Future<Map<String, dynamic>> login(String email, String password) {
    return _request(
      "auth/login.php",
      method: "POST",
      body: {
        "email": email.trim(),
        "password": password,
      },
    );
  }

  static Future<bool> verifyToken(String token) async {
    final result = await _request(
      "auth/verify.php",
      method: "POST",
      extraHeaders: {"Authorization": "Bearer $token"},
      body: {"token": token},
    );
    return result['success'] == true;
  }

  static Future<Map<String, dynamic>> logout(String token) {
    return _request(
      "auth/logout.php",
      method: "POST",
      extraHeaders: {"Authorization": "Bearer $token"},
      body: {"token": token},
    );
  }

  // ===========================================================================
  // 🛍 PRODUCTS API (AVEC PAGINATION)
  // ===========================================================================

  static Future<Map<String, dynamic>> getProducts({
    int page = 0,
    int limit = 20,
  }) {
    return _request("auth/products.php?page=$page&limit=$limit");
  }

  static getProduct(String id) => _request("auth/products.php?id=$id");

  static createProduct(Map<String, dynamic> data) =>
      _request("auth/products.php", method: "POST", body: data);

  static updateProduct(String id, Map<String, dynamic> data) =>
      _request("auth/products.php?id=$id", method: "PUT", body: data);

  static deleteProduct(String id) =>
      _request("auth/products.php?id=$id", method: "DELETE");

  // ===========================================================================
  // 👤 USERS
  // ===========================================================================

  static getUsers() => _request("auth/users.php");
  static getUser(String id) => _request("auth/users.php?id=$id");
  static createUser(Map<String, dynamic> data) =>
      _request("auth/users.php", method: "POST", body: data);
  static updateUser(String id, Map<String, dynamic> data) =>
      _request("auth/users.php?id=$id", method: "PUT", body: data);
  static deleteUser(String id) =>
      _request("auth/users.php?id=$id", method: "DELETE");

  // ===========================================================================
  // 📦 ORDERS
  // ===========================================================================

  // Dans votre fichier api_service.dart, ajoutez/modifiez ces méthodes:

// ===========================================================================
// 📦 ORDERS API (AVEC PAGINATION)
// ===========================================================================

  static Future<Map<String, dynamic>> getOrders({
    int page = 0,
    int limit = 10,
  }) {
    return _request("auth/orders.php?page=$page&limit=$limit");
  }

  static getOrder(String id) => _request("auth/orders.php?id=$id");

  static createOrder(Map<String, dynamic> data) =>
      _request("auth/orders.php", method: "POST", body: data);

  static updateOrder(String id, Map<String, dynamic> data) =>
      _request("auth/orders.php?id=$id", method: "PUT", body: data);

// ❌ ANNULER UNE COMMANDE ET RESTAURER LE STOCK
  static cancelOrder(String id) =>
      _request("auth/orders.php?id=$id&action=cancel", method: "PUT");

  static deleteOrder(String id) =>
      _request("auth/orders.php?id=$id", method: "DELETE");

  // ===========================================================================
  // 💬 MESSAGES
  // ===========================================================================

  static getMessages() => _request("auth/messages.php");
  static getMessage(String id) => _request("auth/messages.php?id=$id");
  static createMessage(Map<String, dynamic> data) =>
      _request("auth/messages.php", method: "POST", body: data);
  static updateMessage(String id, Map<String, dynamic> data) =>
      _request("auth/messages.php?id=$id", method: "PUT", body: data);
  static deleteMessage(String id) =>
      _request("auth/messages.php?id=$id", method: "DELETE");

  static markMessageAsRead(String id) =>
      _request("auth/messages.php?id=$id&action=mark_read", method: "PUT");

  static markMessageAsUnread(String id) =>
      _request("auth/messages.php?id=$id&action=mark_unread", method: "PUT");

  static markAllMessagesAsRead() =>
      _request("auth/messages.php?action=mark_all_read", method: "PUT");

  static toggleMessageStatus(String id) =>
      _request("auth/messages.php?id=$id&action=toggle_status", method: "PUT");

  static getMessageStats() =>
      _request("auth/messages.php?action=stats");

  static getUnreadMessages() =>
      _request("auth/messages.php?action=unread");

  static getActiveMessages() =>
      _request("auth/messages.php?action=active");

  // ===========================================================================
  // 🔔 NOTIFICATIONS
  // ===========================================================================

  static getNotifications() => _request("auth/notifications.php");
  static getNotificationCounts() =>
      _request("auth/notifications.php?counts=true");

  static createNotification(Map<String, dynamic> data) =>
      _request("auth/notifications.php", method: "POST", body: data);

  static markNotificationAsRead(int id) =>
      _request("auth/notifications.php?id=$id", method: "PUT");

  static markAllNotificationsAsRead() =>
      _request("auth/notifications.php?action=mark_all_read", method: "PUT");

  static deleteNotification(int id) =>
      _request("auth/notifications.php?id=$id", method: "DELETE");

  // ===========================================================================
  // 📊 STATISTIQUES
  // ===========================================================================

  static Future<Map<String, dynamic>> getProductStats() async {
    final result = await getProducts(page: 0, limit: 1);
    if (result['success']) {
      return {
        'success': true,
        'data': {
          'total': result['data']['pagination']['total'] ?? 0,
          'loaded': result['data']['products']?.length ?? 0,
        }
      };
    }
    return result;
  }

  // ===========================================================================
  // 🔧 HELPER FUNCTIONS
  // ===========================================================================

  static String getServerUrl() {
    return baseUrl.split('/admin_api')[0];
  }

  static String getApiVersion() {
    return '3.0.0'; // Version avec compression + pagination + CachedNetworkImage
  }

  static Map<String, String> getDefaultHeaders() {
    return {
      'Content-Type': 'application/json',
      'Accept': 'application/json',
    };
  }
}