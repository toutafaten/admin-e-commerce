import 'dart:typed_data';
import 'dart:convert';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import '../providers/user_provider_mysql.dart';
import '../providers/language_provider.dart';
import '../utils/app_localizations.dart';
import '../models/user_model.dart';

class UsersScreen extends StatefulWidget {
  final Function(int)? onNavigateToPage; // Callback pour navigation

  const UsersScreen({Key? key, this.onNavigateToPage}) : super(key: key);

  @override
  _UsersScreenState createState() => _UsersScreenState();
}

class _UsersScreenState extends State<UsersScreen> {
  final TextEditingController _searchController = TextEditingController();


  List<UserModel> _filteredUsers = [];

  @override
  void initState() {
    super.initState();
    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<UserProvider>(context, listen: false).fetchUsers();
    });
  }

  @override
  void dispose() {
    _searchController.dispose();
    super.dispose();
  }

  void _filterUsers() {
    final userProvider = Provider.of<UserProvider>(context, listen: false);
    List<UserModel> users = userProvider.users;

    if (_searchController.text.isNotEmpty) {
      users = userProvider.searchUsers(_searchController.text);
    }





    setState(() {
      _filteredUsers = users;
    });
  }

  bool _isTablet(BuildContext context) {
    return MediaQuery.of(context).size.width >= 768;
  }

  bool _isDesktop(BuildContext context) {
    return MediaQuery.of(context).size.width >= 1024;
  }

  int _getCrossAxisCount(BuildContext context) {
    if (_isDesktop(context)) return 3;
    if (_isTablet(context)) return 2;
    return 1;
  }

  @override
  Widget build(BuildContext context) {
    final localizations = AppLocalizations.of(context)!;
    final isRTL = Localizations.localeOf(context).languageCode == 'ar';

    return Scaffold(
      body: Directionality(
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        child: Consumer<UserProvider>(
          builder: (context, userProvider, _) {
            if (_filteredUsers.isEmpty &&
                _searchController.text.isEmpty) {
              _filteredUsers = userProvider.users;
            }

            return Container(
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  begin: Alignment.topCenter,
                  end: Alignment.bottomCenter,
                  colors: [
                    Color(0xFF667eea).withOpacity(0.05),
                    Colors.white,
                  ],
                ),
              ),
              child: Column(
                children: [
                  _buildFilters(localizations, userProvider, isRTL),
                  SizedBox(height: 16),
                  Expanded(
                    child: userProvider.isLoading
                        ? Center(child: CircularProgressIndicator())
                        : userProvider.error != null
                        ? _buildError(localizations, userProvider)
                        : _filteredUsers.isEmpty
                        ? _buildEmpty(localizations)
                        : RefreshIndicator(
                      onRefresh: userProvider.fetchUsers,
                      child: _buildUsersList(
                          localizations, userProvider, isRTL),
                    ),
                  ),
                ],
              ),
            );
          },
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          // Revenir au dashboard principal (index 0)
          if (widget.onNavigateToPage != null) {
            widget.onNavigateToPage!(0);
          } else {
            // Alternative: revenir simplement en arrière
            Navigator.of(context).pop();
          }
        },
        backgroundColor: Colors.blue[600],
        child: Icon(Icons.arrow_back, color: Colors.white),
        tooltip: localizations.getText('Back to Dashboard', 'العودة إلى لوحة التحكم'),
      ),
    );
  }

  Widget _buildFilters(
      AppLocalizations localizations, UserProvider userProvider, bool isRTL) {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16),
      child: TextField(
        controller: _searchController,
        onChanged: (value) => _filterUsers(),
        textDirection: isRTL ? TextDirection.rtl : TextDirection.ltr,
        decoration: InputDecoration(
          hintText: localizations.getText(
              'Search users...', 'البحث عن المستخدمين...'),
          prefixIcon: Icon(Icons.search),
          suffixIcon: _searchController.text.isNotEmpty
              ? IconButton(
            icon: Icon(Icons.clear),
            onPressed: () {
              _searchController.clear();
              _filterUsers();
            },
          )
              : null,
          border:
          OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
          filled: true,
          fillColor: Colors.white,
        ),
      ),
    );
  }





  Widget _buildUsersList(
      AppLocalizations localizations, UserProvider userProvider, bool isRTL) {
    return LayoutBuilder(
      builder: (context, constraints) {
        if (_isDesktop(context) || _isTablet(context)) {
          return GridView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16),
            gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
              crossAxisCount: _getCrossAxisCount(context),
              crossAxisSpacing: 16,
              mainAxisSpacing: 16,
              childAspectRatio: _isDesktop(context) ? 1.2 : 1.0,
            ),
            itemCount: _filteredUsers.length,
            itemBuilder: (context, index) {
              return _buildUserCard(
                  _filteredUsers[index], userProvider, localizations, isRTL);
            },
          );
        } else {
          return ListView.builder(
            padding: EdgeInsets.symmetric(horizontal: 16),
            itemCount: _filteredUsers.length,
            itemBuilder: (context, index) {
              return _buildUserTile(
                  _filteredUsers[index], userProvider, localizations, isRTL);
            },
          );
        }
      },
    );
  }

  Widget _buildUserCard(UserModel user, UserProvider userProvider,
      AppLocalizations localizations, bool isRTL) {
    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.1),
            blurRadius: 8,
            offset: Offset(0, 2),
          )
        ],
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          // User Avatar and Actions
          Container(
            padding: EdgeInsets.all(16),
            child: Row(
              children: [
                _buildUserAvatar(user),
                SizedBox(width: 12),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        user.getFullName(),
                        style: TextStyle(
                          fontWeight: FontWeight.bold,
                          fontSize: 16,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                      Text(
                        user.phone,
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ],
                  ),
                ),
                _buildActionButtons(user, userProvider, localizations),
              ],
            ),
          ),
          Divider(height: 1),
          // User Details
          Expanded(
            child: Padding(
              padding: EdgeInsets.all(16),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  _buildDetailRow(
                    localizations.getText('Gender', 'الجنس'),
                    localizations.getText(
                        user.gender,
                        user.gender.toLowerCase() == 'male' ? 'ذكر' : 'أنثى'),
                    user.gender.toLowerCase() == 'male'
                        ? Icons.man
                        : Icons.woman,
                  ),
                  _buildDetailRow(
                    localizations.getText('Wilaya', 'الولاية'),
                    user.wilaya,
                    Icons.location_on,
                  ),
                  _buildDetailRow(
                    localizations.getText('Favorites', 'المفضلة'),
                    user.favoritesCount.toString(),
                    Icons.favorite,
                  ),
                  Spacer(),
                  Text(
                    localizations.getText('Joined', 'تاريخ الانضمام') +
                        ': ${_formatDate(user.createdAt)}',
                    style: TextStyle(
                      color: Colors.grey[600],
                      fontSize: 12,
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

  Widget _buildUserTile(UserModel user, UserProvider userProvider,
      AppLocalizations localizations, bool isRTL) {
    return Container(
      margin: EdgeInsets.symmetric(vertical: 8),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12),
        boxShadow: [BoxShadow(color: Colors.black12, blurRadius: 4)],
      ),
      child: Column(
        children: [
          ListTile(
            leading: _buildUserAvatar(user),
            title: Text(user.getFullName(),
                style: TextStyle(fontWeight: FontWeight.bold)),
            subtitle: Text(user.phone),
            trailing: _buildActionButtons(user, userProvider, localizations),
          ),
          ExpansionTile(
            tilePadding: EdgeInsets.symmetric(horizontal: 16),
            title: Text(localizations.getText('Details', 'التفاصيل')),
            children: [
              Padding(
                padding: EdgeInsets.all(16),
                child: Column(
                  children: [
                    _buildInfoRow(
                        localizations.getText('Phone', 'الهاتف'),
                        user.phone,
                        Icons.phone),
                    _buildInfoRow(
                        localizations.getText('Gender', 'الجنس'),
                        localizations.getText(
                            user.gender,
                            user.gender.toLowerCase() == 'male'
                                ? 'ذكر'
                                : 'أنثى'),
                        user.gender.toLowerCase() == 'male'
                            ? Icons.man
                            : Icons.woman),
                    _buildInfoRow(
                        localizations.getText('Wilaya', 'الولاية'),
                        user.wilaya,
                        Icons.location_on),
                    _buildInfoRow(
                        localizations.getText('Joined', 'تاريخ الانضمام'),
                        _formatDate(user.createdAt),
                        Icons.calendar_today),
                    _buildInfoRow(
                        localizations.getText('Favorites Count', 'عدد المفضلة'),
                        user.favoritesCount.toString(),
                        Icons.favorite),
                  ],
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }

  Widget _buildUserAvatar(UserModel user) {
    // Obtenir les bytes de l'image via la méthode d'instance
    final imageBytes = user.getProfileImageBytes();

    return CircleAvatar(
      radius: 24,
      backgroundColor: Color(0xFF667eea).withOpacity(0.1),
      backgroundImage: imageBytes != null ? MemoryImage(imageBytes) : null,
      child: imageBytes == null
          ? Text(
        user.getFullName().isNotEmpty
            ? user.getFullName()[0].toUpperCase()
            : 'U',
        style: TextStyle(
          color: Color(0xFF667eea),
          fontWeight: FontWeight.bold,
        ),
      )
          : null,
    );
  }

  Widget _buildActionButtons(UserModel user, UserProvider userProvider,
      AppLocalizations localizations) {
    return PopupMenuButton<String>(
      icon: Icon(Icons.more_vert),
      onSelected: (value) {
        switch (value) {
          case 'edit':
            _showEditUserDialog(user, userProvider, localizations);
            break;
          case 'delete':
            _showDeleteConfirmation(user, userProvider, localizations);
            break;
        }
      },
      itemBuilder: (context) => [
        PopupMenuItem(
          value: 'edit',
          child: Row(
            children: [
              Icon(Icons.edit, color: Colors.blue),
              SizedBox(width: 8),
              Text(localizations.getText('Edit', 'تعديل')),
            ],
          ),
        ),
        PopupMenuItem(
          value: 'delete',
          child: Row(
            children: [
              Icon(Icons.delete, color: Colors.red),
              SizedBox(width: 8),
              Text(localizations.getText('Delete', 'حذف')),
            ],
          ),
        ),
      ],
    );
  }

  Widget _buildDetailRow(String label, String value, IconData icon) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          SizedBox(width: 8),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(label,
                    style: TextStyle(
                        fontWeight: FontWeight.w500,
                        fontSize: 12,
                        color: Colors.grey[600])),
                Text(value, style: TextStyle(fontSize: 14)),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, IconData icon) {
    return Padding(
      padding: const EdgeInsets.symmetric(vertical: 4.0),
      child: Row(
        children: [
          Icon(icon, size: 16, color: Colors.grey[600]),
          SizedBox(width: 8),
          Text("$label: ", style: TextStyle(fontWeight: FontWeight.bold)),
          Expanded(child: Text(value)),
        ],
      ),
    );
  }

  Widget _buildError(
      AppLocalizations localizations, UserProvider userProvider) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.error, size: 64, color: Colors.red),
          SizedBox(height: 16),
          Text(userProvider.error!,
              style: TextStyle(color: Colors.red),
              textAlign: TextAlign.center),
          SizedBox(height: 16),
          ElevatedButton(
            onPressed: () => userProvider.fetchUsers(),
            child: Text(localizations.getText('Retry', 'إعادة المحاولة')),
          ),
        ],
      ),
    );
  }

  Widget _buildEmpty(AppLocalizations localizations) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(Icons.people_outline, size: 64, color: Colors.grey[400]),
          SizedBox(height: 16),
          Text(
            localizations.getText(
                'No users found', 'لم يتم العثور على مستخدمين'),
            style: TextStyle(color: Colors.grey[600], fontSize: 16),
          ),
        ],
      ),
    );
  }

  void _showEditUserDialog(UserModel user, UserProvider userProvider,
      AppLocalizations localizations) {
    final _firstNameController = TextEditingController(text: user.firstName);
    final _lastNameController = TextEditingController(text: user.lastName);
    final _nameController = TextEditingController(text: user.name);
    final _phoneController = TextEditingController(text: user.phone);
    String _selectedGender = user.gender;

    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.getText('Edit User', 'تعديل المستخدم')),
        content: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            children: [
              TextField(
                controller: _firstNameController,
                decoration: InputDecoration(
                  labelText: localizations.getText('First Name', 'الاسم الأول'),
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _lastNameController,
                decoration: InputDecoration(
                  labelText: localizations.getText('Last Name', 'اسم العائلة'),
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _nameController,
                decoration: InputDecoration(
                  labelText: localizations.getText('Display Name', 'الاسم المعروض'),
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
              TextField(
                controller: _phoneController,
                decoration: InputDecoration(
                  labelText: localizations.getText('Phone', 'الهاتف'),
                  border: OutlineInputBorder(),
                ),
              ),
              SizedBox(height: 16),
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
              final success = await userProvider.updateUser(user.id, {
                'firstName': _firstNameController.text,
                'lastName': _lastNameController.text,
                'name': _nameController.text,
                'phone': _phoneController.text,
              });

              Navigator.pop(context);

              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(localizations.getText(
                        'User updated successfully',
                        'تم تحديث المستخدم بنجاح')),
                    backgroundColor: Colors.green,
                  ),
                );
                _filterUsers();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(localizations.getText(
                        'Failed to update user', 'فشل في تحديث المستخدم')),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            child: Text(localizations.getText('Save', 'حفظ')),
          ),
        ],
      ),
    );
  }

  void _showDeleteConfirmation(UserModel user, UserProvider userProvider,
      AppLocalizations localizations) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(localizations.getText('Confirm Delete', 'تأكيد الحذف')),
        content: Text(localizations.getText(
            'Are you sure you want to delete this user?',
            'هل أنت متأكد من حذف هذا المستخدم؟')),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(context),
            child: Text(localizations.getText('Cancel', 'إلغاء')),
          ),
          ElevatedButton(
            onPressed: () async {
              Navigator.pop(context);

              final success = await userProvider.deleteUser(user.id);

              if (success) {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(localizations.getText(
                        'User deleted successfully', 'تم حذف المستخدم بنجاح')),
                    backgroundColor: Colors.green,
                  ),
                );
                _filterUsers();
              } else {
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text(localizations.getText(
                        'Failed to delete user', 'فشل في حذف المستخدم')),
                    backgroundColor: Colors.red,
                  ),
                );
              }
            },
            style: ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(localizations.getText('Delete', 'حذف')),
          ),
        ],
      ),
    );
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }
}