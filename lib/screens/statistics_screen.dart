import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/order_provider_mysql.dart';
import '../providers/product_provider_mysql.dart';
import '../providers/user_provider_mysql.dart';

class StatisticsScreen extends StatefulWidget {
  const StatisticsScreen({Key? key}) : super(key: key);

  @override
  State<StatisticsScreen> createState() => _StatisticsScreenState();
}

class _StatisticsScreenState extends State<StatisticsScreen> {
  bool _isLoading = true;

  @override
  void initState() {
    super.initState();
    _loadData();
  }

  Future<void> _loadData() async {
    setState(() => _isLoading = true);

    try {
      final orderProvider = Provider.of<OrderProvider>(context, listen: false);
      final userProvider = Provider.of<UserProvider>(context, listen: false);
      final productProvider = Provider.of<ProductProvider>(context, listen: false);

      await Future.wait([
        orderProvider.fetchOrders(),
        userProvider.fetchUsers(),
        productProvider.fetchProducts(),
      ]);
    } catch (e) {
      debugPrint('Error loading statistics data: $e');
    } finally {
      setState(() => _isLoading = false);
    }
  }

  String _getText(String en, String ar) {
    final isArabic = Localizations.localeOf(context).languageCode == 'ar';
    return isArabic ? ar : en;
  }

  @override
  Widget build(BuildContext context) {
    if (_isLoading) {
      return Scaffold(
        appBar: AppBar(
          title: Text(_getText('Statistics', 'الإحصائيات')),
        ),
        body: const Center(child: CircularProgressIndicator()),
      );
    }

    return Scaffold(
      appBar: AppBar(
        title: Text(
          _getText('Statistics', 'الإحصائيات'),
          style: const TextStyle(fontWeight: FontWeight.bold),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.refresh),
            onPressed: _loadData,
            tooltip: _getText('Refresh', 'تحديث'),
          ),
        ],
      ),
      body: RefreshIndicator(
        onRefresh: _loadData,
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Vue d'ensemble
              _buildOverviewSection(context),
              const SizedBox(height: 24),

              // Statistiques des commandes
              _buildOrdersSection(context),
              const SizedBox(height: 24),

              // Statistiques des utilisateurs
              _buildUsersSection(context),
              const SizedBox(height: 24),

              // Statistiques des produits
              _buildProductsSection(context),
              const SizedBox(height: 24),

              // Analyses détaillées
              _buildDetailedAnalysisSection(context),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildOverviewSection(BuildContext context) {
    return Consumer3<OrderProvider, UserProvider, ProductProvider>(
      builder: (context, orderProvider, userProvider, productProvider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getText('Overview', 'نظرة عامة'),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Row(
                  children: [
                    Expanded(
                      child: _buildOverviewCard(
                        context,
                        _getText('Total Orders', 'إجمالي الطلبات'),
                        orderProvider.totalOrders.toString(),
                        Icons.shopping_cart,
                        Colors.blue,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildOverviewCard(
                        context,
                        _getText('Total Users', 'إجمالي المستخدمين'),
                        userProvider.totalUsers.toString(),
                        Icons.people,
                        Colors.green,
                      ),
                    ),
                  ],
                ),
                const SizedBox(height: 8),
                Row(
                  children: [
                    Expanded(
                      child: _buildOverviewCard(
                        context,
                        _getText('Total Products', 'إجمالي المنتجات'),
                        productProvider.totalProducts.toString(),
                        Icons.inventory,
                        Colors.orange,
                      ),
                    ),
                    const SizedBox(width: 8),
                    Expanded(
                      child: _buildOverviewCard(
                        context,
                        _getText('Total Sales', 'إجمالي المبيعات'),
                        '${orderProvider.getTotalSales().toStringAsFixed(2)} دج',
                        Icons.attach_money,
                        Colors.purple,
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildOverviewCard(BuildContext context, String title, String value,
      IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: color.withOpacity(0.3)),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(height: 8),
          Text(
            value,
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(
            title,
            style: Theme.of(context).textTheme.bodySmall?.copyWith(
              color: Colors.grey[600],
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ],
      ),
    );
  }

  Widget _buildOrdersSection(BuildContext context) {
    return Consumer<OrderProvider>(
      builder: (context, orderProvider, child) {
        final pendingOrders = orderProvider.getOrdersByStatus('pending');
        final confirmedOrders = orderProvider.getOrdersByStatus('confirmed');
        final deliveredOrders = orderProvider.getOrdersByStatus('delivered');
        final cancelledOrders = orderProvider.getOrdersByStatus('cancelled');

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getText('Orders Statistics', 'إحصائيات الطلبات'),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildStatusRow(
                  context,
                  _getText('Pending', 'قيد الانتظار'),
                  pendingOrders.length,
                  Colors.orange,
                ),
                _buildStatusRow(
                  context,
                  _getText('Confirmed', 'مؤكد'),
                  confirmedOrders.length,
                  Colors.blue,
                ),
                _buildStatusRow(
                  context,
                  _getText('Delivered', 'تم التسليم'),
                  deliveredOrders.length,
                  Colors.green,
                ),
                _buildStatusRow(
                  context,
                  _getText('Cancelled', 'ملغى'),
                  cancelledOrders.length,
                  Colors.red,
                ),
                const Divider(),
                ListTile(
                  leading: const Icon(Icons.monetization_on, color: Colors.purple),
                  title: Text(_getText('Average Order Value', 'متوسط قيمة الطلب')),
                  trailing: Text(
                    '${_calculateAverageOrderValue(orderProvider).toStringAsFixed(2)} دج',
                    style: const TextStyle(fontWeight: FontWeight.bold),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildStatusRow(BuildContext context, String status, int count, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4),
      child: Row(
        children: [
          Container(
            width: 12,
            height: 12,
            decoration: BoxDecoration(
              color: color,
              shape: BoxShape.circle,
            ),
          ),
          const SizedBox(width: 12),
          Expanded(child: Text(status)),
          Text(
            count.toString(),
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildUsersSection(BuildContext context) {
    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        final wilayaStats = userProvider.getUsersCountByWilaya();
        final topWilayas = wilayaStats.entries.toList()
          ..sort((a, b) => b.value.compareTo(a.value));

        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getText('Users Statistics', 'إحصائيات المستخدمين'),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                Text(
                  _getText('Top Wilayas', 'أهم الولايات'),
                  style: Theme.of(context).textTheme.titleMedium?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 8),
                ...topWilayas.take(5).map((entry) => Padding(
                  padding: const EdgeInsets.symmetric(vertical: 2),
                  child: Row(
                    children: [
                      Expanded(child: Text(entry.key)),
                      Text(
                        entry.value.toString(),
                        style: const TextStyle(fontWeight: FontWeight.bold),
                      ),
                    ],
                  ),
                )).toList(),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildGenderCard(BuildContext context, String title, int count,
      IconData icon, Color color) {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(8),
      ),
      child: Column(
        children: [
          Icon(icon, color: color, size: 32),
          const SizedBox(height: 8),
          Text(
            count.toString(),
            style: Theme.of(context).textTheme.titleLarge?.copyWith(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
          Text(title, style: TextStyle(color: color)),
        ],
      ),
    );
  }

  Widget _buildProductsSection(BuildContext context) {
    return Consumer<ProductProvider>(
      builder: (context, productProvider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getText('Products Statistics', 'إحصائيات المنتجات'),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                ListTile(
                  leading: const Icon(Icons.inventory, color: Colors.blue),
                  title: Text(_getText('Available Products', 'المنتجات المتاحة')),
                  trailing: Text(
                    productProvider.availableProducts.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.blue),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.warning, color: Colors.orange),
                  title: Text(_getText('Low Stock Products', 'المنتجات قليلة المخزون')),
                  trailing: Text(
                    productProvider.lowStockProducts.length.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.orange),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.remove_circle, color: Colors.red),
                  title: Text(_getText('Out of Stock', 'نفدت من المخزون')),
                  trailing: Text(
                    productProvider.outOfStockProducts.length.toString(),
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.red),
                  ),
                ),
                ListTile(
                  leading: const Icon(Icons.account_balance_wallet, color: Colors.green),
                  title: Text(_getText('Total Stock Value', 'إجمالي قيمة المخزون')),
                  trailing: Text(
                    '${productProvider.totalStockValue.toStringAsFixed(2)} دج',
                    style: const TextStyle(fontWeight: FontWeight.bold, color: Colors.green),
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildDetailedAnalysisSection(BuildContext context) {
    return Consumer3<OrderProvider, UserProvider, ProductProvider>(
      builder: (context, orderProvider, userProvider, productProvider, child) {
        return Card(
          child: Padding(
            padding: const EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _getText('Detailed Analysis', 'تحليل مفصل'),
                  style: Theme.of(context).textTheme.headlineSmall?.copyWith(
                    fontWeight: FontWeight.bold,
                  ),
                ),
                const SizedBox(height: 16),
                _buildAnalysisItem(
                  context,
                  _getText('Conversion Rate', 'معدل التحويل'),
                  '${_calculateConversionRate(orderProvider, userProvider).toStringAsFixed(1)}%',
                  Icons.trending_up,
                  Colors.blue,
                ),
                _buildAnalysisItem(
                  context,
                  _getText('Average Products per Order', 'متوسط المنتجات لكل طلب'),
                  _calculateAverageProductsPerOrder(orderProvider).toStringAsFixed(1),
                  Icons.shopping_basket,
                  Colors.green,
                ),
                _buildAnalysisItem(
                  context,
                  _getText('Most Active Users', 'أكثر المستخدمين نشاطا'),
                  userProvider.getUsersWithMostFavorites(limit: 1).isNotEmpty
                      ? userProvider.getUsersWithMostFavorites(limit: 1).first.getDisplayName()
                      : _getText('No data', 'لا توجد بيانات'),
                  Icons.star,
                  Colors.orange,
                ),
                _buildAnalysisItem(
                  context,
                  _getText('Product Efficiency', 'كفاءة المنتج'),
                  '${_calculateProductEfficiency(productProvider).toStringAsFixed(1)}%',
                  Icons.analytics,
                  Colors.purple,
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildAnalysisItem(BuildContext context, String title, String value,
      IconData icon, Color color) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 8),
      child: Row(
        children: [
          Icon(icon, color: color, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Text(
              title,
              style: Theme.of(context).textTheme.bodyMedium,
            ),
          ),
          Text(
            value,
            style: TextStyle(
              fontWeight: FontWeight.bold,
              color: color,
            ),
          ),
        ],
      ),
    );
  }

  // Méthodes de calcul des statistiques
  double _calculateAverageOrderValue(OrderProvider orderProvider) {
    if (orderProvider.orders.isEmpty) return 0.0;
    return orderProvider.getTotalSales() / orderProvider.orders.length;
  }

  double _calculateConversionRate(OrderProvider orderProvider, UserProvider userProvider) {
    if (userProvider.totalUsers == 0) return 0.0;
    final completedOrders = orderProvider.getOrdersByStatus('delivered').length;
    return (completedOrders / userProvider.totalUsers) * 100;
  }

  double _calculateAverageProductsPerOrder(OrderProvider orderProvider) {
    if (orderProvider.orders.isEmpty) return 0.0;
    final totalProducts = orderProvider.orders.fold<int>(
        0,
            (sum, order) => sum + order.products.length
    );
    return totalProducts / orderProvider.orders.length;
  }

  double _calculateProductEfficiency(ProductProvider productProvider) {
    if (productProvider.totalProducts == 0) return 0.0;
    return (productProvider.availableProducts / productProvider.totalProducts) * 100;
  }
}