import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'dart:async';
import '../providers/auth_provider.dart';
import '../providers/language_provider.dart';
import '../providers/order_provider_mysql.dart';
import '../providers/product_provider_mysql.dart';
import '../providers/user_provider_mysql.dart';
import '../utils/app_localizations.dart';
import '../widgets/dashboard_drawer.dart';
import '../services/api_service.dart';
import 'products_screen.dart';
import 'orders_screen.dart';
import 'users_screen.dart';
import 'statistics_screen.dart';
import 'messages_screen.dart';
import 'notifications_screen.dart';

// Palette de marque du dashboard (cohérente avec le drawer)
const Color kPrimaryDark = Color(0xFF1E3A8A);
const Color kPrimary = Color(0xFF2563EB);
const Color kPrimaryLight = Color(0xFF3B82F6);
const Color kBg = Color(0xFFF3F5FB);

class DashboardScreen extends StatefulWidget {
  @override
  _DashboardScreenState createState() => _DashboardScreenState();
}

class _DashboardScreenState extends State<DashboardScreen> {
  int _selectedIndex = 0;
  final GlobalKey<ScaffoldState> _scaffoldKey = GlobalKey<ScaffoldState>();

  // Variables pour les notifications MySQL
  int _unreadOrdersCount = 0;
  int _unreadUsersCount = 0;
  int _unreadMessagesCount = 0;
  int _totalUnreadCount = 0;

  Timer? _notificationTimer;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false).fetchProducts();
      Provider.of<OrderProvider>(context, listen: false).fetchOrders();
      Provider.of<UserProvider>(context, listen: false).fetchUsers();

      // Charger les notifications
      _loadNotificationCounts();

      // Rafraîchir les compteurs toutes les 30 secondes
      _notificationTimer = Timer.periodic(Duration(seconds: 30), (timer) {
        if (mounted) {
          _loadNotificationCounts();
        }
      });
    });
  }

  // Charger les compteurs de notifications depuis MySQL
  Future<void> _loadNotificationCounts() async {
    try {
      final response = await ApiService.getNotificationCounts();

      if (response['success'] && mounted) {
        final counts = response['data'];
        setState(() {
          _unreadOrdersCount = counts['new_order'] ?? 0;
          _unreadUsersCount = counts['new_user'] ?? 0;
          _unreadMessagesCount = counts['new_message'] ?? 0;
          _totalUnreadCount = counts['total'] ?? 0;
        });

        debugPrint('📊 Notification counts updated:');
        debugPrint('   Orders: $_unreadOrdersCount');
        debugPrint('   Users: $_unreadUsersCount');
        debugPrint('   Messages: $_unreadMessagesCount');
        debugPrint('   Total: $_totalUnreadCount');
      }
    } catch (e) {
      debugPrint('❌ Error loading notification counts: $e');
    }
  }

  @override
  void dispose() {
    _notificationTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context);
    if (localizations == null) {
      return const Scaffold(
        body: Center(child: CircularProgressIndicator()),
      );
    }

    return Consumer3<ProductProvider, OrderProvider, UserProvider>(
      builder: (context, productProvider, orderProvider, userProvider, child) {
        List<Widget> screens = [
          _buildHomeScreen(
            productProvider,
            orderProvider,
            userProvider,
            localizations,
          ),
          ProductsScreen(),
          OrdersScreen(),
          UsersScreen(
            onNavigateToPage: (index) {
              setState(() => _selectedIndex = index);
            },
          ),
          MessagesScreen(),
        ];

        return Directionality(
          textDirection: languageProvider.isArabic ? TextDirection.rtl : TextDirection.ltr,
          child: Scaffold(
            key: _scaffoldKey,
            backgroundColor: kBg,
            extendBodyBehindAppBar: false,
            appBar: PreferredSize(
              preferredSize: const Size.fromHeight(64),
              child: Container(
                decoration: const BoxDecoration(
                  gradient: LinearGradient(
                    begin: Alignment.centerLeft,
                    end: Alignment.centerRight,
                    colors: [kPrimaryDark, kPrimary],
                  ),
                  boxShadow: [
                    BoxShadow(
                      color: Color(0x1A000000),
                      blurRadius: 12,
                      offset: Offset(0, 4),
                    ),
                  ],
                ),
                child: AppBar(
                  title: Text(
                    _getTitle(_selectedIndex, localizations),
                    style: const TextStyle(fontWeight: FontWeight.w700, color: Colors.white, fontSize: 19),
                  ),
                  backgroundColor: Colors.transparent,
                  elevation: 0,
                  actions: [
                    // Language Selector
                    Container(
                      margin: const EdgeInsets.symmetric(horizontal: 6, vertical: 12),
                      padding: const EdgeInsets.symmetric(horizontal: 6),
                      decoration: BoxDecoration(
                        color: Colors.white.withOpacity(0.15),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: DropdownButton<String>(
                        value: languageProvider.locale.languageCode,
                        underline: SizedBox(),
                        dropdownColor: kPrimary,
                        icon: Icon(Icons.language_rounded, color: Colors.white, size: 20),
                        style: const TextStyle(color: Colors.white),
                        items: [
                          DropdownMenuItem(
                            value: 'en',
                            child: Text('EN', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          ),
                          DropdownMenuItem(
                            value: 'ar',
                            child: Text('AR', style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600)),
                          ),
                        ],
                        onChanged: (value) {
                          if (value != null) {
                            languageProvider.changeLanguage(value);
                          }
                        },
                      ),
                    ),
                    _buildNotificationWidget(localizations),
                    Container(
                      margin: const EdgeInsets.only(right: 8, left: 4),
                      child: IconButton(
                        onPressed: () => _showLogoutDialog(context),
                        icon: Icon(Icons.logout_rounded, color: Colors.white),
                        tooltip: localizations.logout,
                      ),
                    ),
                  ],
                ),
              ),
            ),
            drawer: MediaQuery.of(context).size.width < 1200
                ? DashboardDrawer(
              selectedIndex: _selectedIndex,
              onItemSelected: (index) {
                setState(() => _selectedIndex = index);
                Navigator.pop(context);
              },
            )
                : null,
            body: Row(
              children: [
                if (MediaQuery.of(context).size.width >= 1200)
                  Container(
                    width: 280,
                    child: DashboardDrawer(
                      selectedIndex: _selectedIndex,
                      onItemSelected: (index) {
                        setState(() => _selectedIndex = index);
                      },
                    ),
                  ),
                Expanded(
                  child: IndexedStack(
                    index: _selectedIndex,
                    children: screens,
                  ),
                ),
              ],
            ),
          ),
        );
      },
    );
  }

  Widget _buildNotificationWidget(AppLocalizations localizations) {
    return Stack(
      clipBehavior: Clip.none,
      children: [
        IconButton(
          onPressed: () => _navigateToNotifications(),
          icon: Icon(Icons.notifications_none_rounded, color: Colors.white),
          tooltip: localizations.getText('Notifications', 'الإشعارات'),
        ),
        if (_totalUnreadCount > 0)
          Positioned(
            right: 6,
            top: 6,
            child: Container(
              padding: EdgeInsets.all(4),
              decoration: BoxDecoration(
                color: Colors.redAccent,
                shape: BoxShape.circle,
                border: Border.all(color: kPrimaryDark, width: 1.5),
              ),
              constraints: BoxConstraints(
                minWidth: 17,
                minHeight: 17,
              ),
              child: Text(
                _totalUnreadCount > 99 ? '99+' : '$_totalUnreadCount',
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 9,
                  fontWeight: FontWeight.bold,
                ),
                textAlign: TextAlign.center,
              ),
            ),
          ),
      ],
    );
  }

  void _navigateToNotifications() async {
    // Marquer toutes les notifications comme lues
    await _markAllNotificationsAsRead();

    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => NotificationsScreen(
          onBackToDashboard: () {
            Navigator.of(context).pop();
            _loadNotificationCounts(); // Recharger après retour
          },
        ),
      ),
    );
  }

  Future<void> _markAllNotificationsAsRead() async {
    try {
      final response = await ApiService.markAllNotificationsAsRead();

      if (response['success']) {
        debugPrint('✅ ${response['data']['count']} notifications marquées comme lues');

        // Recharger les compteurs
        await _loadNotificationCounts();

        if (mounted) {
          ScaffoldMessenger.of(context).showSnackBar(
            SnackBar(
              content: Text(
                '${response['data']['count']} notification(s) marquée(s) comme vue(s)',
                style: TextStyle(color: Colors.white),
              ),
              backgroundColor: Colors.green[600],
              duration: Duration(seconds: 2),
              behavior: SnackBarBehavior.floating,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            ),
          );
        }
      }
    } catch (e) {
      debugPrint('❌ Erreur lors de la mise à jour des notifications: $e');
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text('Erreur lors de la mise à jour des notifications'),
            backgroundColor: Colors.red,
            duration: Duration(seconds: 3),
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
          ),
        );
      }
    }
  }

  Widget _buildHomeScreen(
      ProductProvider productProvider,
      OrderProvider orderProvider,
      UserProvider userProvider,
      AppLocalizations localizations,
      ) {
    return Container(
      color: kBg,
      child: SingleChildScrollView(
        padding: EdgeInsets.all(20),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // Bannière d'accueil en dégradé
            _buildWelcomeBanner(localizations),
            SizedBox(height: 20),

            // Chips de notifications
            if (_unreadOrdersCount > 0 || _unreadUsersCount > 0 || _unreadMessagesCount > 0)
              _buildNotificationChips(localizations),

            SizedBox(height: 8),
            Text(
              localizations.getText('QUICK ACCESS', 'الوصول السريع'),
              style: TextStyle(
                fontSize: 12,
                fontWeight: FontWeight.w700,
                color: Colors.grey[500],
                letterSpacing: 1.2,
              ),
            ),
            SizedBox(height: 12),

            // Main Menu Grid
            LayoutBuilder(
              builder: (context, constraints) {
                final double width = constraints.maxWidth;

                // Nombre de colonnes selon la largeur disponible
                int crossAxisCount = 2;
                if (width > 1400) {
                  crossAxisCount = 5;
                } else if (width > 1200) {
                  crossAxisCount = 4;
                } else if (width > 800) {
                  crossAxisCount = 3;
                } else if (width > 600) {
                  crossAxisCount = 2;
                } else {
                  crossAxisCount = 2; // téléphone : 2 colonnes
                }

                // Espacement adaptatif (plus petit sur téléphone)
                final bool isMobile = width < 380;
                final double spacing = width < 600 ? 12 : 16;

                // Ratio largeur/hauteur adapté : une carte plus "carrée"
                // laisse assez de place au contenu (icône + titre + sous-titre)
                // sur les petits écrans, ce qui évite l'overflow en bas.
                double childAspectRatio;
                if (width < 360) {
                  childAspectRatio = 0.95;
                } else if (width < 600) {
                  childAspectRatio = 1.02;
                } else if (width < 900) {
                  childAspectRatio = 1.1;
                } else {
                  childAspectRatio = 1.15;
                }

                return GridView.count(
                  crossAxisCount: crossAxisCount,
                  shrinkWrap: true,
                  physics: NeverScrollableScrollPhysics(),
                  childAspectRatio: childAspectRatio,
                  crossAxisSpacing: spacing,
                  mainAxisSpacing: spacing,
                  children: [
                    // Stock/Products
                    _buildMenuTile(
                      title: localizations.products,
                      subtitle: '${productProvider.totalProducts} ${localizations.getText('Items', 'عنصر')}',
                      icon: Icons.inventory_2_rounded,
                      gradientColors: [Color(0xFF8B5CF6), Color(0xFF6D28D9)],
                      onTap: () => setState(() => _selectedIndex = 1),
                      isMobile: isMobile,
                    ),

                    // Orders - avec badge de notification
                    _buildMenuTile(
                      title: localizations.getText('Orders', 'الطلبات'),
                      subtitle: '${orderProvider.orders.length} ${localizations.getText('Orders', 'طلب')}',
                      icon: Icons.shopping_cart_rounded,
                      gradientColors: [Color(0xFFFB923C), Color(0xFFEA580C)],
                      onTap: () => setState(() => _selectedIndex = 2),
                      hasNotification: _unreadOrdersCount > 0,
                      notificationCount: _unreadOrdersCount,
                      isMobile: isMobile,
                    ),

                    // Users/Clients - avec badge de notification
                    _buildMenuTile(
                      title: localizations.getText('Users', 'العملاء'),
                      subtitle: '${userProvider.totalUsers} ${localizations.getText('Users', 'مستخدم')}',
                      icon: Icons.people_alt_rounded,
                      gradientColors: [Color(0xFF3B82F6), Color(0xFF1D4ED8)],
                      onTap: () => setState(() => _selectedIndex = 3),
                      hasNotification: _unreadUsersCount > 0,
                      notificationCount: _unreadUsersCount,
                      isMobile: isMobile,
                    ),

                    // Messages/Notifications - avec badge de notification
                    _buildMenuTile(
                      title: localizations.getText('Messages', 'الرسائل'),
                      subtitle: localizations.getText('Send notifications', 'إرسال الإشعارات'),
                      icon: Icons.chat_bubble_rounded,
                      gradientColors: [Color(0xFF2DD4BF), Color(0xFF0D9488)],
                      onTap: () => setState(() => _selectedIndex = 4),
                      hasNotification: _unreadMessagesCount > 0,
                      notificationCount: _unreadMessagesCount,
                      isMobile: isMobile,
                    ),

                    // Statistics
                    _buildMenuTile(
                      title: localizations.getText('Statistics', 'الإحصائيات'),
                      subtitle: localizations.getText('View reports', 'عرض التقارير'),
                      icon: Icons.insights_rounded,
                      gradientColors: [Color(0xFF34D399), Color(0xFF059669)],
                      onTap: () => _showStatisticsDialog(),
                      isMobile: isMobile,
                    ),

                    // Notifications Center
                    _buildMenuTile(
                      title: localizations.getText('Notifications', 'الإشعارات'),
                      subtitle: '$_totalUnreadCount ${localizations.getText('Unread', 'غير مقروء')}',
                      icon: Icons.notifications_active_rounded,
                      gradientColors: [Color(0xFFF87171), Color(0xFFDC2626)],
                      onTap: () => _navigateToNotifications(),
                      hasNotification: _totalUnreadCount > 0,
                      notificationCount: _totalUnreadCount,
                      isMobile: isMobile,
                    ),
                  ],
                );
              },
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildWelcomeBanner(AppLocalizations localizations) {
    final hour = DateTime.now().hour;
    String greeting;
    if (hour < 12) {
      greeting = localizations.getText('Good morning 👋', 'صباح الخير 👋');
    } else if (hour < 18) {
      greeting = localizations.getText('Good afternoon 👋', 'مساء الخير 👋');
    } else {
      greeting = localizations.getText('Good evening 👋', 'مساء الخير 👋');
    }

    return Container(
      width: double.infinity,
      padding: EdgeInsets.all(24),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [kPrimaryDark, kPrimary, kPrimaryLight],
        ),
        borderRadius: BorderRadius.circular(24),
        boxShadow: [
          BoxShadow(
            color: kPrimary.withOpacity(0.35),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: Stack(
        children: [
          Positioned(
            right: -20,
            top: -30,
            child: Icon(Icons.blur_circular, size: 140, color: Colors.white.withOpacity(0.06)),
          ),
          Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                greeting,
                style: TextStyle(
                  color: Colors.white.withOpacity(0.85),
                  fontSize: 14,
                  fontWeight: FontWeight.w500,
                ),
              ),
              SizedBox(height: 6),
              Text(
                localizations.getText('ADMIN DASHBOARD', 'لوحة التحكم الإدارية'),
                style: TextStyle(
                  fontSize: 24,
                  fontWeight: FontWeight.bold,
                  color: Colors.white,
                  letterSpacing: 0.3,
                ),
              ),
              SizedBox(height: 4),
              Text(
                localizations.getText(
                  'Here\'s what\'s happening with your store today.',
                  'إليك ما يحدث في متجرك اليوم.',
                ),
                style: TextStyle(
                  fontSize: 13,
                  color: Colors.white.withOpacity(0.75),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationChips(AppLocalizations localizations) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 16),
      child: Wrap(
        spacing: 8,
        runSpacing: 8,
        children: [
          if (_unreadOrdersCount > 0)
            _buildChip(
              icon: Icons.shopping_cart_rounded,
              text: '$_unreadOrdersCount ${localizations.getText('new order(s)', 'طلب(ات) جديدة')}',
              color: Color(0xFFEA580C),
            ),
          if (_unreadUsersCount > 0)
            _buildChip(
              icon: Icons.person_add_alt_1_rounded,
              text: '$_unreadUsersCount ${localizations.getText('new user(s)', 'مستخدم(ين) جدد')}',
              color: Color(0xFF1D4ED8),
            ),
          if (_unreadMessagesCount > 0)
            _buildChip(
              icon: Icons.chat_bubble_rounded,
              text: '$_unreadMessagesCount ${localizations.getText('new message(s)', 'رسالة(ائل) جديدة')}',
              color: Color(0xFF0D9488),
            ),
          if (_totalUnreadCount > 0)
            _buildChip(
              icon: Icons.notifications_active_rounded,
              text: '$_totalUnreadCount ${localizations.getText('total notification(s)', 'إشعار(ات) إجمالي')}',
              color: Color(0xFFDC2626),
            ),
        ],
      ),
    );
  }

  Widget _buildChip({required IconData icon, required String text, required Color color}) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 12, vertical: 7),
      decoration: BoxDecoration(
        color: color.withOpacity(0.1),
        borderRadius: BorderRadius.circular(20),
        border: Border.all(color: color.withOpacity(0.25)),
      ),
      child: Row(
        mainAxisSize: MainAxisSize.min,
        children: [
          Icon(icon, color: color, size: 14),
          SizedBox(width: 6),
          Text(
            text,
            style: TextStyle(
              color: color,
              fontWeight: FontWeight.w700,
              fontSize: 11,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMenuTile({
    required String title,
    required String subtitle,
    required IconData icon,
    required List<Color> gradientColors,
    required VoidCallback onTap,
    bool hasNotification = false,
    int notificationCount = 0,
    bool isMobile = false,
  }) {
    return Material(
      color: Colors.transparent,
      borderRadius: BorderRadius.circular(20),
      child: InkWell(
        borderRadius: BorderRadius.circular(20),
        onTap: onTap,
        child: Container(
          decoration: BoxDecoration(
            gradient: LinearGradient(
              begin: Alignment.topLeft,
              end: Alignment.bottomRight,
              colors: gradientColors,
            ),
            borderRadius: BorderRadius.circular(20),
            boxShadow: [
              BoxShadow(
                color: gradientColors.last.withOpacity(0.35),
                blurRadius: 16,
                offset: Offset(0, 8),
              ),
            ],
          ),
          // LayoutBuilder pour adapter finement le contenu à la taille
          // réelle de la carte et empêcher tout débordement (overflow).
          child: LayoutBuilder(
            builder: (context, constraints) {
              final double cardWidth = constraints.maxWidth;
              final bool compact = isMobile || cardWidth < 160;

              final double padding = compact ? 12 : 18;
              final double iconBoxPadding = compact ? 7 : 10;
              final double iconSize = compact ? 20 : 26;
              final double bgIconSize = compact ? 60 : 90;
              final double titleSize = compact ? 13 : 16;
              final double subtitleSize = compact ? 10.5 : 12;
              final double gapMid = compact ? 6 : 8;
              final double gapSmall = compact ? 2 : 4;

              return Stack(
                fit: StackFit.expand,
                children: [
                  Positioned(
                    right: -16,
                    bottom: -16,
                    child: Icon(icon, size: bgIconSize, color: Colors.white.withOpacity(0.12)),
                  ),
                  Padding(
                    padding: EdgeInsets.all(padding),
                    child: Column(
                      mainAxisSize: MainAxisSize.max,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        Container(
                          padding: EdgeInsets.all(iconBoxPadding),
                          decoration: BoxDecoration(
                            color: Colors.white.withOpacity(0.2),
                            borderRadius: BorderRadius.circular(14),
                          ),
                          child: Icon(
                            icon,
                            color: Colors.white,
                            size: iconSize,
                          ),
                        ),
                        Column(
                          mainAxisSize: MainAxisSize.min,
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            SizedBox(height: gapMid),
                            Text(
                              title,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white,
                                fontSize: titleSize,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                            SizedBox(height: gapSmall),
                            Text(
                              subtitle,
                              maxLines: 1,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: Colors.white.withOpacity(0.85),
                                fontSize: subtitleSize,
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                  // Badge de notification sur le tile
                  if (hasNotification && notificationCount > 0)
                    Positioned(
                      right: 10,
                      top: 10,
                      child: Container(
                        padding: EdgeInsets.all(6),
                        decoration: BoxDecoration(
                          color: Colors.white,
                          borderRadius: BorderRadius.circular(12),
                          boxShadow: [
                            BoxShadow(
                              color: Colors.black.withOpacity(0.15),
                              blurRadius: 6,
                            ),
                          ],
                        ),
                        constraints: BoxConstraints(
                          minWidth: 22,
                          minHeight: 22,
                        ),
                        child: Text(
                          notificationCount > 99 ? '99+' : '$notificationCount',
                          style: TextStyle(
                            color: gradientColors.last,
                            fontSize: 11,
                            fontWeight: FontWeight.bold,
                          ),
                          textAlign: TextAlign.center,
                        ),
                      ),
                    ),
                ],
              );
            },
          ),
        ),
      ),
    );
  }

  void _showStatisticsDialog() {
    Navigator.of(context).push(
      MaterialPageRoute(
        builder: (context) => StatisticsScreen(),
      ),
    );
  }

  String _getTitle(int index, AppLocalizations localizations) {
    switch (index) {
      case 0:
        return localizations.dashboard;
      case 1:
        return localizations.products;
      case 2:
        return localizations.getText('Orders', 'الطلبات');
      case 3:
        return localizations.getText('Users', 'المستخدمين');
      case 4:
        return localizations.getText('Messages', 'الرسائل');
      default:
        return localizations.dashboard;
    }
  }

  void _showLogoutDialog(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(16)),
        title: Row(
          children: [
            Container(
              padding: EdgeInsets.all(8),
              decoration: BoxDecoration(
                color: Colors.red[50],
                borderRadius: BorderRadius.circular(10),
              ),
              child: Icon(Icons.logout_rounded, color: Colors.red[600]),
            ),
            SizedBox(width: 12),
            Text(
              localizations.logout,
              style: TextStyle(color: Colors.black87, fontWeight: FontWeight.w700),
            ),
          ],
        ),
        content: Text(
          localizations.getText(
              'Are you sure you want to logout?',
              'هل أنت متأكد أنك تريد تسجيل الخروج؟'
          ),
          style: TextStyle(color: Colors.grey[700]),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              localizations.no,
              style: TextStyle(color: Colors.grey[600], fontWeight: FontWeight.w600),
            ),
          ),
          ElevatedButton(
            onPressed: () {
              Navigator.pop(context);
              Provider.of<AuthProvider>(context, listen: false).signOut();
            },
            style: ElevatedButton.styleFrom(
              backgroundColor: Colors.red[600],
              elevation: 0,
              shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
            ),
            child: Text(
              localizations.yes,
              style: TextStyle(color: Colors.white, fontWeight: FontWeight.w600),
            ),
          ),
        ],
      ),
    );
  }
}