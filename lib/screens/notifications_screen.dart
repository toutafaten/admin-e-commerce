import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/language_provider.dart';
import '../providers/notification_provider.dart';
import '../utils/app_localizations.dart';
import '../models/notification_model.dart';

class NotificationsScreen extends StatefulWidget {
  final VoidCallback? onBackToDashboard;

  const NotificationsScreen({
    Key? key,
    this.onBackToDashboard,
  }) : super(key: key);

  @override
  _NotificationsScreenState createState() => _NotificationsScreenState();
}

class _NotificationsScreenState extends State<NotificationsScreen> {
  String _selectedFilter = 'all';

  @override
  void initState() {
    super.initState();
    _loadNotifications();
  }

  void _loadNotifications() {
    final notificationProvider = Provider.of<NotificationProvider>(context, listen: false);
    notificationProvider.fetchNotifications();
  }

  List<NotificationModel> _getFilteredNotifications(List<NotificationModel> notifications) {
    if (_selectedFilter == 'all') return notifications;

    NotificationType? filterType;
    switch (_selectedFilter) {
      case 'new_order':
        filterType = NotificationType.newOrder;
        break;
      case 'new_user':
        filterType = NotificationType.newUser;
        break;
      case 'new_message':
        filterType = NotificationType.newMessage;
        break;
      case 'low_stock':
        filterType = NotificationType.lowStock;
        break;
      case 'system':
        filterType = NotificationType.system;
        break;
    }

    if (filterType == null) return notifications;
    return notifications.where((n) => n.type == filterType).toList();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isArabic = languageProvider.isArabic;

    return Scaffold(
      backgroundColor: Colors.grey[50],
      body: Consumer<NotificationProvider>(
        builder: (context, notificationProvider, child) {
          final filteredNotifications = _getFilteredNotifications(notificationProvider.notifications);

          return Column(
            children: [
              _buildHeader(localizations, isArabic, filteredNotifications.length),
              _buildFilterChips(localizations, isArabic),
              Expanded(
                child: notificationProvider.isLoading
                    ? _buildLoadingWidget()
                    : filteredNotifications.isEmpty
                    ? _buildEmptyWidget(localizations, isArabic)
                    : _buildNotificationsList(filteredNotifications, notificationProvider),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildHeader(AppLocalizations localizations, bool isArabic, int count) {
    return Container(
      padding: EdgeInsets.all(20),
      decoration: BoxDecoration(
        gradient: LinearGradient(
          colors: [Color(0xFF667eea), Color(0xFF764ba2)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        borderRadius: BorderRadius.only(
          bottomLeft: Radius.circular(30),
          bottomRight: Radius.circular(30),
        ),
        boxShadow: [
          BoxShadow(
            color: Color(0xFF667eea).withOpacity(0.3),
            blurRadius: 20,
            offset: Offset(0, 10),
          ),
        ],
      ),
      child: SafeArea(
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Row(
              children: [
                if (widget.onBackToDashboard != null)
                  IconButton(
                    onPressed: widget.onBackToDashboard,
                    icon: Icon(Icons.arrow_back, color: Colors.white),
                    tooltip: localizations.getText('Back to Dashboard', 'العودة إلى لوحة التحكم'),
                  ),
                Icon(Icons.notifications_active, color: Colors.white, size: 28),
                SizedBox(width: 12),
                Expanded(
                  child: Text(
                    localizations.getText('Notifications', 'الإشعارات'),
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: 24,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 12, vertical: 6),
                  decoration: BoxDecoration(
                    color: Colors.white.withOpacity(0.2),
                    borderRadius: BorderRadius.circular(15),
                  ),
                  child: Text(
                    '$count',
                    style: TextStyle(
                      color: Colors.white,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ],
            ),
            SizedBox(height: 8),
            Text(
              localizations.getText(
                'Stay updated with new orders and user registrations',
                'ابق على اطلاع بالطلبات الجديدة وتسجيلات المستخدمين',
              ),
              style: TextStyle(
                color: Colors.white.withOpacity(0.9),
                fontSize: 14,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildFilterChips(AppLocalizations localizations, bool isArabic) {
    final filters = [
      {'key': 'all', 'label': isArabic ? 'الكل' : 'All', 'icon': Icons.all_inclusive},
      {'key': 'new_order', 'label': isArabic ? 'طلبات جديدة' : 'New Orders', 'icon': Icons.shopping_cart},
      {'key': 'new_user', 'label': isArabic ? 'مستخدمين جدد' : 'New Users', 'icon': Icons.person_add},
      {'key': 'new_message', 'label': isArabic ? 'رسائل جديدة' : 'New Messages', 'icon': Icons.message},
      {'key': 'low_stock', 'label': isArabic ? 'مخزون منخفض' : 'Low Stock', 'icon': Icons.warning},
      {'key': 'system', 'label': isArabic ? 'النظام' : 'System', 'icon': Icons.info},
    ];

    return Container(
      padding: EdgeInsets.all(16),
      child: SingleChildScrollView(
        scrollDirection: Axis.horizontal,
        child: Row(
          children: filters.map((filter) {
            final isSelected = _selectedFilter == filter['key'];
            return Container(
              margin: EdgeInsets.only(right: 8),
              child: FilterChip(
                selected: isSelected,
                label: Row(
                  mainAxisSize: MainAxisSize.min,
                  children: [
                    Icon(
                      filter['icon'] as IconData,
                      size: 16,
                      color: isSelected ? Colors.white : Colors.grey[600],
                    ),
                    SizedBox(width: 4),
                    Text(
                      filter['label'] as String,
                      style: TextStyle(
                        color: isSelected ? Colors.white : Colors.grey[600],
                      ),
                    ),
                  ],
                ),
                selectedColor: Color(0xFF667eea),
                backgroundColor: Colors.grey[200],
                onSelected: (selected) {
                  setState(() {
                    _selectedFilter = filter['key'] as String;
                  });
                },
              ),
            );
          }).toList(),
        ),
      ),
    );
  }

  Widget _buildLoadingWidget() {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          CircularProgressIndicator(
            valueColor: AlwaysStoppedAnimation<Color>(Color(0xFF667eea)),
          ),
          SizedBox(height: 16),
          Text(
            'Chargement des notifications...',
            style: TextStyle(color: Colors.grey[600]),
          ),
        ],
      ),
    );
  }

  Widget _buildEmptyWidget(AppLocalizations localizations, bool isArabic) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.notifications_none,
            size: 80,
            color: Colors.grey[400],
          ),
          SizedBox(height: 16),
          Text(
            localizations.getText('No notifications found', 'لا توجد إشعارات'),
            style: TextStyle(
              fontSize: 18,
              color: Colors.grey[600],
              fontWeight: FontWeight.w500,
            ),
          ),
          SizedBox(height: 8),
          Text(
            localizations.getText(
              'New notifications will appear here',
              'ستظهر الإشعارات الجديدة هنا',
            ),
            style: TextStyle(color: Colors.grey[500]),
          ),
        ],
      ),
    );
  }

  Widget _buildNotificationsList(List<NotificationModel> notifications, NotificationProvider provider) {
    return RefreshIndicator(
      onRefresh: () async {
        await provider.fetchNotifications();
      },
      child: ListView.builder(
        padding: EdgeInsets.all(16),
        itemCount: notifications.length,
        itemBuilder: (context, index) {
          final notification = notifications[index];
          return _buildNotificationCard(notification, provider);
        },
      ),
    );
  }

  Widget _buildNotificationCard(NotificationModel notification, NotificationProvider provider) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final isArabic = languageProvider.isArabic;
    final language = isArabic ? 'ar' : 'en';

    return Container(
      margin: EdgeInsets.only(bottom: 12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 2),
          ),
        ],
        border: Border.all(
          color: _getTypeColor(notification.type).withOpacity(0.2),
          width: 1,
        ),
      ),
      child: ListTile(
        contentPadding: EdgeInsets.all(16),
        leading: Container(
          width: 50,
          height: 50,
          decoration: BoxDecoration(
            color: _getTypeColor(notification.type).withOpacity(0.1),
            borderRadius: BorderRadius.circular(12),
          ),
          child: Icon(
            _getTypeIcon(notification.type),
            color: _getTypeColor(notification.type),
            size: 24,
          ),
        ),
        title: Text(
          notification.getTitle(language),
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 16,
            color: Colors.grey[800],
          ),
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 8),
            Text(
              notification.getMessage(language),
              style: TextStyle(
                color: Colors.grey[600],
                fontSize: 14,
                height: 1.3,
              ),
            ),
            SizedBox(height: 12),
            Row(
              children: [
                Container(
                  padding: EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                  decoration: BoxDecoration(
                    color: _getTypeColor(notification.type).withOpacity(0.1),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Text(
                    _getTypeLabel(notification.type, isArabic),
                    style: TextStyle(
                      color: _getTypeColor(notification.type),
                      fontSize: 11,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
                if (!notification.isRead)
                  Container(
                    margin: EdgeInsets.only(left: 8),
                    width: 8,
                    height: 8,
                    decoration: BoxDecoration(
                      color: Colors.red,
                      shape: BoxShape.circle,
                    ),
                  ),
                Spacer(),
                Text(
                  _formatDateTime(notification.timestamp),
                  style: TextStyle(
                    color: Colors.grey[500],
                    fontSize: 12,
                  ),
                ),
              ],
            ),
          ],
        ),
        onTap: () => _handleNotificationTap(notification, provider),
      ),
    );
  }

  Color _getTypeColor(NotificationType type) {
    switch (type) {
      case NotificationType.newOrder:
        return Colors.green;
      case NotificationType.newUser:
        return Colors.blue;
      case NotificationType.newMessage:
        return Colors.orange;
      case NotificationType.lowStock:
        return Colors.red;
      case NotificationType.system:
        return Colors.grey;
    }
  }

  IconData _getTypeIcon(NotificationType type) {
    switch (type) {
      case NotificationType.newOrder:
        return Icons.shopping_cart;
      case NotificationType.newUser:
        return Icons.person_add;
      case NotificationType.newMessage:
        return Icons.message;
      case NotificationType.lowStock:
        return Icons.warning;
      case NotificationType.system:
        return Icons.info;
    }
  }

  String _getTypeLabel(NotificationType type, bool isArabic) {
    switch (type) {
      case NotificationType.newOrder:
        return isArabic ? 'طلب جديد' : 'New Order';
      case NotificationType.newUser:
        return isArabic ? 'مستخدم جديد' : 'New User';
      case NotificationType.newMessage:
        return isArabic ? 'رسالة جديدة' : 'New Message';
      case NotificationType.lowStock:
        return isArabic ? 'مخزون منخفض' : 'Low Stock';
      case NotificationType.system:
        return isArabic ? 'النظام' : 'System';
    }
  }

  String _formatDateTime(DateTime dateTime) {
    final now = DateTime.now();
    final difference = now.difference(dateTime);

    if (difference.inMinutes < 1) {
      return 'À l\'instant';
    } else if (difference.inMinutes < 60) {
      return '${difference.inMinutes}m';
    } else if (difference.inHours < 24) {
      return '${difference.inHours}h';
    } else if (difference.inDays < 7) {
      return '${difference.inDays}j';
    } else {
      return '${dateTime.day}/${dateTime.month}/${dateTime.year}';
    }
  }

  void _handleNotificationTap(NotificationModel notification, NotificationProvider provider) {
    // Marquer comme lu
    if (!notification.isRead) {
      provider.markNotificationAsRead(notification.id);
    }

    // Afficher les détails
    _showNotificationDetails(notification);
  }

  void _showNotificationDetails(NotificationModel notification) {
    final languageProvider = Provider.of<LanguageProvider>(context, listen: false);
    final isArabic = languageProvider.isArabic;
    final localizations = AppLocalizations.of(context)!;
    final language = isArabic ? 'ar' : 'en';

    showDialog(
      context: context,
      builder: (context) => Dialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        child: Container(
          constraints: BoxConstraints(
            maxHeight: MediaQuery.of(context).size.height * 0.7,
            maxWidth: MediaQuery.of(context).size.width * 0.9,
          ),
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              // Header
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  color: _getTypeColor(notification.type).withOpacity(0.1),
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(15),
                    topRight: Radius.circular(15),
                  ),
                ),
                child: Row(
                  children: [
                    Icon(_getTypeIcon(notification.type),
                        color: _getTypeColor(notification.type)),
                    SizedBox(width: 8),
                    Expanded(
                      child: Text(
                        notification.getTitle(language),
                        style: TextStyle(
                          fontSize: 18,
                          fontWeight: FontWeight.bold,
                        ),
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                  ],
                ),
              ),
              // Content
              Flexible(
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        notification.getMessage(language),
                        style: TextStyle(fontSize: 16, height: 1.5),
                      ),
                      SizedBox(height: 16),
                      if (notification.relatedId != null) ...[
                        Divider(),
                        SizedBox(height: 8),
                        Text(
                          localizations.getText('Related ID:', 'المعرف المرتبط:'),
                          style: TextStyle(
                            fontWeight: FontWeight.bold,
                            fontSize: 16,
                          ),
                        ),
                        SizedBox(height: 8),
                        Text(
                          notification.relatedId!,
                          style: TextStyle(
                            color: Colors.grey[800],
                            fontFamily: 'monospace',
                          ),
                        ),
                      ],
                      SizedBox(height: 16),
                      Divider(),
                      SizedBox(height: 8),
                      Row(
                        children: [
                          Icon(Icons.access_time, size: 16, color: Colors.grey),
                          SizedBox(width: 4),
                          Text(
                            _formatFullDateTime(notification.timestamp, isArabic),
                            style: TextStyle(
                              color: Colors.grey[600],
                              fontSize: 13,
                            ),
                          ),
                        ],
                      ),
                      if (notification.readAt != null) ...[
                        SizedBox(height: 8),
                        Row(
                          children: [
                            Icon(Icons.done_all, size: 16, color: Colors.green),
                            SizedBox(width: 4),
                            Text(
                              '${localizations.getText('Read at:', 'قرأت في:')} ${_formatFullDateTime(notification.readAt!, isArabic)}',
                              style: TextStyle(
                                color: Colors.grey[600],
                                fontSize: 13,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ],
                  ),
                ),
              ),
              // Actions
              Container(
                padding: EdgeInsets.all(16),
                decoration: BoxDecoration(
                  border: Border(top: BorderSide(color: Colors.grey[300]!)),
                ),
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.end,
                  children: [
                    TextButton(
                      onPressed: () => Navigator.pop(context),
                      child: Text(
                        localizations.getText('Close', 'إغلاق'),
                        style: TextStyle(color: Colors.grey[600]),
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  String _formatFullDateTime(DateTime dateTime, bool isArabic) {
    return '${dateTime.day}/${dateTime.month}/${dateTime.year} ${dateTime.hour.toString().padLeft(2, '0')}:${dateTime.minute.toString().padLeft(2, '0')}';
  }
}