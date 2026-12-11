import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/message_provider.dart';
import '../providers/language_provider.dart';
import '../providers/user_provider_mysql.dart';
import '../providers/auth_provider.dart';
import '../models/message_model.dart';
import '../utils/app_localizations.dart';

class MessagesScreen extends StatefulWidget {
  @override
  _MessagesScreenState createState() => _MessagesScreenState();
}

class _MessagesScreenState extends State<MessagesScreen> with SingleTickerProviderStateMixin {
  late TabController _tabController;
  final TextEditingController _titleController = TextEditingController();
  final TextEditingController _contentController = TextEditingController();
  final TextEditingController _titleArController = TextEditingController();
  final TextEditingController _contentArController = TextEditingController();
  final TextEditingController _searchController = TextEditingController();

  MessageType _selectedType = MessageType.general;
  MessagePriority _selectedPriority = MessagePriority.normal;
  List<String> _selectedUsers = [];
  bool _sendToAll = true;
  String _searchQuery = '';
  String _filterStatus = 'all'; // all, read, unread

  @override
  void initState() {
    super.initState();
    _tabController = TabController(length: 2, vsync: this);
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<MessageProvider>(context, listen: false).fetchMessages();
    });
  }

  @override
  void dispose() {
    _tabController.dispose();
    _titleController.dispose();
    _contentController.dispose();
    _titleArController.dispose();
    _contentArController.dispose();
    _searchController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Directionality(
      textDirection: languageProvider.isArabic ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.grey[50],
        body: Column(
          children: [
            // Header avec onglets - Responsive
            Container(
              color: Colors.white,
              child: TabBar(
                controller: _tabController,
                labelColor: Colors.blue[600],
                unselectedLabelColor: Colors.grey[600],
                indicatorColor: Colors.blue[600],
                labelStyle: TextStyle(fontSize: isSmallScreen ? 12 : 14),
                tabs: [
                  Tab(
                    icon: Icon(Icons.add_circle_outline, size: isSmallScreen ? 20 : 24),
                    text: localizations.getText('New Message', 'رسالة جديدة'),
                  ),
                  Tab(
                    icon: Stack(
                      children: [
                        Icon(Icons.list_alt, size: isSmallScreen ? 20 : 24),
                        Consumer<MessageProvider>(
                          builder: (context, messageProvider, child) {
                            final unreadCount = messageProvider.unreadCount;
                            if (unreadCount > 0) {
                              return Positioned(
                                right: 0,
                                top: 0,
                                child: Container(
                                  padding: EdgeInsets.all(2),
                                  decoration: BoxDecoration(
                                    color: Colors.red,
                                    borderRadius: BorderRadius.circular(10),
                                  ),
                                  constraints: BoxConstraints(
                                    minWidth: isSmallScreen ? 14 : 16,
                                    minHeight: isSmallScreen ? 14 : 16,
                                  ),
                                  child: Text(
                                    unreadCount.toString(),
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: isSmallScreen ? 8 : 10,
                                      fontWeight: FontWeight.bold,
                                    ),
                                    textAlign: TextAlign.center,
                                  ),
                                ),
                              );
                            }
                            return Container();
                          },
                        ),
                      ],
                    ),
                    text: localizations.getText('Message History', 'تاريخ الرسائل'),
                  ),
                ],
              ),
            ),
            Expanded(
              child: TabBarView(
                controller: _tabController,
                children: [
                  _buildNewMessageTab(localizations),
                  _buildMessageHistoryTab(localizations),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildNewMessageTab(AppLocalizations localizations) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    final isMediumScreen = MediaQuery.of(context).size.width < 900;

    return SingleChildScrollView(
      padding: EdgeInsets.all(isSmallScreen ? 12 : 20),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // Titre de la section - Responsive
          Text(
            localizations.getText('Send New Message', 'إرسال رسالة جديدة'),
            style: TextStyle(
              fontSize: isSmallScreen ? 20 : 24,
              fontWeight: FontWeight.bold,
              color: Colors.black87,
            ),
          ),
          SizedBox(height: isSmallScreen ? 16 : 24),

          // Formulaire dans une carte - Responsive
          Card(
            elevation: 2,
            shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
            child: Padding(
              padding: EdgeInsets.all(isSmallScreen ? 16 : 24),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  // Type et priorité - Layout responsive
                  isSmallScreen
                      ? Column(
                    children: [
                      _buildTypeSelector(localizations),
                      SizedBox(height: 16),
                      _buildPrioritySelector(localizations),
                    ],
                  )
                      : Row(
                    children: [
                      Expanded(child: _buildTypeSelector(localizations)),
                      SizedBox(width: 16),
                      Expanded(child: _buildPrioritySelector(localizations)),
                    ],
                  ),

                  SizedBox(height: 20),

                  // Destinataires
                  _buildRecipientsSection(localizations),

                  SizedBox(height: 20),

                  // Champs de titre - Layout responsive
                  isSmallScreen || isMediumScreen
                      ? Column(
                    children: [
                      _buildTextField(
                        controller: _titleArController,
                        label: localizations.getText('Title (Arabic)', 'العنوان (عربي)') + ' *',
                        icon: Icons.title,
                        isRequired: true,
                        textDirection: TextDirection.rtl,
                      ),
                      SizedBox(height: 16),
                      _buildTextField(
                        controller: _titleController,
                        label: localizations.getText('Title (English)', 'العنوان (إنجليزي)') + ' (${localizations.getText('Optional', 'اختياري')})',
                        icon: Icons.title,
                        isRequired: false,
                      ),
                    ],
                  )
                      : Row(
                    children: [
                      Expanded(
                        child: _buildTextField(
                          controller: _titleArController,
                          label: localizations.getText('Title (Arabic)', 'العنوان (عربي)') + ' *',
                          icon: Icons.title,
                          isRequired: true,
                          textDirection: TextDirection.rtl,
                        ),
                      ),
                      SizedBox(width: 16),
                      Expanded(
                        child: _buildTextField(
                          controller: _titleController,
                          label: localizations.getText('Title (English)', 'العنوان (إنجليزي)') + ' (${localizations.getText('Optional', 'اختياري')})',
                          icon: Icons.title,
                          isRequired: false,
                        ),
                      ),
                    ],
                  ),

                  SizedBox(height: 16),

                  // Champs de contenu - Layout responsive
                  _buildTextField(
                    controller: _contentArController,
                    label: localizations.getText('Content (Arabic)', 'المحتوى (عربي)') + ' *',
                    icon: Icons.description,
                    maxLines: isSmallScreen ? 3 : 4,
                    isRequired: true,
                    textDirection: TextDirection.rtl,
                  ),

                  SizedBox(height: 16),

                  _buildTextField(
                    controller: _contentController,
                    label: localizations.getText('Content (English)', 'المحتوى (إنجليزي)') + ' (${localizations.getText('Optional', 'اختياري')})',
                    icon: Icons.description,
                    maxLines: isSmallScreen ? 3 : 4,
                    isRequired: false,
                  ),

                  SizedBox(height: 24),

                  // Bouton d'envoi - Responsive
                  SizedBox(
                    width: double.infinity,
                    height: isSmallScreen ? 45 : 50,
                    child: Consumer<MessageProvider>(
                      builder: (context, messageProvider, child) {
                        return ElevatedButton.icon(
                          onPressed: messageProvider.isLoading ? null : _sendMessage,
                          style: ElevatedButton.styleFrom(
                            backgroundColor: Colors.blue[600],
                            shape: RoundedRectangleBorder(
                              borderRadius: BorderRadius.circular(8),
                            ),
                          ),
                          icon: messageProvider.isLoading
                              ? SizedBox(
                            width: isSmallScreen ? 16 : 20,
                            height: isSmallScreen ? 16 : 20,
                            child: CircularProgressIndicator(
                              strokeWidth: 2,
                              valueColor: AlwaysStoppedAnimation<Color>(Colors.white),
                            ),
                          )
                              : Icon(Icons.send, color: Colors.white, size: isSmallScreen ? 18 : 20),
                          label: Text(
                            messageProvider.isLoading
                                ? localizations.getText('Sending...', 'جاري الإرسال...')
                                : localizations.getText('Send Message', 'إرسال الرسالة'),
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: isSmallScreen ? 14 : 16,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        );
                      },
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildTypeSelector(AppLocalizations localizations) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.getText('Message Type', 'نوع الرسالة'),
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8),
        DropdownButtonFormField<MessageType>(
          value: _selectedType,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 10 : 12,
                vertical: isSmallScreen ? 6 : 8
            ),
          ),
          style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
          items: MessageType.values.map((type) {
            return DropdownMenuItem(
              value: type,
              child: Text(
                _getMessageTypeText(type, localizations),
                style: TextStyle(color: Colors.black87),
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() => _selectedType = value!);
          },
        ),
      ],
    );
  }

  Widget _buildPrioritySelector(AppLocalizations localizations) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.getText('Priority', 'الأولوية'),
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8),
        DropdownButtonFormField<MessagePriority>(
          value: _selectedPriority,
          decoration: InputDecoration(
            border: OutlineInputBorder(borderRadius: BorderRadius.circular(8)),
            contentPadding: EdgeInsets.symmetric(
                horizontal: isSmallScreen ? 10 : 12,
                vertical: isSmallScreen ? 6 : 8
            ),
          ),
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
            color: Colors.black87,
          ),
          items: MessagePriority.values.map((priority) {
            return DropdownMenuItem(
              value: priority,
              child: Row(
                children: [
                  Icon(
                    _getPriorityIcon(priority),
                    color: _getPriorityColor(priority),
                    size: isSmallScreen ? 14 : 16,
                  ),
                  SizedBox(width: 8),
                  Text(_getPriorityText(priority, localizations)),
                ],
              ),
            );
          }).toList(),
          onChanged: (value) {
            setState(() => _selectedPriority = value!);
          },
        ),
      ],
    );
  }

  Widget _buildRecipientsSection(AppLocalizations localizations) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          localizations.getText('Recipients', 'المستلمون'),
          style: TextStyle(
            fontSize: isSmallScreen ? 14 : 16,
            fontWeight: FontWeight.w600,
            color: Colors.black87,
          ),
        ),
        SizedBox(height: 8),
        Row(
          children: [
            Checkbox(
              value: _sendToAll,
              onChanged: (value) {
                setState(() {
                  _sendToAll = value!;
                  if (_sendToAll) _selectedUsers.clear();
                });
              },
            ),
            Expanded(
              child: Text(
                localizations.getText('Send to all users', 'إرسال لجميع المستخدمين'),
                style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
              ),
            ),
          ],
        ),
        if (!_sendToAll) _buildUserSelector(localizations),
      ],
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    required String label,
    required IconData icon,
    int maxLines = 1,
    bool isRequired = false,
    TextDirection? textDirection,
  }) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return TextFormField(
      controller: controller,
      maxLines: maxLines,
      textDirection: textDirection,
      style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
      decoration: InputDecoration(
        labelText: label,
        prefixIcon: Icon(
            icon,
            color: Colors.blue[600],
            size: isSmallScreen ? 20 : 24
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey[300]!),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.blue[600]!),
        ),
        contentPadding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 12 : 16,
            vertical: isSmallScreen ? 10 : 12
        ),
        labelStyle: TextStyle(fontSize: isSmallScreen ? 14 : 16),
      ),
      validator: isRequired ? (value) {
        if (value == null || value.trim().isEmpty) {
          return 'Ce champ est requis';
        }
        return null;
      } : null,
    );
  }

  Widget _buildMessageHistoryTab(AppLocalizations localizations) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Column(
      children: [
        // Barre de recherche et filtres - Responsive
        Container(
          padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
          color: Colors.white,
          child: Column(
            children: [
              // Barre de recherche
              TextField(
                controller: _searchController,
                style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                decoration: InputDecoration(
                  hintText: localizations.getText('Search messages...', 'البحث في الرسائل...'),
                  prefixIcon: Icon(Icons.search, size: isSmallScreen ? 20 : 24),
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.grey[300]!),
                  ),
                  focusedBorder: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(8),
                    borderSide: BorderSide(color: Colors.blue[600]!),
                  ),
                  contentPadding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 12 : 16,
                    vertical: isSmallScreen ? 10 : 12,
                  ),
                ),
                onChanged: (value) {
                  setState(() => _searchQuery = value);
                },
              ),
              SizedBox(height: 12),
              // Filtres de statut de lecture - Responsive
              isSmallScreen
                  ? Column(
                children: [
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceAround,
                    children: [
                      _buildFilterChip('all', localizations.getText('All', 'الكل'), localizations),
                      _buildFilterChip('unread', localizations.getText('Unread', 'غير مقروء'), localizations),
                      _buildFilterChip('read', localizations.getText('Read', 'مقروء'), localizations),
                    ],
                  ),
                  SizedBox(height: 8),
                  Consumer<MessageProvider>(
                    builder: (context, messageProvider, child) {
                      return SizedBox(
                        width: double.infinity,
                        child: TextButton.icon(
                          onPressed: messageProvider.unreadCount > 0
                              ? () => _markAllAsRead(messageProvider, localizations)
                              : null,
                          icon: Icon(Icons.done_all, size: 16),
                          label: Text(
                            localizations.getText('Mark all read', 'تحديد الكل كمقروء'),
                            style: TextStyle(fontSize: 12),
                          ),
                        ),
                      );
                    },
                  ),
                ],
              )
                  : Row(
                mainAxisAlignment: MainAxisAlignment.spaceAround,
                children: [
                  _buildFilterChip('all', localizations.getText('All', 'الكل'), localizations),
                  _buildFilterChip('unread', localizations.getText('Unread', 'غير مقروء'), localizations),
                  _buildFilterChip('read', localizations.getText('Read', 'مقروء'), localizations),
                  Consumer<MessageProvider>(
                    builder: (context, messageProvider, child) {
                      return TextButton.icon(
                        onPressed: messageProvider.unreadCount > 0
                            ? () => _markAllAsRead(messageProvider, localizations)
                            : null,
                        icon: Icon(Icons.done_all, size: 16),
                        label: Text(
                          localizations.getText('Mark all read', 'تحديد الكل كمقروء'),
                          style: TextStyle(fontSize: 12),
                        ),
                      );
                    },
                  ),
                ],
              ),
            ],
          ),
        ),

        // Liste des messages
        Expanded(
          child: Consumer<MessageProvider>(
            builder: (context, messageProvider, child) {
              if (messageProvider.isLoading) {
                return Center(child: CircularProgressIndicator());
              }

              if (messageProvider.error != null) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.error_outline, size: isSmallScreen ? 48 : 64, color: Colors.red[400]),
                      SizedBox(height: 16),
                      Text(
                        messageProvider.error!,
                        textAlign: TextAlign.center,
                        style: TextStyle(
                          color: Colors.red[600],
                          fontSize: isSmallScreen ? 14 : 16,
                        ),
                      ),
                      SizedBox(height: 16),
                      ElevatedButton(
                        onPressed: () => messageProvider.fetchMessages(),
                        child: Text(
                          localizations.getText('Retry', 'إعادة المحاولة'),
                          style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                        ),
                      ),
                    ],
                  ),
                );
              }

              final filteredMessages = _getFilteredMessages(messageProvider.messages);

              if (filteredMessages.isEmpty) {
                return Center(
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(Icons.message_outlined, size: isSmallScreen ? 48 : 64, color: Colors.grey[400]),
                      SizedBox(height: 16),
                      Text(
                        localizations.getText('No messages found', 'لم يتم العثور على رسائل'),
                        style: TextStyle(
                          fontSize: isSmallScreen ? 14 : 16,
                          color: Colors.grey[600],
                        ),
                      ),
                    ],
                  ),
                );
              }

              return ListView.separated(
                padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
                itemCount: filteredMessages.length,
                separatorBuilder: (context, index) => SizedBox(height: isSmallScreen ? 8 : 12),
                itemBuilder: (context, index) {
                  final message = filteredMessages[index];
                  return _buildMessageCard(message, messageProvider, localizations);
                },
              );
            },
          ),
        ),
      ],
    );
  }

  Widget _buildFilterChip(String value, String label, AppLocalizations localizations) {
    final isSelected = _filterStatus == value;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return FilterChip(
      selected: isSelected,
      label: Text(
        label,
        style: TextStyle(fontSize: isSmallScreen ? 12 : 14),
      ),
      onSelected: (selected) {
        setState(() {
          _filterStatus = value;
        });
      },
      selectedColor: Colors.blue[100],
      checkmarkColor: Colors.blue[600],
    );
  }

  Widget _buildUserSelector(AppLocalizations localizations) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Consumer<UserProvider>(
      builder: (context, userProvider, child) {
        return Container(
          margin: EdgeInsets.only(top: 8),
          padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
          decoration: BoxDecoration(
            border: Border.all(color: Colors.grey[300]!),
            borderRadius: BorderRadius.circular(8),
          ),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Text(
                localizations.getText('Select Users', 'اختر المستخدمين'),
                style: TextStyle(
                  fontWeight: FontWeight.w500,
                  fontSize: isSmallScreen ? 14 : 16,
                ),
              ),
              SizedBox(height: 8),
              Container(
                height: isSmallScreen ? 100 : 120,
                child: ListView.builder(
                  itemCount: userProvider.users.length,
                  itemBuilder: (context, index) {
                    final user = userProvider.users[index];
                    final isSelected = _selectedUsers.contains(user.id);
                    return CheckboxListTile(
                      title: Text(
                        user.name,
                        style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                      ),
                      value: isSelected,
                      dense: isSmallScreen,
                      onChanged: (value) {
                        setState(() {
                          if (value!) {
                            _selectedUsers.add(user.id);
                          } else {
                            _selectedUsers.remove(user.id);
                          }
                        });
                      },
                    );
                  },
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget _buildMessageCard(MessageModel message, MessageProvider messageProvider, AppLocalizations localizations) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final isArabic = languageProvider.isArabic;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Card(
      elevation: message.isRead ? 1 : 3,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: Container(
        decoration: BoxDecoration(
          borderRadius: BorderRadius.circular(12),
          border: !message.isRead
              ? Border.all(color: Colors.blue[600]!, width: 1.5)
              : null,
        ),
        child: InkWell(
          onTap: () => _handleMessageTap(message, messageProvider),
          borderRadius: BorderRadius.circular(12),
          child: Padding(
            padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: [
                    // Indicateur non lu
                    if (!message.isRead)
                      Container(
                        width: isSmallScreen ? 6 : 8,
                        height: isSmallScreen ? 6 : 8,
                        decoration: BoxDecoration(
                          color: Colors.blue[600],
                          shape: BoxShape.circle,
                        ),
                        margin: EdgeInsets.only(right: 8),
                      ),
                    Container(
                      padding: EdgeInsets.all(isSmallScreen ? 6 : 8),
                      decoration: BoxDecoration(
                        color: _getTypeColor(message.type).withOpacity(0.1),
                        borderRadius: BorderRadius.circular(8),
                      ),
                      child: Icon(
                        _getTypeIcon(message.type),
                        color: _getTypeColor(message.type),
                        size: isSmallScreen ? 16 : 20,
                      ),
                    ),
                    SizedBox(width: 12),
                    Expanded(
                      child: Column(
                        crossAxisAlignment: CrossAxisAlignment.start,
                        children: [
                          Text(
                            isArabic ? message.titleAr : message.title,
                            style: TextStyle(
                              fontSize: isSmallScreen ? 14 : 16,
                              fontWeight: message.isRead ? FontWeight.w500 : FontWeight.bold,
                              color: Colors.black87,
                            ),
                          ),
                          SizedBox(height: 4),
                          // Status chips - Responsive layout
                          isSmallScreen
                              ? Column(
                            crossAxisAlignment: CrossAxisAlignment.start,
                            children: [
                              Row(
                                children: [
                                  Icon(
                                    _getPriorityIcon(message.priority),
                                    color: _getPriorityColor(message.priority),
                                    size: 12,
                                  ),
                                  SizedBox(width: 4),
                                  Text(
                                    _getPriorityText(message.priority, localizations),
                                    style: TextStyle(
                                      fontSize: 10,
                                      color: _getPriorityColor(message.priority),
                                      fontWeight: FontWeight.w500,
                                    ),
                                  ),
                                ],
                              ),
                              SizedBox(height: 4),
                              Row(
                                children: [
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: message.isActive ? Colors.green[100] : Colors.red[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      message.isActive
                                          ? localizations.getText('Active', 'نشط')
                                          : localizations.getText('Inactive', 'غير نشط'),
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: message.isActive ? Colors.green[700] : Colors.red[700],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                  SizedBox(width: 6),
                                  Container(
                                    padding: EdgeInsets.symmetric(horizontal: 4, vertical: 2),
                                    decoration: BoxDecoration(
                                      color: message.isRead ? Colors.grey[200] : Colors.blue[100],
                                      borderRadius: BorderRadius.circular(8),
                                    ),
                                    child: Text(
                                      message.isRead
                                          ? localizations.getText('Read', 'مقروء')
                                          : localizations.getText('Unread', 'غير مقروء'),
                                      style: TextStyle(
                                        fontSize: 9,
                                        color: message.isRead ? Colors.grey[700] : Colors.blue[700],
                                        fontWeight: FontWeight.w500,
                                      ),
                                    ),
                                  ),
                                ],
                              ),
                            ],
                          )
                              : Row(
                            children: [
                              Icon(
                                _getPriorityIcon(message.priority),
                                color: _getPriorityColor(message.priority),
                                size: 14,
                              ),
                              SizedBox(width: 4),
                              Text(
                                _getPriorityText(message.priority, localizations),
                                style: TextStyle(
                                  fontSize: 12,
                                  color: _getPriorityColor(message.priority),
                                  fontWeight: FontWeight.w500,
                                ),
                              ),
                              SizedBox(width: 8),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: message.isActive ? Colors.green[100] : Colors.red[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  message.isActive
                                      ? localizations.getText('Active', 'نشط')
                                      : localizations.getText('Inactive', 'غير نشط'),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: message.isActive ? Colors.green[700] : Colors.red[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                              SizedBox(width: 8),
                              Container(
                                padding: EdgeInsets.symmetric(horizontal: 6, vertical: 2),
                                decoration: BoxDecoration(
                                  color: message.isRead ? Colors.grey[200] : Colors.blue[100],
                                  borderRadius: BorderRadius.circular(12),
                                ),
                                child: Text(
                                  message.isRead
                                      ? localizations.getText('Read', 'مقروء')
                                      : localizations.getText('Unread', 'غير مقروء'),
                                  style: TextStyle(
                                    fontSize: 10,
                                    color: message.isRead ? Colors.grey[700] : Colors.blue[700],
                                    fontWeight: FontWeight.w500,
                                  ),
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                    ),
                    PopupMenuButton<String>(
                      iconSize: isSmallScreen ? 18 : 24,
                      onSelected: (value) => _handleMessageAction(value, message, messageProvider, localizations),
                      itemBuilder: (context) => [
                        PopupMenuItem(
                          value: 'toggle_read',
                          child: Row(
                            children: [
                              Icon(
                                message.isRead ? Icons.mark_email_unread : Icons.mark_email_read,
                                size: isSmallScreen ? 16 : 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                message.isRead
                                    ? localizations.getText('Mark as unread', 'تحديد كغير مقروء')
                                    : localizations.getText('Mark as read', 'تحديد كمقروء'),
                                style: TextStyle(fontSize: isSmallScreen ? 13 : 14),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'toggle',
                          child: Row(
                            children: [
                              Icon(
                                message.isActive ? Icons.visibility_off : Icons.visibility,
                                size: isSmallScreen ? 16 : 18,
                              ),
                              SizedBox(width: 8),
                              Text(
                                message.isActive
                                    ? localizations.getText('Deactivate', 'إلغاء التفعيل')
                                    : localizations.getText('Activate', 'تفعيل'),
                                style: TextStyle(fontSize: isSmallScreen ? 13 : 14),
                              ),
                            ],
                          ),
                        ),
                        PopupMenuItem(
                          value: 'delete',
                          child: Row(
                            children: [
                              Icon(
                                  Icons.delete,
                                  size: isSmallScreen ? 16 : 18,
                                  color: Colors.red
                              ),
                              SizedBox(width: 8),
                              Text(
                                localizations.getText('Delete', 'حذف'),
                                style: TextStyle(
                                  color: Colors.red,
                                  fontSize: isSmallScreen ? 13 : 14,
                                ),
                              ),
                            ],
                          ),
                        ),
                      ],
                    ),
                  ],
                ),
                SizedBox(height: 12),
                Text(
                  isArabic ? message.contentAr : message.content,
                  style: TextStyle(
                    fontSize: isSmallScreen ? 13 : 14,
                    color: message.isRead ? Colors.grey[600] : Colors.grey[800],
                    height: 1.4,
                    fontWeight: message.isRead ? FontWeight.normal : FontWeight.w500,
                  ),
                  maxLines: isSmallScreen ? 3 : 4,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 12),
                // Footer - Responsive layout
                isSmallScreen
                    ? Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Row(
                      children: [
                        Icon(Icons.person, size: 12, color: Colors.grey[600]),
                        SizedBox(width: 4),
                        Expanded(
                          child: Text(
                            message.senderName,
                            style: TextStyle(
                              fontSize: 11,
                              color: Colors.grey[600],
                            ),
                            overflow: TextOverflow.ellipsis,
                          ),
                        ),
                      ],
                    ),
                    SizedBox(height: 4),
                    Row(
                      mainAxisAlignment: MainAxisAlignment.spaceBetween,
                      children: [
                        if (message.targetUsers.isNotEmpty)
                          Expanded(
                            child: Text(
                              '${localizations.getText('Recipients', 'المستلمون')}: ${message.targetUsers.length}',
                              style: TextStyle(
                                fontSize: 11,
                                color: Colors.blue[600],
                                fontWeight: FontWeight.w500,
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                        Text(
                          _formatMessageTime(message.timestamp),
                          style: TextStyle(
                            fontSize: 11,
                            color: Colors.grey[500],
                          ),
                        ),
                      ],
                    ),
                  ],
                )
                    : Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  children: [
                    Expanded(
                      child: Row(
                        children: [
                          Icon(Icons.person, size: 14, color: Colors.grey[600]),
                          SizedBox(width: 4),
                          Expanded(
                            child: Text(
                              message.senderName,
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.grey[600],
                              ),
                              overflow: TextOverflow.ellipsis,
                            ),
                          ),
                          if (message.targetUsers.isNotEmpty) ...[
                            SizedBox(width: 16),
                            Text(
                              '${localizations.getText('Recipients', 'المستلمون')}: ${message.targetUsers.length}',
                              style: TextStyle(
                                fontSize: 12,
                                color: Colors.blue[600],
                                fontWeight: FontWeight.w500,
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                    Text(
                      _formatMessageTime(message.timestamp),
                      style: TextStyle(
                        fontSize: 12,
                        color: Colors.grey[500],
                      ),
                    ),
                  ],
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  List<MessageModel> _getFilteredMessages(List<MessageModel> messages) {
    List<MessageModel> filtered = messages;

    // Filtrer par statut de lecture
    switch (_filterStatus) {
      case 'read':
        filtered = filtered.where((message) => message.isRead).toList();
        break;
      case 'unread':
        filtered = filtered.where((message) => !message.isRead).toList();
        break;
      case 'all':
      default:
        break;
    }

    // Filtrer par recherche
    if (_searchQuery.isNotEmpty) {
      filtered = filtered.where((message) {
        return message.title.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            message.titleAr.contains(_searchQuery) ||
            message.content.toLowerCase().contains(_searchQuery.toLowerCase()) ||
            message.contentAr.contains(_searchQuery) ||
            message.senderName.toLowerCase().contains(_searchQuery.toLowerCase());
      }).toList();
    }

    return filtered;
  }

  void _handleMessageTap(MessageModel message, MessageProvider messageProvider) {
    if (!message.isRead) {
      messageProvider.markAsRead(message.id);
    }
  }

  void _markAllAsRead(MessageProvider messageProvider, AppLocalizations localizations) async {
    final success = await messageProvider.markAllAsRead();
    if (success) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.getText(
            'All messages marked as read',
            'تم تحديد جميع الرسائل كمقروءة',
          )),
          backgroundColor: Colors.green[600],
        ),
      );
    }
  }

  void _sendMessage() async {
    // Validation modifiée : seuls les champs arabes sont requis
    if (_titleArController.text.trim().isEmpty || _contentArController.text.trim().isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.getText(
            'Please fill required fields (Arabic title and content)',
            'يرجى ملء الحقول المطلوبة (العنوان والمحتوى العربي)',
          )),
          backgroundColor: Colors.red[600],
        ),
      );
      return;
    }

    final authProvider = Provider.of<AuthProvider>(context, listen: false);
    final messageProvider = Provider.of<MessageProvider>(context, listen: false);

    final message = MessageModel(
      id: '',
      // Si le titre anglais est vide, utiliser le titre arabe
      title: _titleController.text.trim().isEmpty
          ? _titleArController.text.trim()
          : _titleController.text.trim(),
      // Si le contenu anglais est vide, utiliser le contenu arabe
      content: _contentController.text.trim().isEmpty
          ? _contentArController.text.trim()
          : _contentController.text.trim(),
      titleAr: _titleArController.text.trim(),
      contentAr: _contentArController.text.trim(),
      senderName: authProvider.adminData?['name'] ?? 'Admin',
      senderEmail: authProvider.adminData?['email'] ?? '',
      timestamp: DateTime.now(),
      type: _selectedType,
      targetUsers: _sendToAll ? [] : _selectedUsers,
      priority: _selectedPriority,
    );

    final success = await messageProvider.addMessage(message);

    if (success) {
      _clearForm();
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.getText(
            'Message sent successfully!',
            'تم إرسال الرسالة بنجاح!',
          )),
          backgroundColor: Colors.green[600],
        ),
      );
      _tabController.animateTo(1); // Basculer vers l'historique
    } else {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(AppLocalizations.of(context)!.getText(
            'Failed to send message',
            'فشل في إرسال الرسالة',
          )),
          backgroundColor: Colors.red[600],
        ),
      );
    }
  }

  void _clearForm() {
    _titleController.clear();
    _contentController.clear();
    _titleArController.clear();
    _contentArController.clear();
    setState(() {
      _selectedType = MessageType.general;
      _selectedPriority = MessagePriority.normal;
      _selectedUsers.clear();
      _sendToAll = true;
    });
  }

  void _handleMessageAction(String action, MessageModel message, MessageProvider messageProvider, AppLocalizations localizations) async {
    try {
      bool success = false;

      switch (action) {
        case 'toggle_read':
          success = message.isRead
              ? await messageProvider.markAsUnread(message.id)
              : await messageProvider.markAsRead(message.id);
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(localizations.getText(
                  message.isRead ? 'Message marked as unread' : 'Message marked as read',
                  message.isRead ? 'تم تحديد الرسالة كغير مقروءة' : 'تم تحديد الرسالة كمقروءة',
                )),
                backgroundColor: Colors.green[600],
                duration: Duration(seconds: 2),
              ),
            );
          }
          break;
        case 'toggle':
          success = await messageProvider.toggleMessageStatus(message.id);
          if (success) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(localizations.getText(
                  'Message status updated',
                  'تم تحديث حالة الرسالة',
                )),
                backgroundColor: Colors.green[600],
                duration: Duration(seconds: 2),
              ),
            );
          }
          break;
        case 'delete':
          _showDeleteConfirmation(message, messageProvider, localizations);
          return;
      }

      if (!success && action != 'delete') {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
            content: Text(localizations.getText(
              'Action failed. Please try again.',
              'فشلت العملية. يرجى المحاولة مرة أخرى.',
            )),
            backgroundColor: Colors.red[600],
            duration: Duration(seconds: 2),
          ),
        );
      }
    } catch (e) {
      print('Error in _handleMessageAction: $e');
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text(localizations.getText(
            'An error occurred. Please try again.',
            'حدث خطأ. يرجى المحاولة مرة أخرى.',
          )),
          backgroundColor: Colors.red[600],
          duration: Duration(seconds: 2),
        ),
      );
    }
  }

  void _showDeleteConfirmation(MessageModel message, MessageProvider messageProvider, AppLocalizations localizations) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
        title: Row(
          children: [
            Icon(Icons.delete_outline, color: Colors.red[600]),
            SizedBox(width: 8),
            Expanded(
              child: Text(
                localizations.getText('Delete Message', 'حذف الرسالة'),
                style: TextStyle(fontSize: isSmallScreen ? 16 : 18),
              ),
            ),
          ],
        ),
        content: Text(
          localizations.getText(
            'Are you sure you want to delete this message?',
            'هل أنت متأكد من حذف هذه الرسالة؟',
          ),
          style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(
              localizations.getText('Cancel', 'إلغاء'),
              style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
            ),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);
              final success = await messageProvider.deleteMessage(message.id);
              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(localizations.getText(
                      'Message deleted successfully',
                      'تم حذف الرسالة بنجاح',
                    )),
                    backgroundColor: Colors.green[600],
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red[600]),
            child: Text(
              localizations.getText('Delete', 'حذف'),
              style: TextStyle(
                color: Colors.white,
                fontSize: isSmallScreen ? 14 : 16,
              ),
            ),
          ),
        ],
      ),
    );
  }

  // Méthodes utilitaires
  String _getMessageTypeText(MessageType type, AppLocalizations localizations) {
    switch (type) {
      case MessageType.general:
        return localizations.getText('General', 'عام');
      case MessageType.announcement:
        return localizations.getText('Announcement', 'إعلان');
      case MessageType.promotion:
        return localizations.getText('Promotion', 'عرض ترويجي');
      case MessageType.warning:
        return localizations.getText('Warning', 'تحذير');
      case MessageType.maintenance:
        return localizations.getText('Maintenance', 'صيانة');
      case MessageType.update:
        return localizations.getText('Update', 'تحديث');
    }
  }

  String _getPriorityText(MessagePriority priority, AppLocalizations localizations) {
    switch (priority) {
      case MessagePriority.low:
        return localizations.getText('Low', 'منخفض');
      case MessagePriority.normal:
        return localizations.getText('Normal', 'عادي');
      case MessagePriority.high:
        return localizations.getText('High', 'عالي');
      case MessagePriority.urgent:
        return localizations.getText('Urgent', 'عاجل');
    }
  }

  IconData _getTypeIcon(MessageType type) {
    switch (type) {
      case MessageType.general:
        return Icons.info_outline;
      case MessageType.announcement:
        return Icons.campaign;
      case MessageType.promotion:
        return Icons.local_offer;
      case MessageType.warning:
        return Icons.warning_amber;
      case MessageType.maintenance:
        return Icons.build;
      case MessageType.update:
        return Icons.system_update;
    }
  }

  Color _getTypeColor(MessageType type) {
    switch (type) {
      case MessageType.general:
        return Colors.blue[600]!;
      case MessageType.announcement:
        return Colors.green[600]!;
      case MessageType.promotion:
        return Colors.orange[600]!;
      case MessageType.warning:
        return Colors.amber[600]!;
      case MessageType.maintenance:
        return Colors.purple[600]!;
      case MessageType.update:
        return Colors.teal[600]!;
    }
  }

  IconData _getPriorityIcon(MessagePriority priority) {
    switch (priority) {
      case MessagePriority.low:
        return Icons.keyboard_arrow_down;
      case MessagePriority.normal:
        return Icons.remove;
      case MessagePriority.high:
        return Icons.keyboard_arrow_up;
      case MessagePriority.urgent:
        return Icons.priority_high;
    }
  }

  Color _getPriorityColor(MessagePriority priority) {
    switch (priority) {
      case MessagePriority.low:
        return Colors.grey[600]!;
      case MessagePriority.normal:
        return Colors.blue[600]!;
      case MessagePriority.high:
        return Colors.orange[600]!;
      case MessagePriority.urgent:
        return Colors.red[600]!;
    }
  }

  String _formatMessageTime(DateTime timestamp) {
    final now = DateTime.now();
    final difference = now.difference(timestamp);

    if (difference.inDays > 0) {
      return '${difference.inDays}d ago';
    } else if (difference.inHours > 0) {
      return '${difference.inHours}h ago';
    } else if (difference.inMinutes > 0) {
      return '${difference.inMinutes}m ago';
    } else {
      return 'Just now';
    }
  }
}