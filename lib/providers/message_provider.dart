import 'package:flutter/material.dart';
import '../models/message_model.dart';
import '../services/api_service.dart';

class MessageProvider with ChangeNotifier {
  List<MessageModel> _messages = [];
  bool _isLoading = false;
  String? _error;

  List<MessageModel> get messages => _messages;
  bool get isLoading => _isLoading;
  String? get error => _error;

  // Récupérer tous les messages
  Future<void> fetchMessages() async {
    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('🔄 Fetching messages from MySQL...');

      final response = await ApiService.getMessages();

      if (response['success']) {
        final List<dynamic> messagesData = response['data'] ?? [];

        _messages = messagesData.map((messageJson) {
          return MessageModel.fromJson(messageJson);
        }).toList();

        debugPrint('✅ Fetched ${_messages.length} messages');
        _error = null;
      } else {
        _error = response['message'] ?? 'Erreur lors de la récupération des messages';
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

  // Ajouter un nouveau message
  Future<bool> addMessage(MessageModel message) async {
    try {
      debugPrint('📝 Adding message: ${message.title}');

      final response = await ApiService.createMessage(message.toJson());

      if (response['success']) {
        await fetchMessages(); // Recharger la liste
        debugPrint('✅ Message added successfully');
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to add message: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de l\'ajout: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // Marquer un message comme lu
  Future<bool> markAsRead(String messageId) async {
    try {
      if (messageId.isEmpty) return false;

      debugPrint('📖 Marking message as read: $messageId');

      final response = await ApiService.markMessageAsRead(messageId);

      if (response['success']) {
        final messageIndex = _messages.indexWhere((msg) => msg.id == messageId);
        if (messageIndex != -1) {
          _messages[messageIndex] = _messages[messageIndex].copyWith(isRead: true);
          notifyListeners();
        }
        debugPrint('✅ Message marked as read');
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

  // Marquer un message comme non lu
  Future<bool> markAsUnread(String messageId) async {
    try {
      if (messageId.isEmpty) return false;

      debugPrint('📭 Marking message as unread: $messageId');

      final response = await ApiService.markMessageAsUnread(messageId);

      if (response['success']) {
        final messageIndex = _messages.indexWhere((msg) => msg.id == messageId);
        if (messageIndex != -1) {
          _messages[messageIndex] = _messages[messageIndex].copyWith(isRead: false);
          notifyListeners();
        }
        debugPrint('✅ Message marked as unread');
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to mark as unread: $_error');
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

  // Marquer tous les messages comme lus
  Future<bool> markAllAsRead() async {
    try {
      debugPrint('📚 Marking all messages as read...');

      final response = await ApiService.markAllMessagesAsRead();

      if (response['success']) {
        _messages = _messages.map((msg) => msg.copyWith(isRead: true)).toList();
        notifyListeners();
        debugPrint('✅ All messages marked as read');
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

  // Supprimer un message
  Future<bool> deleteMessage(String messageId) async {
    try {
      debugPrint('🗑️ Deleting message: $messageId');

      final response = await ApiService.deleteMessage(messageId);

      if (response['success']) {
        _messages.removeWhere((message) => message.id == messageId);
        debugPrint('✅ Message deleted successfully');
        notifyListeners();
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to delete message: $_error');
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

  // Mettre à jour un message
  Future<bool> updateMessage(MessageModel updatedMessage) async {
    try {
      debugPrint('📝 Updating message: ${updatedMessage.id}');

      final response = await ApiService.updateMessage(updatedMessage.id, updatedMessage.toJson());

      if (response['success']) {
        final index = _messages.indexWhere((msg) => msg.id == updatedMessage.id);
        if (index != -1) {
          _messages[index] = updatedMessage;
        }
        debugPrint('✅ Message updated successfully');
        notifyListeners();
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to update message: $_error');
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

  // Activer/Désactiver un message
  Future<bool> toggleMessageStatus(String messageId) async {
    try {
      debugPrint('🔄 Toggling message status: $messageId');

      final response = await ApiService.toggleMessageStatus(messageId);

      if (response['success']) {
        final messageIndex = _messages.indexWhere((msg) => msg.id == messageId);
        if (messageIndex != -1) {
          final message = _messages[messageIndex];
          _messages[messageIndex] = message.copyWith(isActive: !message.isActive);
          notifyListeners();
        }
        debugPrint('✅ Message status toggled');
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to toggle status: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors du changement de statut: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // Filtrer les messages par type
  List<MessageModel> getMessagesByType(MessageType type) {
    return _messages.where((message) => message.type == type).toList();
  }

  // Filtrer les messages actifs
  List<MessageModel> getActiveMessages() {
    return _messages.where((message) => message.isActive).toList();
  }

  // Filtrer les messages non lus
  List<MessageModel> getUnreadMessages() {
    return _messages.where((message) => !message.isRead).toList();
  }

  // Filtrer les messages lus
  List<MessageModel> getReadMessages() {
    return _messages.where((message) => message.isRead).toList();
  }

  // Statistiques des messages
  Map<String, int> getMessageStats() {
    return {
      'total': _messages.length,
      'active': _messages.where((m) => m.isActive).length,
      'inactive': _messages.where((m) => !m.isActive).length,
      'read': _messages.where((m) => m.isRead).length,
      'unread': _messages.where((m) => !m.isRead).length,
      'high_priority': _messages.where((m) =>
      m.priority == MessagePriority.high || m.priority == MessagePriority.urgent
      ).length,
    };
  }

  // Obtenir le nombre de messages non lus
  int get unreadCount => _messages.where((m) => !m.isRead).length;

  void clearError() {
    _error = null;
    notifyListeners();
  }
}