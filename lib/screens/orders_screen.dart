import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:intl/intl.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';
import 'dart:typed_data';
import 'package:pdf/pdf.dart';
import 'package:pdf/widgets.dart' as pw;
import 'package:printing/printing.dart';
import 'package:flutter/services.dart';
import 'package:url_launcher/url_launcher.dart';
import '../providers/order_provider_mysql.dart';
import '../models/order_model.dart';
import '../utils/app_localizations.dart';
import '../providers/language_provider.dart';
import '../services/api_service.dart';

class OrdersScreen extends StatefulWidget {
  @override
  _OrdersScreenState createState() => _OrdersScreenState();
}

class _OrdersScreenState extends State<OrdersScreen> {
  final TextEditingController _searchController = TextEditingController();
  final DateFormat _dateFormat = DateFormat('dd/MM/yyyy HH:mm');
  final ScrollController _scrollController = ScrollController();

  String _searchQuery = '';
  final List<String> _allowedStatuses = ['pending', 'delivered', 'confirmed', 'cancelled'];
  bool _showCancelledDeliveredOrders = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<OrderProvider>().fetchOrders(refresh: true);
    });

    _scrollController.addListener(() {
      if (_scrollController.position.pixels >=
          _scrollController.position.maxScrollExtent - 200) {
        final provider = context.read<OrderProvider>();
        if (!provider.isLoadingMore && provider.hasMore) {
          provider.loadMoreOrders();
        }
      }
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.getText('Orders Management', 'إدارة الطلبات')),
        actions: [
          Row(
            children: [
              Text(
                localizations.getText('Show completed', 'إظهار المكتملة'),
                style: TextStyle(fontSize: 12),
              ),
              Switch(
                value: _showCancelledDeliveredOrders,
                onChanged: (value) {
                  setState(() {
                    _showCancelledDeliveredOrders = value;
                  });
                },
                activeColor: Colors.blue,
              ),
            ],
          ),
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              context.read<OrderProvider>().fetchOrders(refresh: true);
            },
          ),
        ],
      ),
      body: Column(
        children: [
          _buildSearchBar(localizations),
          _buildUserInfoStatistics(localizations),
          _buildPaginationInfo(localizations),
          Expanded(
            child: _buildOrdersList(localizations),
          ),
        ],
      ),
    );
  }

  Widget _buildPaginationInfo(AppLocalizations localizations) {
    return Consumer<OrderProvider>(
      builder: (context, provider, child) {
        if (provider.orders.isEmpty) return SizedBox();
        return Container(
          padding: EdgeInsets.all(8),
          color: Colors.blue[50],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.info_outline, size: 16, color: Colors.blue[700]),
              SizedBox(width: 8),
              Text(
                localizations.getText(
                    'Showing ${provider.orders.length} of ${provider.totalOrders} orders',
                    'عرض ${provider.orders.length} من ${provider.totalOrders} طلب'),
                style: TextStyle(fontSize: 12, color: Colors.blue[700], fontWeight: FontWeight.w600),
              ),
              if (provider.hasMore) ...[
                SizedBox(width: 8),
                Icon(Icons.arrow_downward, size: 14, color: Colors.green[600]),
                SizedBox(width: 4),
                Text(
                  localizations.getText('Scroll for more', 'مرر للمزيد'),
                  style: TextStyle(fontSize: 10, color: Colors.green[600]),
                ),
              ],
            ],
          ),
        );
      },
    );
  }

  Widget _buildSearchBar(AppLocalizations localizations) {
    return Padding(
      padding: const EdgeInsets.all(12.0),
      child: TextField(
        controller: _searchController,
        decoration: InputDecoration(
          hintText: localizations.getText('Search orders...', 'ابحث في الطلبات...'),
          prefixIcon: Icon(Icons.search),
          border: OutlineInputBorder(borderRadius: BorderRadius.circular(15)),
          contentPadding: EdgeInsets.symmetric(vertical: 12),
        ),
        onChanged: (value) => setState(() => _searchQuery = value.toLowerCase()),
      ),
    );
  }

  Widget _buildUserInfoStatistics(AppLocalizations localizations) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        if (orderProvider.orders.isEmpty) return SizedBox();
        final stats = orderProvider.getUserInfoStatistics();
        return Container(
          padding: EdgeInsets.all(8),
          color: Colors.blue[50],
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceAround,
            children: [
              Column(
                children: [
                  Text('${stats['ordersWithUserInfo']}',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[700])),
                  Text(localizations.getText('With User Info', 'بمعلومات مستخدم'),
                      style: TextStyle(fontSize: 10)),
                ],
              ),
              Column(
                children: [
                  Text('${stats['ordersWithUserWilaya']}',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.green[700])),
                  Text(localizations.getText('With Wilaya', 'بولاية'),
                      style: TextStyle(fontSize: 10)),
                ],
              ),
              Column(
                children: [
                  Text('${stats['totalOrders']}',
                      style: TextStyle(fontWeight: FontWeight.bold, color: Colors.orange[700])),
                  Text(localizations.getText('Total Orders', 'إجمالي الطلبات'),
                      style: TextStyle(fontSize: 10)),
                ],
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildOrdersList(AppLocalizations localizations) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        if (orderProvider.isLoading && orderProvider.orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                CircularProgressIndicator(),
                SizedBox(height: 16),
                Text(localizations.getText('Loading orders...', 'جاري تحميل الطلبات...')),
              ],
            ),
          );
        }

        if (orderProvider.orders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.shopping_cart_outlined, size: 64, color: Colors.grey),
                SizedBox(height: 16),
                Text(
                  localizations.getText('No orders available', 'لا توجد طلبات متاحة'),
                  style: TextStyle(fontSize: 18, color: Colors.grey),
                ),
                SizedBox(height: 16),
                ElevatedButton(
                  onPressed: () => orderProvider.fetchOrders(refresh: true),
                  child: Text(localizations.getText('Refresh', 'تحديث')),
                ),
              ],
            ),
          );
        }

        final filteredOrders = _filterOrders(orderProvider.orders);

        if (filteredOrders.isEmpty) {
          return Center(
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Icon(Icons.search_off, size: 48, color: Colors.grey),
                SizedBox(height: 8),
                Text(localizations.getText('No matching orders', 'لا توجد طلبات مطابقة')),
              ],
            ),
          );
        }

        return RefreshIndicator(
          onRefresh: () => orderProvider.fetchOrders(refresh: true),
          child: ListView.builder(
            controller: _scrollController,
            itemCount: filteredOrders.length + 1,
            itemBuilder: (context, index) {
              if (index < filteredOrders.length) {
                return _buildOrderCard(filteredOrders[index], orderProvider, localizations);
              } else {
                if (orderProvider.isLoadingMore) {
                  return Container(
                    padding: EdgeInsets.all(16),
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        CircularProgressIndicator(),
                        SizedBox(height: 8),
                        Text(localizations.getText('Loading more...', 'جاري التحميل...'),
                            style: TextStyle(fontSize: 12, color: Colors.grey)),
                      ],
                    ),
                  );
                } else if (!orderProvider.hasMore) {
                  return Container(
                    padding: EdgeInsets.all(16),
                    alignment: Alignment.center,
                    child: Column(
                      children: [
                        Icon(Icons.check_circle, color: Colors.green, size: 32),
                        SizedBox(height: 8),
                        Text(
                          localizations.getText('All orders loaded', 'تم تحميل جميع الطلبات'),
                          style: TextStyle(fontSize: 12, color: Colors.green[700]),
                        ),
                      ],
                    ),
                  );
                }
                return SizedBox();
              }
            },
          ),
        );
      },
    );
  }

  List<Order> _filterOrders(List<Order> orders) {
    List<Order> filtered = orders;

    if (!_showCancelledDeliveredOrders) {
      filtered = filtered.where((order) {
        return order.status != 'cancelled' && order.status != 'delivered';
      }).toList();
    }

    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((order) {
        return order.customerName.toLowerCase().contains(_searchQuery) ||
            order.phone.contains(_searchQuery) ||
            order.id.toLowerCase().contains(_searchQuery) ||
            (order.userFirstName?.toLowerCase().contains(_searchQuery) ?? false) ||
            (order.userLastName?.toLowerCase().contains(_searchQuery) ?? false) ||
            (order.userWilaya?.toLowerCase().contains(_searchQuery) ?? false) ||
            (order.userPhone?.contains(_searchQuery) ?? false);
      }).toList();
    }

    return filtered;
  }

  Widget _buildOrderCard(Order order, OrderProvider orderProvider, AppLocalizations localizations) {
    final formattedDate = _dateFormat.format(order.createdAt);

    Color? cardColor = Colors.white;
    if (order.status == 'cancelled') cardColor = Colors.red[50];
    else if (order.status == 'delivered') cardColor = Colors.green[50];

    return Card(
      margin: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
      elevation: 2,
      color: cardColor,
      child: ExpansionTile(
        leading: _buildStatusBadge(order.status, localizations, orderProvider),
        title: Row(
          children: [
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    order.customerName.isNotEmpty
                        ? order.customerName
                        : localizations.getText('Unknown Customer', 'عميل غير معروف'),
                    style: TextStyle(fontWeight: FontWeight.bold),
                  ),
                  if (order.hasUserInfo && order.fullUserName != order.customerName)
                    Text(
                      order.fullUserName,
                      style: TextStyle(fontSize: 12, color: Colors.blue[600], fontWeight: FontWeight.w500),
                    ),
                ],
              ),
            ),
            if (order.hasUserInfo)
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(
                  color: Colors.blue[100],
                  borderRadius: BorderRadius.circular(4),
                ),
                child: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(Icons.person, size: 12, color: Colors.blue[700]),
                    SizedBox(width: 2),
                    Text('User', style: TextStyle(fontSize: 10, color: Colors.blue[700], fontWeight: FontWeight.bold)),
                  ],
                ),
              ),
            // 📍 شارة سريعة لفتح خرائط Google مباشرة من القائمة
            if (order.hasLocation)
              Padding(
                padding: EdgeInsets.only(left: 4),
                child: GestureDetector(
                  onTap: () => _openInGoogleMaps(order),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                    decoration: BoxDecoration(
                      color: Colors.green[100],
                      borderRadius: BorderRadius.circular(4),
                    ),
                    child: Row(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Icon(Icons.location_on, size: 12, color: Colors.green[700]),
                        SizedBox(width: 2),
                        Text('GPS', style: TextStyle(fontSize: 10, color: Colors.green[700], fontWeight: FontWeight.bold)),
                      ],
                    ),
                  ),
                ),
              ),
            PopupMenuButton<String>(
              icon: Icon(Icons.more_vert, size: 20),
              onSelected: (value) {
                switch (value) {
                  case 'edit':
                    _showEditOrderDialog(order, orderProvider, localizations);
                    break;
                  case 'delete':
                    _showDeleteConfirmDialog(order, orderProvider, localizations);
                    break;
                  case 'auto_delete':
                    _showAutoDeleteConfirmDialog(order, orderProvider, localizations);
                    break;
                }
              },
              itemBuilder: (context) => [
                PopupMenuItem(
                  value: 'edit',
                  child: Row(children: [
                    Icon(Icons.edit, color: Colors.blue, size: 18),
                    SizedBox(width: 8),
                    Text(localizations.getText('Edit Order', 'تعديل الطلب')),
                  ]),
                ),
                if (order.status == 'cancelled' || order.status == 'delivered')
                  PopupMenuItem(
                    value: 'auto_delete',
                    child: Row(children: [
                      Icon(Icons.visibility_off, color: Colors.orange, size: 18),
                      SizedBox(width: 8),
                      Text(localizations.getText('Remove from list', 'إزالة من القائمة')),
                    ]),
                  ),
                PopupMenuItem(
                  value: 'delete',
                  child: Row(children: [
                    Icon(Icons.delete, color: Colors.red, size: 18),
                    SizedBox(width: 8),
                    Text(localizations.getText('Delete permanently', 'حذف نهائي')),
                  ]),
                ),
              ],
            ),
          ],
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(formattedDate, style: TextStyle(fontSize: 12, color: Colors.grey[600])),
            Text('${order.calculatedTotalPrice.toStringAsFixed(2)} ${localizations.getText('DZD', 'د.ج')}',
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.green[700])),
            Text(
              order.products.isNotEmpty
                  ? '${order.products.length} ${localizations.getText('products', 'منتج')}'
                  : localizations.getText('No products', 'بدون منتجات'),
              style: TextStyle(
                color: order.products.isNotEmpty ? Colors.blue[600] : Colors.orange[600],
                fontSize: 12,
                fontWeight: FontWeight.w500,
              ),
            ),
            if (order.userWilaya != null && order.userWilaya!.isNotEmpty)
              Text(
                '${localizations.getText('Wilaya', 'ولاية')}: ${order.userWilaya!}',
                style: TextStyle(fontSize: 11, color: Colors.purple[600], fontWeight: FontWeight.w500),
              ),
          ],
        ),
        children: [
          Padding(
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildInfoSection(order, formattedDate, localizations),
                SizedBox(height: 16),
                _buildProductsSection(order, localizations),
                SizedBox(height: 16),
                _buildStatusControl(order.status, order.id, orderProvider, localizations, order),
                SizedBox(height: 16),
                _buildInvoiceActions(order, localizations),
                if (order.status == 'cancelled' || order.status == 'delivered')
                  Container(
                    width: double.infinity,
                    margin: EdgeInsets.only(top: 8),
                    child: ElevatedButton.icon(
                      onPressed: () => _showAutoDeleteConfirmDialog(order, orderProvider, localizations),
                      icon: Icon(Icons.visibility_off, size: 18),
                      label: Text(localizations.getText('Remove from list', 'إزالة من القائمة')),
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Colors.orange,
                        foregroundColor: Colors.white,
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  // ✅ Helper: نسخ النص مع رسالة تأكيد
  void _copyToClipboard(String text, String label) {
    Clipboard.setData(ClipboardData(text: text));
    ScaffoldMessenger.of(context).showSnackBar(
      SnackBar(
        content: Row(
          children: [
            Icon(Icons.check_circle, color: Colors.white, size: 16),
            SizedBox(width: 8),
            Text('$label copied!'),
          ],
        ),
        backgroundColor: Colors.green,
        duration: Duration(seconds: 2),
        behavior: SnackBarBehavior.floating,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
      ),
    );
  }

  // ✅ صف عادي بدون نسخ
  Widget _buildDetailRow(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700], fontSize: 12)),
          ),
          Expanded(child: Text(value, style: TextStyle(fontSize: 12))),
        ],
      ),
    );
  }

  // ✅ صف مع زر نسخ
  Widget _buildDetailRowWithCopy(String label, String value) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          SizedBox(
            width: 100,
            child: Text(label,
                style: TextStyle(fontWeight: FontWeight.w600, color: Colors.grey[700], fontSize: 12)),
          ),
          Expanded(
            child: Text(value, style: TextStyle(fontSize: 12)),
          ),
          // ✅ زر النسخ
          GestureDetector(
            onTap: () => _copyToClipboard(value, label),
            child: Container(
              padding: EdgeInsets.all(5),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Icon(Icons.copy, size: 14, color: Colors.blue[700]),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoSection(Order order, String formattedDate, AppLocalizations localizations) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        children: [
          _buildDetailRow(localizations.getText('Order ID', 'رقم الطلب'),
              order.id.length > 8 ? order.id.substring(0, 8) + '...' : order.id),
          _buildDetailRow(localizations.getText('Date', 'التاريخ'), formattedDate),
          if (order.hasUserInfo) ...[
            SizedBox(height: 8),
            Container(
              width: double.infinity,
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Row(
                    children: [
                      Icon(Icons.person, size: 16, color: Colors.blue[700]),
                      SizedBox(width: 4),
                      Text(
                        localizations.getText('User Information', 'معلومات المستخدم'),
                        style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[700], fontSize: 12),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  if (order.userFirstName != null || order.userLastName != null)
                    _buildDetailRowWithCopy(
                        localizations.getText('User Name', 'اسم المستخدم'), order.fullUserName),
                  if (order.userPhone != null && order.userPhone!.isNotEmpty)
                    _buildDetailRowWithCopy(
                        localizations.getText('User Phone', 'هاتف المستخدم'), order.userPhone!),
                  if (order.userWilaya != null && order.userWilaya!.isNotEmpty)
                    _buildDetailRowWithCopy(
                        localizations.getText('Wilaya', 'الولاية'), order.userWilaya!),
                ],
              ),
            ),
            SizedBox(height: 8),
          ],
          // ✅ هاتف قابل للنسخ
          _buildDetailRowWithCopy(
              localizations.getText('Contact Phone', 'هاتف الاتصال'), order.phone),
          // ✅ عنوان قابل للنسخ
          _buildDetailRowWithCopy(
              localizations.getText('Address', 'العنوان'), order.address),
          // 📍 زر فتح خرائط Google لتتبع الطريق (يظهر فقط إذا توفرت إحداثيات GPS)
          if (order.hasLocation) ...[
            SizedBox(height: 6),
            _buildOpenInMapsButton(order, localizations),
          ],
          if (order.email.isNotEmpty)
            _buildDetailRowWithCopy(
                localizations.getText('Email', 'البريد الإلكتروني'), order.email),
        ],
      ),
    );
  }

  // 📍 زر فتح موقع الزبون في خرائط Google لتتبع الطريق إليه
  Widget _buildOpenInMapsButton(Order order, AppLocalizations localizations) {
    return SizedBox(
      width: double.infinity,
      child: OutlinedButton.icon(
        onPressed: () => _openInGoogleMaps(order),
        icon: Icon(Icons.directions, size: 16, color: Colors.green[700]),
        label: Text(
          localizations.getText('Open route in Google Maps', 'فتح الطريق في خرائط Google'),
          style: TextStyle(fontSize: 12, color: Colors.green[700], fontWeight: FontWeight.w600),
        ),
        style: OutlinedButton.styleFrom(
          side: BorderSide(color: Colors.green[300]!),
          padding: EdgeInsets.symmetric(vertical: 8),
          shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(6)),
        ),
      ),
    );
  }

  // 📍 يفتح تطبيق/موقع خرائط Google مع توجيه الطريق نحو موقع الزبون
  Future<void> _openInGoogleMaps(Order order) async {
    if (!order.hasLocation) return;

    final lat = order.latitude!;
    final lng = order.longitude!;

    // ✅ Lien universel: ouvre l'app Google Maps si installée, sinon le navigateur,
    // avec un itinéraire (directions) vers les coordonnées du client.
    final uri = Uri.parse(
      'https://www.google.com/maps/dir/?api=1&destination=$lat,$lng&travelmode=driving',
    );

    try {
      final launched = await launchUrl(uri, mode: LaunchMode.externalApplication);
      if (!launched && mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('تعذر فتح خرائط Google'), backgroundColor: Colors.red),
        );
      }
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(content: Text('خطأ: $e'), backgroundColor: Colors.red),
        );
      }
    }
  }

  Widget _buildProductsSection(Order order, AppLocalizations localizations) {
    return Container(
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.blue[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Container(
            padding: EdgeInsets.all(12),
            decoration: BoxDecoration(
              color: Colors.blue[50],
              borderRadius: BorderRadius.only(topLeft: Radius.circular(8), topRight: Radius.circular(8)),
            ),
            child: Row(
              children: [
                Icon(Icons.inventory_2, color: Colors.blue[700], size: 20),
                SizedBox(width: 8),
                Text(
                  '${localizations.getText('Products', 'المنتجات')} (${order.products.length})',
                  style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.blue[800]),
                ),
              ],
            ),
          ),
          if (order.products.isNotEmpty) ...[
            Padding(
              padding: EdgeInsets.all(12),
              child: Column(
                children: [
                  ...order.products.map((product) => _buildProductTile(product, localizations)),
                  SizedBox(height: 8),
                  _buildProductsTotal(order, localizations),
                ],
              ),
            ),
          ] else ...[
            Container(
              padding: EdgeInsets.all(16),
              child: Row(
                children: [
                  Icon(Icons.warning_amber, color: Colors.orange[600], size: 24),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      localizations.getText(
                          'No products details for this order', 'لا توجد تفاصيل منتجات لهذا الطلب'),
                      style: TextStyle(color: Colors.orange[700], fontSize: 14, fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget _buildProductTile(OrderProduct product, AppLocalizations localizations) {
    return Container(
      margin: EdgeInsets.only(bottom: 8),
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey[300]!),
        borderRadius: BorderRadius.circular(8),
        color: Colors.white,
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.nameAr.isNotEmpty ? product.nameAr : product.nameEn,
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            maxLines: 2,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 4),
          Container(
            padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
            decoration: BoxDecoration(color: Colors.purple[50], borderRadius: BorderRadius.circular(4)),
            child: Text(
              '${localizations.getText('Unit', 'وحدة')}: ${product.unit.toStringAsFixed(2)}',
              style: TextStyle(fontSize: 11, color: Colors.purple[700], fontWeight: FontWeight.w600),
            ),
          ),
          SizedBox(height: 4),
          Row(
            children: [
              Container(
                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                decoration: BoxDecoration(color: Colors.green[50], borderRadius: BorderRadius.circular(4)),
                child: Text(
                  '${product.price.toStringAsFixed(0)} ${localizations.getText('DZD', 'د.ج')}',
                  style: TextStyle(fontSize: 12, color: Colors.green[700], fontWeight: FontWeight.w600),
                ),
              ),
              SizedBox(width: 8),
              Text(
                '${localizations.getText('Qty', 'الكمية')}: ${product.quantity}',
                style: TextStyle(fontSize: 12, color: Colors.grey[600]),
              ),
            ],
          ),
          SizedBox(height: 4),
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(localizations.getText('Total', 'المجموع'),
                  style: TextStyle(fontSize: 12, color: Colors.grey[600])),
              Text(
                '${product.correctTotalPrice.toStringAsFixed(0)} ${localizations.getText('DZD', 'د.ج')}',
                style: TextStyle(fontWeight: FontWeight.bold, color: Colors.blue[700]),
              ),
            ],
          ),
          SizedBox(height: 2),
          Text(
            '${product.unit.toStringAsFixed(2)} × ${product.quantity} × ${product.price.toStringAsFixed(0)} = ${product.correctTotalPrice.toStringAsFixed(0)}',
            style: TextStyle(fontSize: 10, color: Colors.grey[500], fontStyle: FontStyle.italic),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildProductsTotal(Order order, AppLocalizations localizations) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.green[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.green[200]!),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          Text(
            localizations.getText('Total Order', 'إجمالي الطلب'),
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 16, color: Colors.green[800]),
          ),
          Text(
            '${order.calculatedTotalPrice.toStringAsFixed(2)} ${localizations.getText('DZD', 'د.ج')}',
            style: TextStyle(fontWeight: FontWeight.bold, fontSize: 18, color: Colors.green[800]),
          ),
        ],
      ),
    );
  }

  Widget _buildStatusBadge(String status, AppLocalizations localizations, OrderProvider orderProvider) {
    return Chip(
      backgroundColor: _getStatusColor(status).withOpacity(0.2),
      label: Text(
        orderProvider.getStatusText(status, localizations),
        style: TextStyle(color: _getStatusColor(status), fontSize: 10, fontWeight: FontWeight.bold),
      ),
      padding: EdgeInsets.symmetric(horizontal: 4),
    );
  }

  Color _getStatusColor(String status) {
    switch (status.toLowerCase()) {
      case 'confirmed': return Colors.green;
      case 'cancelled': return Colors.red;
      case 'delivered': return Colors.orange;
      case 'pending':
      default: return Colors.blue;
    }
  }

  Widget _buildStatusControl(String currentStatus, String orderId, OrderProvider orderProvider,
      AppLocalizations localizations, Order order) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.grey[300]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(Icons.swap_horiz, size: 18, color: Colors.blue[700]),
              SizedBox(width: 8),
              Text(
                localizations.getText('Change Status', 'تغيير الحالة'),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.blue[700]),
              ),
            ],
          ),
          SizedBox(height: 12),
          Wrap(
            spacing: 8,
            runSpacing: 8,
            children: _allowedStatuses.map((status) {
              bool isCurrentStatus = status == currentStatus;
              return ChoiceChip(
                label: Text(
                  orderProvider.getStatusText(status, localizations),
                  style: TextStyle(
                    fontSize: 12,
                    fontWeight: isCurrentStatus ? FontWeight.bold : FontWeight.normal,
                  ),
                ),
                selected: isCurrentStatus,
                onSelected: isCurrentStatus
                    ? null
                    : (selected) async {
                  if (selected) {
                    if (status == 'cancelled' && currentStatus != 'cancelled') {
                      _showCancelConfirmDialog(order, orderProvider, localizations);
                    } else if (currentStatus == 'cancelled' && status != 'cancelled') {
                      _showReactivateOrderDialog(order, orderProvider, localizations, status);
                    } else {
                      _showStatusChangeDialog(order, status, orderProvider, localizations);
                    }
                  }
                },
                selectedColor: _getStatusColor(status).withOpacity(0.3),
                backgroundColor: Colors.grey[200],
                labelStyle: TextStyle(
                  color: isCurrentStatus ? _getStatusColor(status) : Colors.grey[700],
                ),
              );
            }).toList(),
          ),
        ],
      ),
    );
  }

  void _showStatusChangeDialog(Order order, String newStatus, OrderProvider orderProvider,
      AppLocalizations localizations) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.getText('Confirm Status Change', 'تأكيد تغيير الحالة')),
        content: Text(
          localizations.getText(
              'Are you sure you want to change the status to "${orderProvider.getStatusText(newStatus, localizations)}"?',
              'هل أنت متأكد من تغيير الحالة إلى "${orderProvider.getStatusText(newStatus, localizations)}"؟'),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localizations.getText('Cancel', 'إلغاء')),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await orderProvider.updateOrderStatus(order.id, newStatus);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(success
                      ? localizations.getText('Status updated successfully', 'تم تحديث الحالة بنجاح')
                      : localizations.getText('Failed to update status', 'فشل تحديث الحالة')),
                  backgroundColor: success ? Colors.green : Colors.red,
                ));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: _getStatusColor(newStatus)),
            child: Text(localizations.getText('Confirm', 'تأكيد')),
          ),
        ],
      ),
    );
  }

  Widget _buildInvoiceActions(Order order, AppLocalizations localizations) {
    return Container(
      padding: EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.purple[50],
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: Colors.purple[200]!),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Icon(Icons.print, size: 18, color: Colors.purple[700]),
              SizedBox(width: 8),
              Text(
                localizations.getText('Invoice Actions', 'إجراءات الفاتورة'),
                style: TextStyle(fontWeight: FontWeight.bold, fontSize: 14, color: Colors.purple[700]),
              ),
            ],
          ),
          SizedBox(height: 12),
          Row(
            children: [
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _generateAndPrintInvoice(order, localizations),
                  icon: Icon(Icons.print, size: 18),
                  label: Text(localizations.getText('Print Invoice', 'طباعة الفاتورة'),
                      style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.purple,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
              SizedBox(width: 8),
              Expanded(
                child: ElevatedButton.icon(
                  onPressed: () => _shareInvoice(order, localizations),
                  icon: Icon(Icons.share, size: 18),
                  label: Text(localizations.getText('Share', 'مشاركة'),
                      style: TextStyle(fontSize: 12)),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Colors.blue,
                    foregroundColor: Colors.white,
                    padding: EdgeInsets.symmetric(vertical: 12),
                  ),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Future<void> _generateAndPrintInvoice(Order order, AppLocalizations localizations) async {
    try {
      final pdf = await _createInvoicePdf(order, localizations);
      await Printing.layoutPdf(
        onLayout: (PdfPageFormat format) async => pdf.save(),
        name: 'invoice_${order.id}.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(localizations.getText('Error generating invoice', 'خطأ في إنشاء الفاتورة')),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  Future<void> _shareInvoice(Order order, AppLocalizations localizations) async {
    try {
      final pdf = await _createInvoicePdf(order, localizations);
      await Printing.sharePdf(
        bytes: await pdf.save(),
        filename: 'invoice_${order.id}.pdf',
      );
    } catch (e) {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text(localizations.getText('Error sharing invoice', 'خطأ في مشاركة الفاتورة')),
          backgroundColor: Colors.red,
        ));
      }
    }
  }

  Future<pw.Document> _createInvoicePdf(Order order, AppLocalizations localizations) async {
    final pdf = pw.Document();
    final isRtl = context.read<LanguageProvider>().isRTL;

    pw.Font? arabicFont;
    pw.Font? arabicFontBold;

    if (isRtl) {
      try {
        final fontData = await rootBundle.load('assets/fonts/NotoNaskhArabic-Regular.ttf');
        arabicFont = pw.Font.ttf(fontData);
        try {
          final fontBoldData = await rootBundle.load('assets/fonts/NotoNaskhArabic-Bold.ttf');
          arabicFontBold = pw.Font.ttf(fontBoldData);
        } catch (e) {
          arabicFontBold = arabicFont;
        }
      } catch (e) {
        debugPrint('Erreur chargement police arabe: $e');
      }
    }

    pdf.addPage(
      pw.MultiPage(
        pageFormat: PdfPageFormat.a4,
        textDirection: isRtl ? pw.TextDirection.rtl : pw.TextDirection.ltr,
        theme: pw.ThemeData.withFont(
          base: arabicFont,
          bold: arabicFontBold,
        ),
        header: (pw.Context ctx) {
          return pw.Container(
            margin: pw.EdgeInsets.only(bottom: 12),
            padding: pw.EdgeInsets.all(16),
            decoration: pw.BoxDecoration(
              color: PdfColors.blue100,
              borderRadius: pw.BorderRadius.circular(8),
            ),
            child: pw.Row(
              mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
              children: [
                pw.Column(
                  crossAxisAlignment: pw.CrossAxisAlignment.start,
                  children: [
                    pw.Text(
                      localizations.getText('INVOICE', 'فاتورة'),
                      style: pw.TextStyle(
                        fontSize: 28,
                        fontWeight: pw.FontWeight.bold,
                        color: PdfColors.blue900,
                      ),
                    ),
                    pw.SizedBox(height: 4),
                    pw.Text(
                      '${localizations.getText('Order ID', 'رقم الطلب')}: ${order.id}',
                      style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                    ),
                    pw.Text(
                      '${localizations.getText('Date', 'التاريخ')}: ${_dateFormat.format(order.createdAt)}',
                      style: pw.TextStyle(fontSize: 9, color: PdfColors.grey700),
                    ),
                  ],
                ),
                pw.Text(
                  'Page ${ctx.pageNumber}/${ctx.pagesCount}',
                  style: pw.TextStyle(fontSize: 10, color: PdfColors.grey600),
                ),
              ],
            ),
          );
        },
        footer: (pw.Context ctx) {
          return pw.Column(
            children: [
              pw.Divider(),
              pw.Center(
                child: pw.Text(
                  localizations.getText('Thank you for your order!', 'شكراً لطلبك!'),
                  style: pw.TextStyle(
                    fontSize: 10,
                    color: PdfColors.grey600,
                    fontStyle: pw.FontStyle.italic,
                  ),
                ),
              ),
            ],
          );
        },
        build: (pw.Context ctx) {
          return [
            pw.Container(
              padding: pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                border: pw.Border.all(color: PdfColors.grey400),
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Column(
                crossAxisAlignment: pw.CrossAxisAlignment.start,
                children: [
                  pw.Text(
                    localizations.getText('Customer Information', 'معلومات العميل'),
                    style: pw.TextStyle(
                      fontSize: 14,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.blue700,
                    ),
                  ),
                  pw.SizedBox(height: 8),
                  _buildPdfDetailRow(localizations.getText('Name', 'الاسم'), order.customerName),
                  _buildPdfDetailRow(localizations.getText('Phone', 'الهاتف'), order.phone),
                  _buildPdfDetailRow(localizations.getText('Address', 'العنوان'), order.address),
                  if (order.hasUserInfo) ...[
                    pw.Divider(),
                    if (order.fullUserName.isNotEmpty)
                      _buildPdfDetailRow(
                          localizations.getText('User Name', 'اسم المستخدم'), order.fullUserName),
                    if (order.userWilaya != null && order.userWilaya!.isNotEmpty)
                      _buildPdfDetailRow(
                          localizations.getText('Wilaya', 'الولاية'), order.userWilaya!),
                  ],
                ],
              ),
            ),
            pw.SizedBox(height: 16),
            pw.Text(
              '${localizations.getText('Products', 'المنتجات')} (${order.products.length})',
              style: pw.TextStyle(
                fontSize: 14,
                fontWeight: pw.FontWeight.bold,
                color: PdfColors.blue700,
              ),
            ),
            pw.SizedBox(height: 8),
            pw.Table(
              border: pw.TableBorder.all(color: PdfColors.grey400),
              columnWidths: {
                0: pw.FlexColumnWidth(3),
                1: pw.FlexColumnWidth(1.5),
                2: pw.FlexColumnWidth(1),
                3: pw.FlexColumnWidth(1.5),
                4: pw.FlexColumnWidth(1.5),
              },
              children: [
                pw.TableRow(
                  decoration: pw.BoxDecoration(color: PdfColors.blue100),
                  children: [
                    _buildTableCell(localizations.getText('Product', 'المنتج'), isHeader: true),
                    _buildTableCell(localizations.getText('Unit', 'الوحدة'), isHeader: true),
                    _buildTableCell(localizations.getText('Qty', 'الكمية'), isHeader: true),
                    _buildTableCell(localizations.getText('Price', 'السعر'), isHeader: true),
                    _buildTableCell(localizations.getText('Total', 'المجموع'), isHeader: true),
                  ],
                ),
                ...order.products.map((product) => pw.TableRow(
                  children: [
                    _buildTableCell(product.nameAr.isNotEmpty ? product.nameAr : product.nameEn),
                    _buildTableCell(product.unit.toStringAsFixed(2)),
                    _buildTableCell(product.quantity.toString()),
                    _buildTableCell(product.price.toStringAsFixed(0)),
                    _buildTableCell(product.correctTotalPrice.toStringAsFixed(0)),
                  ],
                )),
              ],
            ),
            pw.SizedBox(height: 16),
            pw.Container(
              padding: pw.EdgeInsets.all(12),
              decoration: pw.BoxDecoration(
                color: PdfColors.green100,
                borderRadius: pw.BorderRadius.circular(8),
              ),
              child: pw.Row(
                mainAxisAlignment: pw.MainAxisAlignment.spaceBetween,
                children: [
                  pw.Text(
                    localizations.getText('TOTAL', 'الإجمالي'),
                    style: pw.TextStyle(fontSize: 18, fontWeight: pw.FontWeight.bold),
                  ),
                  pw.Text(
                    '${order.calculatedTotalPrice.toStringAsFixed(2)} ${localizations.getText('DZD', 'د.ج')}',
                    style: pw.TextStyle(
                      fontSize: 20,
                      fontWeight: pw.FontWeight.bold,
                      color: PdfColors.green900,
                    ),
                  ),
                ],
              ),
            ),
            pw.SizedBox(height: 8),
          ];
        },
      ),
    );

    return pdf;
  }

  pw.Widget _buildPdfDetailRow(String label, String value) {
    return pw.Padding(
      padding: pw.EdgeInsets.symmetric(vertical: 3),
      child: pw.Row(
        children: [
          pw.SizedBox(
            width: 100,
            child: pw.Text(label,
                style: pw.TextStyle(fontWeight: pw.FontWeight.bold, fontSize: 10)),
          ),
          pw.Expanded(child: pw.Text(value, style: pw.TextStyle(fontSize: 10))),
        ],
      ),
    );
  }

  pw.Widget _buildTableCell(String text, {bool isHeader = false}) {
    return pw.Container(
      padding: pw.EdgeInsets.all(8),
      child: pw.Text(
        text,
        style: pw.TextStyle(
          fontSize: isHeader ? 11 : 10,
          fontWeight: isHeader ? pw.FontWeight.bold : pw.FontWeight.normal,
        ),
        textAlign: pw.TextAlign.center,
      ),
    );
  }

  void _showEditOrderDialog(Order order, OrderProvider orderProvider, AppLocalizations localizations) {
    final nameController = TextEditingController(text: order.customerName);
    final phoneController = TextEditingController(text: order.phone);
    final addressController = TextEditingController(text: order.address);
    final emailController = TextEditingController(text: order.email);

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.getText('Edit Order', 'تعديل الطلب')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: nameController,
                decoration: InputDecoration(
                  labelText: localizations.getText('Customer Name', 'اسم العميل'),
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 12),
              TextField(
                controller: phoneController,
                decoration: InputDecoration(
                  labelText: localizations.getText('Phone', 'الهاتف'),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.phone,
              ),
              SizedBox(height: 12),
              TextField(
                controller: addressController,
                decoration: InputDecoration(
                  labelText: localizations.getText('Address', 'العنوان'),
                  border: OutlineInputBorder(),
                ),
                maxLines: 2,
              ),
              SizedBox(height: 12),
              TextField(
                controller: emailController,
                decoration: InputDecoration(
                  labelText: localizations.getText('Email', 'البريد الإلكتروني'),
                  border: OutlineInputBorder(),
                ),
                keyboardType: TextInputType.emailAddress,
              ),
            ],
          ),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localizations.getText('Cancel', 'إلغاء')),
          ),
          ElevatedButton(
            onPressed: () async {
              final updatedOrder = Order(
                id: order.id,
                customerName: nameController.text,
                phone: phoneController.text,
                address: addressController.text,
                email: emailController.text,
                totalPrice: order.totalPrice,
                status: order.status,
                products: order.products,
                createdAt: order.createdAt,
                userFirstName: order.userFirstName,
                userLastName: order.userLastName,
                userPhone: order.userPhone,
                userWilaya: order.userWilaya,
              );
              Navigator.pop(context);
              final success = await orderProvider.updateOrder(updatedOrder);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(success
                      ? localizations.getText('Order updated successfully', 'تم تحديث الطلب بنجاح')
                      : localizations.getText('Failed to update order', 'فشل تحديث الطلب')),
                  backgroundColor: success ? Colors.green : Colors.red,
                ));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue),
            child: Text(localizations.getText('Save', 'حفظ')),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmDialog(Order order, OrderProvider orderProvider, AppLocalizations localizations) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.getText('Delete Order', 'حذف الطلب')),
        content: Text(localizations.getText(
            'Are you sure you want to permanently delete this order? This action cannot be undone.',
            'هل أنت متأكد من حذف هذا الطلب نهائياً؟ لا يمكن التراجع عن هذا الإجراء.')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localizations.getText('Cancel', 'إلغاء')),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await orderProvider.deleteOrder(order.id);
              if (mounted) {
                ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                  content: Text(success
                      ? localizations.getText('Order deleted successfully', 'تم حذف الطلب بنجاح')
                      : localizations.getText('Failed to delete order', 'فشل حذف الطلب')),
                  backgroundColor: success ? Colors.green : Colors.red,
                ));
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(localizations.getText('Delete', 'حذف')),
          ),
        ],
      ),
    );
  }

  void _showCancelConfirmDialog(Order order, OrderProvider orderProvider, AppLocalizations localizations) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.cancel, color: Colors.orange),
            SizedBox(width: 8),
            Expanded(
              child: Text(localizations.getText('Cancel Order', 'إلغاء الطلب'),
                  style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizations.getText(
                'Are you sure you want to cancel this order?',
                'هل أنت متأكد من إلغاء هذا الطلب؟')),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.green[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.green[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.inventory, color: Colors.green, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      localizations.getText(
                          '✓ Product quantities will be restored to stock',
                          '✓ سيتم استعادة كميات المنتجات للمخزون'),
                      style: TextStyle(fontSize: 13, color: Colors.green[700], fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${order.customerName}',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text('${order.products.length} ${localizations.getText("products", "منتجات")}',
                      style: TextStyle(fontSize: 12)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(localizations.getText('No, keep order', 'لا، الإبقاء على الطلب')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _cancelOrderWithStockRestore(order, orderProvider, localizations);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange, foregroundColor: Colors.white),
            child: Text(localizations.getText('Yes, Cancel Order', 'نعم، إلغاء الطلب')),
          ),
        ],
      ),
    );
  }

  Future<void> _cancelOrderWithStockRestore(Order order, OrderProvider orderProvider,
      AppLocalizations localizations) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => WillPopScope(
          onWillPop: () async => false,
          child: Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(localizations.getText(
                        'Cancelling order and restoring stock...', 'جاري إلغاء الطلب واستعادة المخزون...')),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final success = await orderProvider.cancelOrderAndRestoreStock(order);
      if (mounted) Navigator.of(context).pop();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(
            children: [
              Icon(success ? Icons.check_circle : Icons.error, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text(success
                    ? localizations.getText(
                    '✓ Order cancelled. Product quantities restored to stock.',
                    '✓ تم إلغاء الطلب. تم استعادة كميات المنتجات للمخزون.')
                    : localizations.getText('Failed to cancel order', 'فشل في إلغاء الطلب')),
              ),
            ],
          ),
          backgroundColor: success ? Colors.green : Colors.red,
          duration: Duration(seconds: 3),
        ));
      }
    } catch (e) {
      if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${localizations.getText('Error cancelling order', 'خطأ في إلغاء الطلب')}: $e'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ));
      }
    }
  }

  void _showReactivateOrderDialog(Order order, OrderProvider orderProvider,
      AppLocalizations localizations, String newStatus) {
    showDialog(
      context: context,
      barrierDismissible: false,
      builder: (context) => AlertDialog(
        title: Row(
          children: [
            Icon(Icons.restore, color: Colors.blue),
            SizedBox(width: 8),
            Expanded(
              child: Text(localizations.getText('Reactivate Order', 'إعادة تفعيل الطلب'),
                  style: TextStyle(fontSize: 16)),
            ),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizations.getText(
                'This order was cancelled. Reactivating it will deduct products from stock again.',
                'هذا الطلب كان ملغياً. إعادة تفعيله سيخصم المنتجات من المخزون مرة أخرى.')),
            SizedBox(height: 12),
            Container(
              padding: EdgeInsets.all(12),
              decoration: BoxDecoration(
                color: Colors.orange[50],
                borderRadius: BorderRadius.circular(8),
                border: Border.all(color: Colors.orange[200]!),
              ),
              child: Row(
                children: [
                  Icon(Icons.remove_circle, color: Colors.orange, size: 20),
                  SizedBox(width: 8),
                  Expanded(
                    child: Text(
                      localizations.getText(
                          '⚠ Products will be deducted from stock', '⚠ سيتم خصم المنتجات من المخزون'),
                      style: TextStyle(fontSize: 13, color: Colors.orange[700], fontWeight: FontWeight.w500),
                    ),
                  ),
                ],
              ),
            ),
            SizedBox(height: 8),
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.blue[50],
                borderRadius: BorderRadius.circular(6),
                border: Border.all(color: Colors.blue[200]!),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text('${order.customerName}',
                      style: TextStyle(fontWeight: FontWeight.bold, fontSize: 13)),
                  Text('${order.products.length} ${localizations.getText("products", "منتجات")}',
                      style: TextStyle(fontSize: 12)),
                  Text(
                      '${localizations.getText("New status", "الحالة الجديدة")}: ${orderProvider.getStatusText(newStatus, localizations)}',
                      style: TextStyle(fontSize: 12, fontWeight: FontWeight.w500)),
                ],
              ),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(),
            child: Text(localizations.getText('Cancel', 'إلغاء')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.of(context).pop();
              _reactivateOrderWithStockDeduction(order, orderProvider, localizations, newStatus);
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.blue, foregroundColor: Colors.white),
            child: Text(localizations.getText('Reactivate Order', 'إعادة تفعيل الطلب')),
          ),
        ],
      ),
    );
  }

  Future<void> _reactivateOrderWithStockDeduction(Order order, OrderProvider orderProvider,
      AppLocalizations localizations, String newStatus) async {
    try {
      showDialog(
        context: context,
        barrierDismissible: false,
        builder: (context) => WillPopScope(
          onWillPop: () async => false,
          child: Center(
            child: Card(
              child: Padding(
                padding: EdgeInsets.all(20),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    CircularProgressIndicator(),
                    SizedBox(height: 16),
                    Text(localizations.getText('Reactivating order...', 'جاري إعادة تفعيل الطلب...')),
                  ],
                ),
              ),
            ),
          ),
        ),
      );

      final success = await orderProvider.reactivateOrderAndDeductStock(order, newStatus);
      if (mounted) Navigator.of(context).pop();

      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Row(
            children: [
              Icon(success ? Icons.check_circle : Icons.error, color: Colors.white),
              SizedBox(width: 8),
              Expanded(
                child: Text(success
                    ? localizations.getText('✓ Order reactivated successfully.', '✓ تم إعادة تفعيل الطلب بنجاح.')
                    : localizations.getText('Error reactivating order', 'خطأ في إعادة تفعيل الطلب')),
              ),
            ],
          ),
          backgroundColor: success ? Colors.green : Colors.red,
          duration: Duration(seconds: 3),
        ));
      }
    } catch (e) {
      if (mounted && Navigator.of(context).canPop()) Navigator.of(context).pop();
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(SnackBar(
          content: Text('${localizations.getText('Error reactivating order', 'خطأ في إعادة تفعيل الطلب')}: $e'),
          backgroundColor: Colors.red,
          duration: Duration(seconds: 3),
        ));
      }
    }
  }

  void _showAutoDeleteConfirmDialog(Order order, OrderProvider orderProvider,
      AppLocalizations localizations) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.getText('Remove from List', 'إزالة من القائمة')),
        content: Text(localizations.getText(
            'This order will be removed from the list but not deleted from the database. You can view it again by enabling "Show completed" orders.',
            'سيتم إزالة هذا الطلب من القائمة ولكن لن يتم حذفه من قاعدة البيانات. يمكنك عرضه مرة أخرى بتفعيل "إظهار المكتملة".')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localizations.getText('Cancel', 'إلغاء')),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              orderProvider.removeOrderFromList(order.id);
              ScaffoldMessenger.of(context).showSnackBar(SnackBar(
                content: Text(localizations.getText('Order removed from list', 'تمت إزالة الطلب من القائمة')),
                backgroundColor: Colors.orange,
              ));
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.orange),
            child: Text(localizations.getText('Remove', 'إزالة')),
          ),
        ],
      ),
    );
  }
}