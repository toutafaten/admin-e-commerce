import 'package:flutter/material.dart';

class AppLocalizations {
  final Locale locale;

  AppLocalizations(this.locale);

  static AppLocalizations? of(BuildContext context) {
    return Localizations.of<AppLocalizations>(context, AppLocalizations);
  }

  static const LocalizationsDelegate<AppLocalizations> delegate = _AppLocalizationsDelegate();

  static final Map<String, Map<String, String>> _localizedValues = {
    'en': {
      'User Management': 'User Management',
      'Total Users': 'Total Users',
      'Accepted': 'Accepted',
      'Pending': 'Pending',
      'All': 'All',
      'Search users by name or email...': 'Search users by name or email...',
      'No users found': 'No users found',
      'No users match your search': 'No users match your search',
      'Refresh': 'Refresh',
      'Accept': 'Accept',
      'Revoke': 'Revoke',
      'Edit': 'Edit',
      'Delete': 'Delete',
      'Cancel': 'Cancel',
      'Save': 'Save',
      'User accepted successfully': 'User accepted successfully',
      'Failed to accept user': 'Failed to accept user',
      'User access revoked': 'User access revoked',
      'Failed to revoke access': 'Failed to revoke access',
      'User deleted successfully': 'User deleted successfully',
      'Failed to delete user': 'Failed to delete user',
      'Categories updated successfully': 'Categories updated successfully',
      'Failed to update categories': 'Failed to update categories',
      'Delete User': 'Delete User',
      'Edit Categories': 'Edit Categories',
      'Assigned Categories:': 'Assigned Categories:',
      'Select categories for': 'Select categories for',
      'Created:': 'Created:',
      'Accepted:': 'Accepted:',
      'Manage Users': 'Manage Users',
      'View Orders': 'View Orders',
      'Admin Panel': 'Admin Panel',
      'Language': 'Language',
      'Welcome to Admin Dashboard': 'Welcome to Admin Dashboard',
      'Manage your products, categories, orders and users efficiently': 'Manage your products, categories, orders and users efficiently',
      'Dashboard Statistics': 'Dashboard Statistics',
      'Quick Actions': 'Quick Actions',
      'Notifications': 'Notifications',
      'Mark all as read': 'Mark all as read',
      'No notifications': 'No notifications',
      'Are you sure you want to logout?': 'Are you sure you want to logout?',
      'Are you sure you want to delete user': 'Are you sure you want to delete user',
      'This action cannot be undone.': '? This action cannot be undone.',
      'Pending Users': 'Pending Users',
      'Users': 'Users',
      // System & Notifications
      'System Notification': 'System Notification',
      'System alert': 'System alert',
      'New order received': 'New order received',
      'Low stock': 'Low stock',
      'New Order': 'New Order',
      'Low Stock': 'Low Stock',
      'Order #@orderId from @customerName (@amount DZD)': 'Order #@orderId from @customerName (@amount DZD)',
      '@productName has only @currentStock units left (min: @minStock)': '@productName has only @currentStock units left (min: @minStock)',
      'Mark as read': 'Mark as read',
      'Clear all': 'Clear all',
      'No new notifications': 'No new notifications',
      'View all notifications': 'View all notifications',
      'Product stock is low': 'Product stock is low',

      // Order Status

      'Processing': 'Processing',
      'Completed': 'Completed',
      'Cancelled': 'Cancelled',
      'confirmed': 'Confirmed',
      'delivered': 'Delivered',
      'pending': 'Pending',
      'cancelled': 'Cancelled',

      // Orders Management
      'Orders Management': 'Orders Management',
      'Search orders...': 'Search orders...',
      'Orders': 'Orders',
      'orders': 'orders',

      'No_orders_found': 'No orders found',
      'No orders available': 'No orders available',
      'No matching orders': 'No matching orders',
      'Order': 'Order',
      'Customer': 'Customer:',
      'Phone': 'Phone:',
      'Address': 'Address:',
      'Status': 'Status:',
      'Date': 'Date:',
      'No date': 'No date',
      'Unknown Customer': 'Unknown Customer',
      'Products': 'Products:',
      'Total': 'Total:',
      'Notes': 'Notes:',
      'Order_status_updated_successfully': 'Order status updated successfully',
      'Failed_to_update_order_status': 'Failed to update order status',

      // Products & Inventory
      'total_products': 'Total Products',
      'available_products': 'Available Products',
      'purchased_products': 'Purchased Products',
      'add_product': 'Add Product',
      'no_products': 'No products found',
      'in_stock': 'In Stock',
      'out_of_stock': 'Out of Stock',
      'view_details': 'View Details',
      'confirm_delete_product': 'Are you sure you want to delete this product?',
      'product_deleted': 'Product deleted successfully',
      'product_delete_failed': 'Failed to delete product',
      'edit_product': 'Edit Product',
      'product_name_en': 'Product Name (English)',
      'product_name_ar': 'Product Name (Arabic)',
      'category': 'Category',
      'select_category': 'Select Category',
      'price': 'Price',
      'invalid_price': 'Invalid price',
      'quantity': 'Quantity',
      'invalid_quantity': 'Invalid quantity',
      'description_en': 'Description (English)',
      'description_ar': 'Description (Arabic)',
      'images': 'Images',
      'product_added': 'Product added successfully',
      'product_updated': 'Product updated successfully',
      'product_add_failed': 'Failed to add product',
      'product_update_failed': 'Failed to update product',
      'product_details': 'Product Details',
      'product_name': 'Product Name',
      'description': 'Description',
      'created_at': 'Created At',
      'Product Information': 'Product Information',
      'Descriptions': 'Descriptions',
      'Pricing & Stock': 'Pricing & Stock',

      // Authentication
      'login': 'Login',
      'email': 'Email',
      'password': 'Password',
      'login_failed': 'Login failed. Please check your credentials.',
      'logout': 'Logout',
      'logout_confirm': 'Are you sure you want to logout?',


      // Navigation
      'dashboard': 'Dashboard',
      'products': 'Products',
      'categories': 'Categories',
      'home': 'Home',


      // Category Management
      'add_category': 'Add Category',
      'edit_category': 'Edit Category',
      'category_name': 'Category Name',
      'category_name_en': 'Category Name (English)',
      'category_name_ar': 'Category Name (Arabic)',
      'category_image': 'Category Image',
      'select_image': 'Select Image',
      'add_image': 'Add Image',
      'no_categories': 'No categories found',
      'category_added': 'Category added successfully',
      'category_updated': 'Category updated successfully',
      'category_deleted': 'Category deleted successfully',
      'category_add_failed': 'Failed to add category',
      'category_update_failed': 'Failed to update category',
      'category_delete_failed': 'Failed to delete category',
      'confirm_delete_category': 'Are you sure you want to delete this category?',

      // Image Handling
      'image_too_large': 'Image is too large (max 2MB)',
      'invalid_image': 'Invalid image format',
      'image_required': 'Image is required',

      // General UI
      'save': 'Save',
      'cancel': 'Cancel',
      'edit': 'Edit',
      'delete': 'Delete',
      'actions': 'Actions',
      'loading': 'Loading...',
      'error': 'Error',
      'success': 'Success',
      'field_required': 'This field is required',
      'yes': 'Yes',
      'no': 'No',
      'close': 'Close',
      'refresh': 'Refresh',
      'update': 'Update',

      // Dashboard

      'Manage your products, categories and orders efficiently': 'Manage your products, categories and orders efficiently',

      // Order Details - New translations for OrdersScreen
      'Order ID': 'Order ID',
      'Created Date': 'Created Date',
      'Email': 'Email',
      'Products List': 'Products',
      'No products in this order': 'No products in this order',
      'Product unavailable': 'Product unavailable',
      'Unit Price': 'Unit Price',
      'Quantity': 'Quantity',
      'Total Price': 'Total Price',
      'Products Total': 'Products Total',
      'Update Status': 'Update Status',
      'Order successfully updated': 'Order status updated successfully',
      'Failed to update order': 'Failed to update order status',
      'Loading orders...': 'Loading orders...',


      'No products details for this order': 'No products details for this order',
      'deleteProduct': 'Delete Product',
      'name': 'Name',
      'salePrice': 'Sale Price',
      'purchasePrice': 'Purchase Price',
      'unit': 'Unit',
      'invalidUnit': 'Invalid unit',
      'clickToAddProduct': 'Click "Add Product" to get started',
      'productInformation': 'Product Information',
      'pricingStock': 'Pricing & Stock',
      'descriptions': 'Descriptions',
      'productAdded': 'Product added successfully',
      'productUpdated': 'Product updated successfully',
      'errorOccurred': 'An error occurred',
      "currency": "DA",
      "unitShort": "U",
      "unknown": "Unknown",

    },
    'ar': {
      "unknown": "غير معروف",
      "currency": "دج",
      "unitShort": "و",
      'productAdded': 'تمت إضافة المنتج بنجاح',
      'productUpdated': 'تم تحديث المنتج بنجاح',
      'errorOccurred': 'حدث خطأ',

      'deleteProduct': 'حذف المنتج',
      'name': 'الاسم',
      'salePrice': 'سعر البيع',
      'purchasePrice': 'سعر الشراء',
      'unit': 'الوحدة',
      'invalidUnit': 'وحدة غير صالحة',
      'clickToAddProduct': 'انقر على "إضافة منتج" للبدء',
      'productInformation': 'معلومات المنتج',
      'pricingStock': 'التسعير والمخزون',
      'descriptions': 'الوصف',
      // System & Notifications
      'System Notification': 'إشعار نظام',
      'System alert': 'تنبيه النظام',
      'New order received': 'طلب جديد تم استلامه',
      'Low stock': 'مخزون منخفض',
      'New Order': 'طلب جديد',
      'Low Stock': 'مخزون منخفض',
      'Order #@orderId from @customerName (@amount DZD)': 'طلب #@orderId من @customerName (@amount دج)',
      '@productName has only @currentStock units left (min: @minStock)': 'تبقى فقط @currentStock وحدة من @productName (الحد الأدنى: @minStock)',
      'Mark as read': 'وضع علامة مقروء',
      'Clear all': 'مسح الكل',
      'No new notifications': 'لا توجد إشعارات جديدة',
      'View all notifications': 'عرض جميع الإشعارات',
      'Product stock is low': 'المخزون منخفض للمنتج',
      'No notifications': 'لا توجد إشعارات',
      'Mark all as read': 'تحديد الكل كمقروء',
      'Notifications': 'الإشعارات',

      // Order Status
      'Pending': 'قيد الانتظار',
      'Processing': 'قيد المعالجة',
      'Completed': 'مكتمل',
      'Cancelled': 'ملغى',
      'confirmed': 'مؤكد',
      'delivered': 'تم التوصيل',
      'pending': 'قيد الانتظار',
      'cancelled': 'ملغى',

      // Orders Management
      'Orders Management': 'إدارة الطلبات',
      'Search orders...': 'ابحث في الطلبات...',
      'Orders': 'الطلبات',
      'orders': 'طلبات',
      'View Orders': 'عرض الطلبات',
      'No_orders_found': 'لا توجد طلبات',
      'No orders available': 'لا توجد طلبات متاحة',
      'No matching orders': 'لا توجد طلبات مطابقة',
      'Order': 'طلب',
      'Customer': 'العميل:',
      'Phone': 'الهاتف:',
      'Address': 'العنوان:',
      'Status': 'الحالة:',
      'Date': 'التاريخ:',
      'No date': 'بدون تاريخ',
      'Unknown Customer': 'عميل غير معروف',
      'Products': 'المنتجات:',
      'Total': 'المجموع:',
      'Notes': 'ملاحظات:',
      'Order_status_updated_successfully': 'تم تحديث حالة الطلب بنجاح',
      'Failed_to_update_order_status': 'فشل تحديث حالة الطلب',

      // Products & Inventory
      'total_products': 'إجمالي المنتجات',
      'available_products': 'المنتجات المتاحة',
      'purchased_products': 'المنتجات المشتراة',
      'add_product': 'إضافة منتج',
      'no_products': 'لا توجد منتجات',
      'in_stock': 'متوفر',
      'out_of_stock': 'غير متوفر',
      'view_details': 'عرض التفاصيل',
      'confirm_delete_product': 'هل أنت متأكد من حذف هذا المنتج؟',
      'product_deleted': 'تم حذف المنتج بنجاح',
      'product_delete_failed': 'فشل في حذف المنتج',
      'edit_product': 'تعديل المنتج',
      'product_name_en': 'اسم المنتج (الإنجليزية)',
      'product_name_ar': 'اسم المنتج (العربية)',
      'category': 'الفئة',
      'select_category': 'اختر الفئة',
      'price': 'السعر',
      'invalid_price': 'سعر غير صالح',
      'quantity': 'الكمية',
      'invalid_quantity': 'كمية غير صالحة',
      'description_en': 'الوصف (الإنجليزية)',
      'description_ar': 'الوصف (العربية)',
      'images': 'الصور',
      'product_added': 'تم إضافة المنتج بنجاح',
      'product_updated': 'تم تحديث المنتج بنجاح',
      'product_add_failed': 'فشل في إضافة المنتج',
      'product_update_failed': 'فشل في تحديث المنتج',
      'product_details': 'تفاصيل المنتج',
      'product_name': 'اسم المنتج',
      'description': 'الوصف',
      'created_at': 'تاريخ الإنشاء',
      'Product Information': 'معلومات المنتج',
      'Descriptions': 'الوصف',
      'Pricing & Stock': 'التسعير والمخزون',
      'User Management': 'إدارة المستخدمين',
      'Total Users': 'إجمالي المستخدمين',
      'Accepted': 'مقبول',

      'All': 'الكل',
      'Search users by name or email...': 'البحث عن المستخدمين بالاسم أو البريد الإلكتروني...',
      'No users found': 'لم يتم العثور على مستخدمين',
      'No users match your search': 'لا يوجد مستخدمون يطابقون بحثك',
      'Refresh': 'تحديث',
      'Accept': 'قبول',
      'Revoke': 'إلغاء',
      'Edit': 'تحرير',
      'Delete': 'حذف',
      'Cancel': 'إلغاء',
      'Save': 'حفظ',
      'User accepted successfully': 'تم قبول المستخدم بنجاح',
      'Failed to accept user': 'فشل في قبول المستخدم',
      'User access revoked': 'تم إلغاء وصول المستخدم',
      'Failed to revoke access': 'فشل في إلغاء الوصول',
      'User deleted successfully': 'تم حذف المستخدم بنجاح',
      'Failed to delete user': 'فشل في حذف المستخدم',
      'Categories updated successfully': 'تم تحديث الفئات بنجاح',
      'Failed to update categories': 'فشل في تحديث الفئات',
      'Delete User': 'حذف المستخدم',
      'Edit Categories': 'تحرير الفئات',
      'Assigned Categories:': 'الفئات المخصصة:',
      'Select categories for': 'اختر الفئات لـ',
      'Created:': 'تم الإنشاء:',
      'Accepted:': 'تم القبول:',
      'Manage Users': 'إدارة المستخدمين',

      'Admin Panel': 'لوحة الإدارة',
      'Language': 'اللغة',
      'Welcome to Admin Dashboard': 'مرحبًا بكم في لوحة التحكم',
      'Manage your products, categories, orders and users efficiently': 'إدارة المنتجات والفئات والطلبات والمستخدمين بكفاءة',
      'Dashboard Statistics': 'إحصائيات لوحة التحكم',
      'Quick Actions': 'إجراءات سريعة',



      'Are you sure you want to logout?': 'هل أنت متأكد أنك تريد تسجيل الخروج؟',
      'Are you sure you want to delete user': 'هل أنت متأكد من أنك تريد حذف المستخدم',
      'This action cannot be undone.': '؟ لا يمكن التراجع عن هذا الإجراء.',
      'Pending Users': 'المستخدمون في الانتظار',
      'Users': 'المستخدمين',
      // Authentication
      'login': 'تسجيل الدخول',
      'email': 'البريد الإلكتروني',
      'password': 'كلمة المرور',
      'login_failed': 'فشل تسجيل الدخول. يرجى التحقق من بياناتك.',
      'logout': 'تسجيل الخروج',
      'logout_confirm': 'هل أنت متأكد من تسجيل الخروج؟',


      // Navigation
      'dashboard': 'لوحة التحكم',
      'products': 'المنتجات',
      'categories': 'الفئات',
      'home': 'الرئيسية',

      // Category Management
      'add_category': 'إضافة فئة',
      'edit_category': 'تعديل الفئة',
      'category_name': 'اسم الفئة',
      'category_name_en': 'اسم الفئة (الإنجليزية)',
      'category_name_ar': 'اسم الفئة (العربية)',
      'category_image': 'صورة الفئة',
      'select_image': 'اختر صورة',
      'add_image': 'إضافة صورة',
      'no_categories': 'لا توجد فئات',
      'category_added': 'تم إضافة الفئة بنجاح',
      'category_updated': 'تم تحديث الفئة بنجاح',
      'category_deleted': 'تم حذف الفئة بنجاح',
      'category_add_failed': 'فشل في إضافة الفئة',
      'category_update_failed': 'فشل في تحديث الفئة',
      'category_delete_failed': 'فشل في حذف الفئة',
      'confirm_delete_category': 'هل أنت متأكد من حذف هذه الفئة؟',

      // Image Handling
      'image_too_large': 'الصورة كبيرة جداً (الحد الأقصى 2MB)',
      'invalid_image': 'صيغة الصورة غير صالحة',
      'image_required': 'الصورة مطلوبة',

      // General UI
      'save': 'حفظ',
      'cancel': 'إلغاء',
      'edit': 'تعديل',
      'delete': 'حذف',
      'actions': 'الإجراءات',
      'loading': 'جاري التحميل...',
      'error': 'خطأ',
      'success': 'نجاح',
      'field_required': 'هذا الحقل مطلوب',
      'yes': 'نعم',
      'no': 'لا',
      'close': 'إغلاق',
      'refresh': 'تحديث',
      'update': 'تحديث',

      // Dashboard

      'Manage your products, categories and orders efficiently': 'إدارة المنتجات والفئات والطلبات بكفاءة',

      // Order Details - New translations for OrdersScreen
      'Order ID': 'رقم الطلب',
      'Created Date': 'التاريخ',
      'Email': 'البريد الإلكتروني',
      'Products List': 'المنتجات',
      'No products in this order': 'بدون منتجات',
      'Product unavailable': 'صورة غير متاحة',
      'Unit Price': 'السعر',
      'Quantity': 'الكمية',
      'Total Price': 'إجمالي السعر',
      'Products Total': 'إجمالي المنتجات',
      'Update Status': 'تحديث الحالة',
      'Order successfully updated': 'تم تحديث حالة الطلب بنجاح',
      'Failed to update order': 'فشل في تحديث حالة الطلب',
      'Loading orders...': 'جاري تحميل الطلبات...',

      'No products details for this order': 'لا توجد تفاصيل منتجات لهذا الطلب',
    },
  };
  // Currency and units
  String get currency => _localizedValues[locale.languageCode]?['currency'] ?? 'DA';
  String get unitShort => _localizedValues[locale.languageCode]?['unitShort'] ?? 'U';
  String get unknown => _localizedValues[locale.languageCode]?['unknown'] ?? 'unknown';
  // Product related getters
  String get deleteProduct => _localizedValues[locale.languageCode]?['deleteProduct'] ?? 'Delete Product';
  String get name => _localizedValues[locale.languageCode]?['name'] ?? 'Name';
  String get salePrice => _localizedValues[locale.languageCode]?['salePrice'] ?? 'Sale Price';
  String get purchasePrice => _localizedValues[locale.languageCode]?['purchasePrice'] ?? 'Purchase Price';
  String get unit => _localizedValues[locale.languageCode]?['unit'] ?? 'Unit';
  String get invalidUnit => _localizedValues[locale.languageCode]?['invalidUnit'] ?? 'Invalid unit';
  String get clickToAddProduct => _localizedValues[locale.languageCode]?['clickToAddProduct'] ?? 'Click "Add Product" to get started';
  String get productInformation => _localizedValues[locale.languageCode]?['productInformation'] ?? 'Product Information';
  String get pricingStock => _localizedValues[locale.languageCode]?['pricingStock'] ?? 'Pricing & Stock';
  String get descriptions => _localizedValues[locale.languageCode]?['descriptions'] ?? 'Descriptions';
  // Dans votre classe AppLocalizations
  String get subcategory => getText('Subcategory', 'تصنيف فرعي');
  String get selectSubcategory => getText('Please select a subcategory', 'يرجى اختيار تصنيف فرعي');

  // Getters for common translations
  String get systemNotification => _localizedValues[locale.languageCode]?['System Notification'] ?? 'System Notification';
  String get systemAlert => _localizedValues[locale.languageCode]?['System alert'] ?? 'System alert';
  String get newOrder => _localizedValues[locale.languageCode]?['New Order'] ?? 'New Order';
  String get lowStock => _localizedValues[locale.languageCode]?['Low Stock'] ?? 'Low Stock';
  String get markAsRead => _localizedValues[locale.languageCode]?['Mark as read'] ?? 'Mark as read';
  String get clearAll => _localizedValues[locale.languageCode]?['Clear all'] ?? 'Clear all';
  String get noNewNotifications => _localizedValues[locale.languageCode]?['No new notifications'] ?? 'No new notifications';
  String get viewAllNotifications => _localizedValues[locale.languageCode]?['View all notifications'] ?? 'View all notifications';
  String get newOrderReceived => _localizedValues[locale.languageCode]?['New order received'] ?? 'New order received';
  String get productStockLow => _localizedValues[locale.languageCode]?['Product stock is low'] ?? 'Product stock is low';

  // Product Management
  String get noProducts => _localizedValues[locale.languageCode]?['no_products'] ?? 'No products found';
  String get inStock => _localizedValues[locale.languageCode]?['in_stock'] ?? 'In Stock';
  String get outOfStock => _localizedValues[locale.languageCode]?['out_of_stock'] ?? 'Out of Stock';
  String get viewDetails => _localizedValues[locale.languageCode]?['view_details'] ?? 'View Details';
  String get confirmDeleteProduct => _localizedValues[locale.languageCode]?['confirm_delete_product'] ?? 'Are you sure you want to delete this product?';
  String get productDeleted => _localizedValues[locale.languageCode]?['product_deleted'] ?? 'Product deleted successfully';
  String get productDeleteFailed => _localizedValues[locale.languageCode]?['product_delete_failed'] ?? 'Failed to delete product';
  String get editProduct => _localizedValues[locale.languageCode]?['edit_product'] ?? 'Edit Product';
  String get productNameEn => _localizedValues[locale.languageCode]?['product_name_en'] ?? 'Product Name (English)';
  String get productNameAr => _localizedValues[locale.languageCode]?['product_name_ar'] ?? 'Product Name (Arabic)';
  String get category => _localizedValues[locale.languageCode]?['category'] ?? 'Category';
  String get selectCategory => _localizedValues[locale.languageCode]?['select_category'] ?? 'Select Category';
  String get price => _localizedValues[locale.languageCode]?['price'] ?? 'Price';
  String get invalidPrice => _localizedValues[locale.languageCode]?['invalid_price'] ?? 'Invalid price';
  String get quantity => _localizedValues[locale.languageCode]?['quantity'] ?? 'Quantity';
  String get invalidQuantity => _localizedValues[locale.languageCode]?['invalid_quantity'] ?? 'Invalid quantity';
  String get descriptionEn => _localizedValues[locale.languageCode]?['description_en'] ?? 'Description (English)';
  String get descriptionAr => _localizedValues[locale.languageCode]?['description_ar'] ?? 'Description (Arabic)';
  String get images => _localizedValues[locale.languageCode]?['images'] ?? 'Images';
  String get productAdded => _localizedValues[locale.languageCode]?['product_added'] ?? 'Product added successfully';
  String get productUpdated => _localizedValues[locale.languageCode]?['product_updated'] ?? 'Product updated successfully';
  String get productAddFailed => _localizedValues[locale.languageCode]?['product_add_failed'] ?? 'Failed to add product';
  String get productUpdateFailed => _localizedValues[locale.languageCode]?['product_update_failed'] ?? 'Failed to update product';
  String get productDetails => _localizedValues[locale.languageCode]?['product_details'] ?? 'Product Details';
  String get productName => _localizedValues[locale.languageCode]?['product_name'] ?? 'Product Name';
  String get description => _localizedValues[locale.languageCode]?['description'] ?? 'Description';
  String get createdAt => _localizedValues[locale.languageCode]?['created_at'] ?? 'Created At';
  String get close => _localizedValues[locale.languageCode]?['close'] ?? 'Close';

  // Authentication
  String get login => _localizedValues[locale.languageCode]?['login'] ?? 'Login';
  String get email => _localizedValues[locale.languageCode]?['email'] ?? 'Email';
  String get password => _localizedValues[locale.languageCode]?['password'] ?? 'Password';
  String get loginFailed => _localizedValues[locale.languageCode]?['login_failed'] ?? 'Login failed';
  String get logout => _localizedValues[locale.languageCode]?['logout'] ?? 'Logout';
  String get logoutConfirm => _localizedValues[locale.languageCode]?['logout_confirm'] ?? 'Are you sure?';

  // Navigation
  String get dashboard => _localizedValues[locale.languageCode]?['dashboard'] ?? 'Dashboard';
  String get products => _localizedValues[locale.languageCode]?['products'] ?? 'Products';
  String get categories => _localizedValues[locale.languageCode]?['categories'] ?? 'Categories';
  String get home => _localizedValues[locale.languageCode]?['home'] ?? 'Home';
  String get totalProducts => _localizedValues[locale.languageCode]?['total_products'] ?? 'Total Products';
  String get availableProducts => _localizedValues[locale.languageCode]?['available_products'] ?? 'Available Products';
  String get purchasedProducts => _localizedValues[locale.languageCode]?['purchased_products'] ?? 'Purchased Products';
  String get addProduct => _localizedValues[locale.languageCode]?['add_product'] ?? 'Add Product';

  // Category Management
  String get addCategory => _localizedValues[locale.languageCode]?['add_category'] ?? 'Add Category';
  String get editCategory => _localizedValues[locale.languageCode]?['edit_category'] ?? 'Edit Category';
  String get categoryName => _localizedValues[locale.languageCode]?['category_name'] ?? 'Category Name';
  String get categoryNameEn => _localizedValues[locale.languageCode]?['category_name_en'] ?? 'Category Name (English)';
  String get categoryNameAr => _localizedValues[locale.languageCode]?['category_name_ar'] ?? 'Category Name (Arabic)';
  String get categoryImage => _localizedValues[locale.languageCode]?['category_image'] ?? 'Category Image';
  String get selectImage => _localizedValues[locale.languageCode]?['select_image'] ?? 'Select Image';
  String get addImage => _localizedValues[locale.languageCode]?['add_image'] ?? 'Add Image';
  String get noCategories => _localizedValues[locale.languageCode]?['no_categories'] ?? 'No categories found';
  String get categoryAdded => _localizedValues[locale.languageCode]?['category_added'] ?? 'Category added successfully';
  String get categoryUpdated => _localizedValues[locale.languageCode]?['category_updated'] ?? 'Category updated successfully';
  String get categoryDeleted => _localizedValues[locale.languageCode]?['category_deleted'] ?? 'Category deleted successfully';
  String get confirmDeleteCategory => _localizedValues[locale.languageCode]?['confirm_delete_category'] ?? 'Are you sure you want to delete this category?';
  String get categoryAddFailed => _localizedValues[locale.languageCode]?['category_add_failed'] ?? 'Failed to add category';
  String get categoryUpdateFailed => _localizedValues[locale.languageCode]?['category_update_failed'] ?? 'Failed to update category';
  String get categoryDeleteFailed => _localizedValues[locale.languageCode]?['category_delete_failed'] ?? 'Failed to delete category';

  // Image Handling
  String get imageTooLarge => _localizedValues[locale.languageCode]?['image_too_large'] ?? 'Image is too large';
  String get invalidImage => _localizedValues[locale.languageCode]?['invalid_image'] ?? 'Invalid image format';
  String get imageRequired => _localizedValues[locale.languageCode]?['image_required'] ?? 'Image is required';

  // General
  String get save => _localizedValues[locale.languageCode]?['save'] ?? 'Save';
  String get cancel => _localizedValues[locale.languageCode]?['cancel'] ?? 'Cancel';
  String get edit => _localizedValues[locale.languageCode]?['edit'] ?? 'Edit';
  String get delete => _localizedValues[locale.languageCode]?['delete'] ?? 'Delete';
  String get actions => _localizedValues[locale.languageCode]?['actions'] ?? 'Actions';
  String get loading => _localizedValues[locale.languageCode]?['loading'] ?? 'Loading...';
  String get error => _localizedValues[locale.languageCode]?['error'] ?? 'Error';
  String get success => _localizedValues[locale.languageCode]?['success'] ?? 'Success';
  String get fieldRequired => _localizedValues[locale.languageCode]?['field_required'] ?? 'This field is required';
  String get yes => _localizedValues[locale.languageCode]?['yes'] ?? 'Yes';
  String get no => _localizedValues[locale.languageCode]?['no'] ?? 'No';
  String get orders => _localizedValues[locale.languageCode]?['Orders'] ?? 'Orders';
  String get ordersPlural => _localizedValues[locale.languageCode]?['orders'] ?? 'orders';
  String get noOrdersFound => _localizedValues[locale.languageCode]?['No_orders_found'] ?? 'No orders found';
  String get order => _localizedValues[locale.languageCode]?['Order'] ?? 'Order';
  String get customer => _localizedValues[locale.languageCode]?['Customer'] ?? 'Customer:';
  String get phone => _localizedValues[locale.languageCode]?['Phone'] ?? 'Phone:';
  String get address => _localizedValues[locale.languageCode]?['Address'] ?? 'Address:';
  String get status => _localizedValues[locale.languageCode]?['Status'] ?? 'Status:';
  String get date => _localizedValues[locale.languageCode]?['Date'] ?? 'Date:';
  String get total => _localizedValues[locale.languageCode]?['Total'] ?? 'Total:';
  String get notes => _localizedValues[locale.languageCode]?['Notes'] ?? 'Notes:';
  String get orderStatusUpdatedSuccessfully => _localizedValues[locale.languageCode]?['Order_status_updated_successfully'] ?? 'Order status updated successfully';
  String get failedToUpdateOrderStatus => _localizedValues[locale.languageCode]?['Failed_to_update_order_status'] ?? 'Failed to update order status';

  String get errorOccurred => _localizedValues[locale.languageCode]?['errorOccurred'] ?? 'An error occurred';
  // Helper Methods
  String getText(String englishText, String arabicText) {
    if (locale.languageCode == 'ar') {
      return _localizedValues['ar']?[englishText] ?? arabicText;
    }
    return _localizedValues['en']?[englishText] ?? englishText;
  }

  String? translate(String englishText, [String? arabicText]) {
    return _localizedValues[locale.languageCode]?[englishText] ??
        (locale.languageCode == 'ar' ? arabicText : englishText);
  }

  String lowStockNotificationMessage(String productName, int currentStock, int minStock) {
    final template = _localizedValues[locale.languageCode]?['@productName has only @currentStock units left (min: @minStock)']
        ?? '@productName has only @currentStock units left (min: @minStock)';
    return template
        .replaceAll('@productName', productName)
        .replaceAll('@currentStock', currentStock.toString())
        .replaceAll('@minStock', minStock.toString());
  }

  String orderNotificationMessage(String orderId, String customerName, double amount) {
    final amountString = amount.toStringAsFixed(2);
    final template = _localizedValues[locale.languageCode]?['Order #@orderId from @customerName (@amount DZD)'] ??
        (locale.languageCode == 'ar'
            ? 'طلب #@orderId من @customerName (@amount دج)'
            : 'Order #@orderId from @customerName (@amount DZD)');

    return template
        .replaceAll('@orderId', orderId)
        .replaceAll('@customerName', customerName)
        .replaceAll('@amount', amountString);
  }
}

String getLocalizedText(Map<String, String> texts, BuildContext context) {
  final locale = Localizations.localeOf(context).languageCode;
  // Priorité: langue actuelle -> anglais -> première valeur disponible
  return texts[locale] ?? texts['en'] ?? texts.values.first;
}

class _AppLocalizationsDelegate extends LocalizationsDelegate<AppLocalizations> {
  const _AppLocalizationsDelegate();

  @override
  bool isSupported(Locale locale) {
    return ['en', 'ar'].contains(locale.languageCode);
  }

  @override
  Future<AppLocalizations> load(Locale locale) async {
    return AppLocalizations(locale);
  }

  @override
  bool shouldReload(_AppLocalizationsDelegate old) => false;
}