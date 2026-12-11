import 'package:flutter/foundation.dart';
import '../models/order_model.dart';
import '../services/api_service.dart';
import '../utils/app_localizations.dart';

class OrderProvider with ChangeNotifier {
  List<Order> _orders = [];
  bool _isLoading = false;
  bool _isLoadingMore = false;
  String? _error;
  int _totalOrders = 0;

  // 📊 PAGINATION
  int _currentPage = 0;
  int _pageSize = 10; // 10 commandes par page
  bool _hasMore = true;
  int _totalPages = 0;

  List<Order> get orders => _orders;
  bool get isLoading => _isLoading;
  bool get isLoadingMore => _isLoadingMore;
  String? get error => _error;
  int get totalOrders => _totalOrders;
  bool get hasMore => _hasMore;
  int get currentPage => _currentPage;
  int get totalPages => _totalPages;

  // 🔄 RÉCUPÉRER LA PREMIÈRE PAGE
  Future<void> fetchOrders({bool refresh = false}) async {
    if (refresh) {
      _currentPage = 0;
      _orders.clear();
      _hasMore = true;
    }

    _isLoading = true;
    _error = null;
    notifyListeners();

    try {
      debugPrint('🔄 Fetching orders page $_currentPage (size: $_pageSize)...');

      final response = await ApiService.getOrders(
        page: _currentPage,
        limit: _pageSize,
      );

      if (response['success']) {
        final data = response['data'];
        final List<dynamic> ordersData = data['orders'] ?? [];
        final pagination = data['pagination'];

        List<Order> fetchedOrders = [];

        for (var orderData in ordersData) {
          try {
            // Parser les produits (SANS IMAGE)
            List<OrderProduct> products = [];
            if (orderData['products'] != null) {
              for (var productJson in orderData['products']) {
                products.add(OrderProduct(
                  productId: productJson['productId'] ?? '',
                  nameEn: productJson['nameEn'] ?? 'Unknown Product',
                  nameAr: productJson['nameAr'] ?? 'منتج غير معروف',
                  price: (productJson['price'] as num).toDouble(),
                  quantity: productJson['quantity'] as int,
                  unit: (productJson['unit'] as num).toDouble(),
                  totalPrice: (productJson['totalPrice'] as num).toDouble(),
                ));
              }
            }

            // Créer la commande
            final order = Order(
              id: orderData['id'],
              userId: orderData['userId'],
              customerName: orderData['customerName'] ?? 'Inconnu',
              phone: orderData['phone'] ?? '',
              address: orderData['address'] ?? '',
              email: orderData['email'] ?? '',
              products: products,
              totalPrice: (orderData['totalPrice'] as num).toDouble(),
              status: orderData['status'] ?? 'pending',
              createdAt: DateTime.parse(orderData['createdAt']),
              updatedAt: orderData['updatedAt'] != null
                  ? DateTime.parse(orderData['updatedAt'])
                  : null,
              notes: orderData['notes'],
              latitude: orderData['latitude'] != null
                  ? double.tryParse(orderData['latitude'].toString())
                  : null,
              longitude: orderData['longitude'] != null
                  ? double.tryParse(orderData['longitude'].toString())
                  : null,
              userFirstName: orderData['userFirstName'],
              userLastName: orderData['userLastName'],
              userPhone: orderData['userPhone'],
              userWilaya: orderData['userWilaya'],
            );

            fetchedOrders.add(order);
          } catch (e) {
            debugPrint('❌ Error parsing order: $e');
          }
        }

        if (refresh) {
          _orders = fetchedOrders;
        } else {
          _orders.addAll(fetchedOrders);
        }

        _totalOrders = pagination['total'] ?? 0;
        _totalPages = pagination['totalPages'] ?? 0;
        _hasMore = pagination['hasMore'] ?? false;
        _currentPage = pagination['page'] ?? 0;

        debugPrint('✅ Fetched ${fetchedOrders.length} orders (Total: $_totalOrders, Page: $_currentPage/$_totalPages, HasMore: $_hasMore)');
        _error = null;
      } else {
        _error = response['message'] ?? 'Erreur lors de la récupération des commandes';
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

  // 📄 CHARGER LA PAGE SUIVANTE (LAZY LOADING)
  Future<void> loadMoreOrders() async {
    if (_isLoadingMore || !_hasMore) {
      debugPrint('⏸️ Skip loading: isLoadingMore=$_isLoadingMore, hasMore=$_hasMore');
      return;
    }

    _isLoadingMore = true;
    notifyListeners();

    try {
      _currentPage++;
      debugPrint('📄 Loading more orders (page $_currentPage)...');

      final response = await ApiService.getOrders(
        page: _currentPage,
        limit: _pageSize,
      );

      if (response['success']) {
        final data = response['data'];
        final List<dynamic> ordersData = data['orders'] ?? [];
        final pagination = data['pagination'];

        List<Order> newOrders = [];

        for (var orderData in ordersData) {
          try {
            List<OrderProduct> products = [];
            if (orderData['products'] != null) {
              for (var productJson in orderData['products']) {
                products.add(OrderProduct(
                  productId: productJson['productId'] ?? '',
                  nameEn: productJson['nameEn'] ?? 'Unknown Product',
                  nameAr: productJson['nameAr'] ?? 'منتج غير معروف',
                  price: (productJson['price'] as num).toDouble(),
                  quantity: productJson['quantity'] as int,
                  unit: (productJson['unit'] as num).toDouble(),
                  totalPrice: (productJson['totalPrice'] as num).toDouble(),
                ));
              }
            }

            final order = Order(
              id: orderData['id'],
              userId: orderData['userId'],
              customerName: orderData['customerName'] ?? 'Inconnu',
              phone: orderData['phone'] ?? '',
              address: orderData['address'] ?? '',
              email: orderData['email'] ?? '',
              products: products,
              totalPrice: (orderData['totalPrice'] as num).toDouble(),
              status: orderData['status'] ?? 'pending',
              createdAt: DateTime.parse(orderData['createdAt']),
              updatedAt: orderData['updatedAt'] != null
                  ? DateTime.parse(orderData['updatedAt'])
                  : null,
              notes: orderData['notes'],
              latitude: orderData['latitude'] != null
                  ? double.tryParse(orderData['latitude'].toString())
                  : null,
              longitude: orderData['longitude'] != null
                  ? double.tryParse(orderData['longitude'].toString())
                  : null,
              userFirstName: orderData['userFirstName'],
              userLastName: orderData['userLastName'],
              userPhone: orderData['userPhone'],
              userWilaya: orderData['userWilaya'],
            );

            newOrders.add(order);
          } catch (e) {
            debugPrint('❌ Error parsing order: $e');
          }
        }

        _orders.addAll(newOrders);
        _hasMore = pagination['hasMore'] ?? false;
        _totalOrders = pagination['total'] ?? 0;
        _totalPages = pagination['totalPages'] ?? 0;

        debugPrint('✅ Loaded ${newOrders.length} more orders (Total loaded: ${_orders.length}/$_totalOrders)');
      } else {
        debugPrint('❌ Failed to load more: ${response['message']}');
      }
    } catch (e) {
      debugPrint('❌ Exception loading more: $e');
    } finally {
      _isLoadingMore = false;
      notifyListeners();
    }
  }

  // 📝 Mettre à jour une commande
  Future<bool> updateOrder(Order order) async {
    try {
      debugPrint('📝 Updating order: ${order.id}');

      final orderData = {
        'customerName': order.customerName,
        'phone': order.phone,
        'address': order.address,
        'email': order.email,
        'totalPrice': order.calculatedTotalPrice,
        'status': order.status,
        'notes': order.notes,
        'products': order.products.map((p) => {
          'productId': p.productId,
          'nameEn': p.nameEn,
          'nameAr': p.nameAr,
          'price': p.price,
          'quantity': p.quantity,
          'unit': p.unit,
          'totalPrice': p.correctTotalPrice,
        }).toList(),
      };

      final response = await ApiService.updateOrder(order.id, orderData);

      if (response['success']) {
        final index = _orders.indexWhere((o) => o.id == order.id);
        if (index != -1) {
          _orders[index] = order;
        }
        debugPrint('✅ Order updated successfully');
        notifyListeners();
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to update order: $_error');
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

  // 📝 Mettre à jour le statut
  Future<bool> updateOrderStatus(String orderId, String newStatus) async {
    try {
      debugPrint('📝 Updating order status: $orderId -> $newStatus');

      final index = _orders.indexWhere((order) => order.id == orderId);
      if (index == -1) {
        debugPrint('❌ Order not found');
        return false;
      }

      final order = _orders[index];
      final updatedOrder = order.copyWith(status: newStatus);

      return await updateOrder(updatedOrder);
    } catch (e) {
      _error = 'Erreur lors de la mise à jour du statut: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // ❌ ANNULER UNE COMMANDE ET RESTAURER LE STOCK
  Future<bool> cancelOrderAndRestoreStock(Order order) async {
    try {
      debugPrint('🔄 Cancelling order and restoring stock: ${order.id}');
      debugPrint('📦 Products to restore:');
      for (var product in order.products) {
        debugPrint('   - ${product.nameAr}: ${product.quantity} units');
      }

      final response = await ApiService.cancelOrder(order.id);

      if (response['success']) {
        final index = _orders.indexWhere((o) => o.id == order.id);
        if (index != -1) {
          _orders[index] = order.copyWith(status: 'cancelled');
        }

        final restoredCount = response['data']?['restoredProducts'] ?? order.products.length;
        debugPrint('✅ Order cancelled - Stock restored for $restoredCount products');

        notifyListeners();
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to cancel order: $_error');
        notifyListeners();
        return false;
      }
    } catch (e) {
      _error = 'Erreur lors de l\'annulation: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // 🔄 Réactiver une commande
  Future<bool> reactivateOrderAndDeductStock(Order order, String newStatus) async {
    try {
      debugPrint('🔄 Reactivating order: ${order.id}');

      final updatedOrder = order.copyWith(status: newStatus);
      return await updateOrder(updatedOrder);
    } catch (e) {
      _error = 'Erreur lors de la réactivation: $e';
      debugPrint('❌ Exception: $_error');
      notifyListeners();
      return false;
    }
  }

  // 🗑️ Supprimer une commande
  Future<bool> deleteOrder(String orderId) async {
    try {
      debugPrint('🗑️ Deleting order: $orderId');

      final response = await ApiService.deleteOrder(orderId);

      if (response['success']) {
        _orders.removeWhere((o) => o.id == orderId);
        _totalOrders = _orders.length;
        debugPrint('✅ Order deleted successfully');
        notifyListeners();
        return true;
      } else {
        _error = response['message'];
        debugPrint('❌ Failed to delete order: $_error');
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

  // Méthodes utilitaires
  Order? getOrderById(String orderId) {
    try {
      return _orders.firstWhere((order) => order.id == orderId);
    } catch (e) {
      return null;
    }
  }

  List<Order> getOrdersByStatus(String status) {
    return _orders
        .where((order) => order.status.toLowerCase() == status.toLowerCase())
        .toList();
  }

  double getTotalSales() {
    return _orders.fold(0.0, (sum, order) => sum + order.calculatedTotalPrice);
  }

  String getStatusText(String status, AppLocalizations localizations) {
    switch (status.toLowerCase()) {
      case 'pending':
        return localizations.getText('Pending', 'قيد الانتظار');
      case 'delivered':
        return localizations.getText('Delivered', 'تم التسليم');
      case 'confirmed':
        return localizations.getText('Confirmed', 'مؤكد');
      case 'cancelled':
        return localizations.getText('Cancelled', 'ملغى');
      default:
        return status;
    }
  }

  void clearOrders() {
    _orders.clear();
    _currentPage = 0;
    _hasMore = true;
    _totalOrders = 0;
    notifyListeners();
  }

  // Statistiques
  Map<String, int> getUserInfoStatistics() {
    int ordersWithUserInfo = _orders.where((o) => o.hasUserInfo).length;
    int ordersWithUserNames = _orders.where((o) =>
    o.userFirstName != null || o.userLastName != null).length;
    int ordersWithUserPhone = _orders.where((o) =>
    o.userPhone != null && o.userPhone!.isNotEmpty).length;
    int ordersWithUserWilaya = _orders.where((o) =>
    o.userWilaya != null && o.userWilaya!.isNotEmpty).length;

    return {
      'ordersWithUserInfo': ordersWithUserInfo,
      'ordersWithUserNames': ordersWithUserNames,
      'ordersWithUserPhone': ordersWithUserPhone,
      'ordersWithUserWilaya': ordersWithUserWilaya,
      'totalOrders': _orders.length,
    };
  }

  List<Order> getOrdersWithoutUserInfo() {
    return _orders.where((order) => !order.hasUserInfo).toList();
  }

  // 👁️ RETIRER DE LA LISTE (sans supprimer de la DB)
  void removeOrderFromList(String orderId) {
    _orders.removeWhere((o) => o.id == orderId);
    _totalOrders = _orders.length;
    debugPrint('👁️ Order removed from list: $orderId');
    notifyListeners();
  }

  void clearError() {
    _error = null;
    notifyListeners();
  }
}