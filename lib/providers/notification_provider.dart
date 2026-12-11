import 'package:flutter/material.dart';
import '../models/notification_model.dart';
import '../services/api_service.dart';

class NotificationProvider with ChangeNotifier {
  List<NotificationModel> _notifications = [];
  bool _isLoading = false;
  String? _error;

  List<NotificationModel> get notifications => _notifications;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Nombre total de notifications
  int get totalNotifications => _notifications.length;

  // Nombre de notifications non lues
  int get unreadCount => _notifications.where((n) => !n.isRead).length;

  // Récupérer toutes les notifications
  Future<void> fetchNotifications() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('🔄 Fetching notifications from MySQL...');

      final response = await ApiService.getNotifications();

      if (response['success']) {
        final List<dynamic> notificationsData = response['data'] ?? [];

        _notifications = notificationsData.map((notificationJson) {
          return NotificationModel.fromJson(notificationJson);
        }).toList();

        debugPrint('✅ Fetched ${_notifications.length} notifications');
        _error = null;
      } else {
        _error = response['message'] ?? 'Erreur lors de la récupération des notifications';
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

  // Récupérer les compteurs de notifications non lues
  Future<Map<String, int>> getNotificationCounts() async {
    try {
      debugPrint('🔄 Fetching notification counts...');

      final response = await ApiService.getNotificationCounts();

      if (response['success']) {
        final data = response['data'];
        return {
          'new_order': data['new_order'] ?? 0,
          'new_user': data['new_user'] ?? 0,
          'new_message': data['new_message'] ?? 0,
          'low_stock': data['low_stock'] ?? 0,
          'system': data['system'] ?? 0,
          'total': data['total'] ?? 0,
        };
      } else {
        debugPrint('❌ Error fetching counts: ${response['message']}');
        return {
          'new_order': 0,
          'new_user': 0,
          'new_message': 0,
          'low_stock': 0,
          'system': 0,
          'total': 0,
        };
      }
    } catch (e) {
      debugPrint('❌ Exception fetching counts: $e');
      return {
        'new_order': 0,
        'new_user': 0,
        'new_message': 0,
        'low_stock': 0,
        'system': 0,
        'total': 0,
      };
    }
  }

  // Créer une nouvelle notification
  Future<bool> createNotification(NotificationModel notification) async {
    try {
      debugPrint('📝 Creating notification: ${notification.getTitle('en')}');

      final response = await ApiService.createNotification(notification.toJson());

      if (response['success']) {
        await fetchNotifications(); // Recharger la liste
        debugPrint('✅ Notification created successfully');
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to create notification: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de la création: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // Marquer une notification comme lue
  Future<bool> markNotificationAsRead(String notificationId) async {
    try {
      debugPrint('📖 Marking notification as read: $notificationId');

      // Convertir String en int si nécessaire
      int id = int.tryParse(notificationId) ?? 0;
      if (id == 0) {
        debugPrint('❌ Invalid notification ID');
        return false;
      }

      final response = await ApiService.markNotificationAsRead(id);

      if (response['success']) {
        // Mettre à jour localement
        final index = _notifications.indexWhere((n) => n.id == notificationId);
        if (index != -1) {
          _notifications[index] = _notifications[index].copyWith(isRead: true);
          notifyListeners();
        }
        debugPrint('✅ Notification marked as read');
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to mark as read: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors du marquage: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // Marquer toutes les notifications comme lues
  Future<bool> markAllNotificationsAsRead() async {
    try {
      debugPrint('📚 Marking all notifications as read...');

      final response = await ApiService.markAllNotificationsAsRead();

      if (response['success']) {
        // Mettre à jour localement
        _notifications = _notifications.map((n) => n.copyWith(isRead: true)).toList();
        notifyListeners();
        debugPrint('✅ All notifications marked as read');
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to mark all as read: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors du marquage: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // Supprimer une notification
  Future<bool> deleteNotification(String notificationId) async {
    try {
      debugPrint('🗑️ Deleting notification: $notificationId');

      // Convertir String en int si nécessaire
      int id = int.tryParse(notificationId) ?? 0;
      if (id == 0) {
        debugPrint('❌ Invalid notification ID');
        return false;
      }

      final response = await ApiService.deleteNotification(id);

      if (response['success']) {
        _notifications.removeWhere((n) => n.id == notificationId);
        debugPrint('✅ Notification deleted successfully');
        notifyListeners();
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to delete notification: $_error');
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

  // Filtrer par type
  List<NotificationModel> getNotificationsByType(NotificationType type) {
    return _notifications.where((n) => n.type == type).toList();
  }

  // Obtenir les notifications non lues
  List<NotificationModel> getUnreadNotifications() {
    return _notifications.where((n) => !n.isRead).toList();
  }

  // Obtenir les notifications lues
  List<NotificationModel> getReadNotifications() {
    return _notifications.where((n) => n.isRead).toList();
  }

  // Obtenir les notifications récentes (moins de 24h)
  List<NotificationModel> getRecentNotifications() {
    final now = DateTime.now();
    return _notifications.where((n) {
      final difference = now.difference(n.timestamp);
      return difference.inHours < 24;
    }).toList();
  }

  // Statistiques des notifications
  Map<String, int> getNotificationStats() {
    return {
      'total': _notifications.length,
      'unread': _notifications.where((n) => !n.isRead).length,
      'read': _notifications.where((n) => n.isRead).length,
      'new_order': _notifications.where((n) => n.type == NotificationType.newOrder).length,
      'new_user': _notifications.where((n) => n.type == NotificationType.newUser).length,
      'low_stock': _notifications.where((n) => n.type == NotificationType.lowStock).length,
      'system': _notifications.where((n) => n.type == NotificationType.system).length,
      'recent': getRecentNotifications().length,
    };
  }

  // Effacer l'erreur
  void clearError() {
    _error = null;
    notifyListeners();
  }

  // Effacer toutes les notifications (local seulement)
  void clearNotifications() {
    _notifications.clear();
    notifyListeners();
  }

  // Forcer le rechargement
  Future<void> refresh() async {
    await fetchNotifications();
  }
}