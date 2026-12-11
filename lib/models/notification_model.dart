import 'dart:convert';

enum NotificationType {
  newOrder,    // 'new_order' dans MySQL
  newUser,     // 'new_user' dans MySQL
  newMessage,  // 'new_message' dans MySQL
  lowStock,    // Optionnel
  system,      // Optionnel
}

class NotificationModel {
  final String id;
  final String title;        // ✅ String simple pour title
  final String message;      // ✅ String simple pour message
  final NotificationType type;
  final DateTime timestamp;
  final bool isRead;
  final String? relatedId;   // ✅ Ajout pour l'API MySQL
  final DateTime? readAt;    // ✅ Ajout pour l'API MySQL

  NotificationModel({
    required this.id,
    required this.title,
    required this.message,
    required this.type,
    required this.timestamp,
    this.isRead = false,
    this.relatedId,
    this.readAt,
  });

  NotificationModel copyWith({
    String? id,
    String? title,
    String? message,
    NotificationType? type,
    DateTime? timestamp,
    bool? isRead,
    String? relatedId,
    DateTime? readAt,
  }) {
    return NotificationModel(
      id: id ?? this.id,
      title: title ?? this.title,
      message: message ?? this.message,
      type: type ?? this.type,
      timestamp: timestamp ?? this.timestamp,
      isRead: isRead ?? this.isRead,
      relatedId: relatedId ?? this.relatedId,
      readAt: readAt ?? this.readAt,
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'type': _typeToString(type),
      'title': title,
      'message': message,
      'relatedId': relatedId,
    };
  }

  factory NotificationModel.fromJson(Map<String, dynamic> json) {
    try {
      // Parser le type depuis MySQL
      NotificationType notifType = _stringToType(json['type'] ?? 'system');

      // Parser createdAt (MySQL datetime)
      DateTime parsedTimestamp = DateTime.now();
      if (json['createdAt'] != null) {
        try {
          parsedTimestamp = DateTime.parse(json['createdAt']);
        } catch (e) {
          print('Error parsing createdAt: $e');
        }
      }

      // Parser readAt si présent
      DateTime? parsedReadAt;
      if (json['readAt'] != null) {
        try {
          parsedReadAt = DateTime.parse(json['readAt']);
        } catch (e) {
          print('Error parsing readAt: $e');
        }
      }

      return NotificationModel(
        id: json['id']?.toString() ?? '',
        title: json['title'] ?? 'Notification',
        message: json['message'] ?? '',
        type: notifType,
        timestamp: parsedTimestamp,
        isRead: json['isRead'] == 1 || json['isRead'] == true,
        relatedId: json['relatedId'],
        readAt: parsedReadAt,
      );
    } catch (e) {
      print('Erreur parsing NotificationModel: $e');
      // Retourner une notification par défaut en cas d'erreur
      return NotificationModel(
        id: DateTime.now().millisecondsSinceEpoch.toString(),
        title: 'Notification',
        message: 'Error loading notification',
        type: NotificationType.system,
        timestamp: DateTime.now(),
        isRead: true,
      );
    }
  }

  // Convertir le type enum vers string MySQL
  static String _typeToString(NotificationType type) {
    switch (type) {
      case NotificationType.newOrder:
        return 'new_order';
      case NotificationType.newUser:
        return 'new_user';
      case NotificationType.newMessage:
        return 'new_message';
      case NotificationType.lowStock:
        return 'low_stock';
      case NotificationType.system:
        return 'system';
    }
  }

  // Convertir string MySQL vers type enum
  static NotificationType _stringToType(String typeString) {
    switch (typeString) {
      case 'new_order':
        return NotificationType.newOrder;
      case 'new_user':
        return NotificationType.newUser;
      case 'new_message':
        return NotificationType.newMessage;
      case 'low_stock':
        return NotificationType.lowStock;
      case 'system':
        return NotificationType.system;
      default:
        return NotificationType.system;
    }
  }

  // Méthodes utilitaires pour obtenir le titre et message dans la langue appropriée
  String getTitle(String language) {
    // Pour l'instant, on retourne le titre tel quel
    // Plus tard, on pourra ajouter la traduction
    return title;
  }

  String getMessage(String language) {
    // Pour l'instant, on retourne le message tel quel
    // Plus tard, on pourra ajouter la traduction
    return message;
  }

  // Obtenir l'icône appropriée selon le type
  String get iconName {
    switch (type) {
      case NotificationType.newOrder:
        return 'shopping_cart';
      case NotificationType.newUser:
        return 'person_add';
      case NotificationType.newMessage:
        return 'message';
      case NotificationType.lowStock:
        return 'warning';
      case NotificationType.system:
        return 'info';
    }
  }

  // Obtenir la couleur appropriée selon le type
  String get colorHex {
    switch (type) {
      case NotificationType.newOrder:
        return '#4CAF50'; // Vert
      case NotificationType.newUser:
        return '#2196F3'; // Bleu
      case NotificationType.newMessage:
        return '#FF9800'; // Orange
      case NotificationType.lowStock:
        return '#FF5722'; // Rouge-orange
      case NotificationType.system:
        return '#607D8B'; // Bleu gris
    }
  }

  // Vérifier si la notification est récente (moins de 24h)
  bool get isRecent {
    final now = DateTime.now();
    final difference = now.difference(timestamp);
    return difference.inHours < 24;
  }

  // Obtenir une description courte pour les logs
  String get shortDescription {
    return '$title (${type.toString().split('.').last})';
  }

  @override
  String toString() {
    return 'NotificationModel(id: $id, type: $type, timestamp: $timestamp, isRead: $isRead)';
  }

  @override
  bool operator ==(Object other) {
    if (identical(this, other)) return true;
    return other is NotificationModel && other.id == id;
  }

  @override
  int get hashCode => id.hashCode;
}