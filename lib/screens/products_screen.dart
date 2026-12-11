import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:image_picker/image_picker.dart';
import 'dart:typed_data';
import 'package:cached_network_image/cached_network_image.dart';
import '../providers/product_provider_mysql.dart';
import '../providers/language_provider.dart';
import '../models/product_model.dart';
import '../services/api_service.dart';
import '../utils/app_localizations.dart';

// ================================================
// PRODUCTS SCREEN - VERSION OPTIMISÉE
// Avec: Pagination + Lazy Loading + CachedNetworkImage + Compression
// ================================================

class ProductsScreen extends StatefulWidget {
  @override
  _ProductsScreenState createState() => _ProductsScreenState();
}

class _ProductsScreenState extends State<ProductsScreen> {
  final TextEditingController _searchController = TextEditingController();
  final ScrollController _scrollController = ScrollController();

  String _searchQuery = '';
  bool _isSearchActive = false;

  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      Provider.of<ProductProvider>(context, listen: false)
          .fetchProducts(refresh: true);
    });

    _scrollController.addListener(_onScroll);
  }

  @override
  void dispose() {
    _searchController.dispose();
    _scrollController.dispose();
    super.dispose();
  }

  void _onScroll() {
    if (_scrollController.position.pixels >=
        _scrollController.position.maxScrollExtent - 200) {
      final productProvider =
      Provider.of<ProductProvider>(context, listen: false);

      if (!productProvider.isLoadingMore && productProvider.hasMore) {
        productProvider.loadMore();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final productProvider = Provider.of<ProductProvider>(context);
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;

    return Scaffold(
      appBar: AppBar(
        title: Text(localizations.products),
        actions: [
          IconButton(
            icon: Icon(Icons.refresh),
            onPressed: () {
              productProvider.forceRefresh();
              ScaffoldMessenger.of(context).showSnackBar(
                SnackBar(
                  content: Text(localizations.getText(
                      'Refreshing products...', 'جاري تحديث المنتجات...')),
                  duration: Duration(seconds: 1),
                  backgroundColor: Colors.blue,
                ),
              );
            },
            tooltip: localizations.getText('Refresh', 'تحديث'),
          ),
        ],
      ),
      body: Container(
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
        child: productProvider.isLoading && productProvider.products.isEmpty
            ? Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              CircularProgressIndicator(
                valueColor:
                AlwaysStoppedAnimation<Color>(Color(0xFF667eea)),
              ),
              SizedBox(height: 16),
              Text(
                localizations.loading,
                style:
                TextStyle(fontSize: 16, color: Colors.grey[600]),
              ),
            ],
          ),
        )
            : RefreshIndicator(
          onRefresh: () => productProvider.forceRefresh(),
          child: SingleChildScrollView(
            controller: _scrollController,
            physics: AlwaysScrollableScrollPhysics(),
            padding: EdgeInsets.all(16),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                _buildHeader(
                    context, productProvider, localizations),
                SizedBox(height: 16),
                _buildSearchBar(
                    context, languageProvider, localizations),
                SizedBox(height: 20),
                _buildProductsView(context, productProvider,
                    languageProvider, localizations),

                if (productProvider.isLoadingMore)
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: CircularProgressIndicator(
                        valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF667eea)),
                      ),
                    ),
                  ),

                if (!productProvider.hasMore &&
                    productProvider.products.isNotEmpty)
                  Padding(
                    padding: EdgeInsets.all(16),
                    child: Center(
                      child: Text(
                        languageProvider.isArabic
                            ? 'تم تحميل جميع المنتجات (${productProvider.totalProducts})'
                            : 'All products loaded (${productProvider.totalProducts})',
                        style: TextStyle(
                          color: Colors.grey[600],
                          fontSize: 14,
                        ),
                      ),
                    ),
                  ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget _buildHeader(BuildContext context, ProductProvider productProvider,
      AppLocalizations localizations) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    final stats = productProvider.getStats();

    return Container(
      padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: Column(
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    localizations.products,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 22 : 28,
                      fontWeight: FontWeight.bold,
                      color: Colors.grey[800],
                    ),
                  ),
                  SizedBox(height: 8),
                  Text(
                    '${productProvider.products.length} / ${stats['total']} ${localizations.products.toLowerCase()}',
                    style: TextStyle(
                      fontSize: isSmallScreen ? 14 : 16,
                      color: Colors.grey[600],
                    ),
                  ),
                ],
              ),
              ElevatedButton.icon(
                onPressed: () => _showProductDialog(context),
                icon: Icon(Icons.add, size: isSmallScreen ? 16 : 20),
                label: Text(
                  localizations.addProduct,
                  style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
                ),
                style: ElevatedButton.styleFrom(
                  backgroundColor: Color(0xFF667eea),
                  foregroundColor: Colors.white,
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 16 : 24,
                    vertical: isSmallScreen ? 10 : 12,
                  ),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(10),
                  ),
                  elevation: 5,
                ),
              ),
            ],
          ),
          if (productProvider.hasMore)
            Column(
              children: [
                SizedBox(height: 12),
                LinearProgressIndicator(
                  value: productProvider.getLoadProgress(),
                  backgroundColor: Colors.grey[200],
                  valueColor:
                  AlwaysStoppedAnimation<Color>(Color(0xFF667eea)),
                ),
                SizedBox(height: 4),
                Text(
                  '${(productProvider.getLoadProgress() * 100).toStringAsFixed(0)}% loaded',
                  style:
                  TextStyle(fontSize: 12, color: Colors.grey[600]),
                ),
              ],
            ),
        ],
      ),
    );
  }

  Widget _buildSearchBar(BuildContext context,
      LanguageProvider languageProvider, AppLocalizations localizations) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Container(
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(15),
        boxShadow: [
          BoxShadow(
            color: Colors.grey.withOpacity(0.1),
            blurRadius: 10,
            offset: Offset(0, 5),
          ),
        ],
      ),
      child: TextField(
        controller: _searchController,
        onChanged: (value) {
          setState(() {
            _searchQuery = value.toLowerCase();
            _isSearchActive = value.isNotEmpty;
          });
        },
        textDirection:
        languageProvider.isArabic ? TextDirection.rtl : TextDirection.ltr,
        decoration: InputDecoration(
          hintText: languageProvider.isArabic
              ? 'البحث عن المنتجات...'
              : 'Search products...',
          prefixIcon: Icon(Icons.search,
              color: Color(0xFF667eea), size: isSmallScreen ? 20 : 24),
          suffixIcon: _isSearchActive
              ? IconButton(
            icon: Icon(Icons.clear,
                color: Colors.grey[600],
                size: isSmallScreen ? 20 : 24),
            onPressed: () {
              _searchController.clear();
              setState(() {
                _searchQuery = '';
                _isSearchActive = false;
              });
            },
          )
              : null,
          border: OutlineInputBorder(
            borderRadius: BorderRadius.circular(15),
            borderSide: BorderSide.none,
          ),
          filled: true,
          fillColor: Colors.grey[50],
          contentPadding: EdgeInsets.symmetric(
            horizontal: isSmallScreen ? 12 : 16,
            vertical: isSmallScreen ? 14 : 16,
          ),
          hintStyle: TextStyle(
              color: Colors.grey[500], fontSize: isSmallScreen ? 14 : 16),
        ),
        style: TextStyle(fontSize: isSmallScreen ? 14 : 16),
      ),
    );
  }

  List<ProductModel> _getFilteredProducts(ProductProvider productProvider) {
    if (_searchQuery.isEmpty) return productProvider.products;

    final languageProvider =
    Provider.of<LanguageProvider>(context, listen: false);
    return productProvider.searchProducts(
        _searchQuery, languageProvider.isArabic);
  }

  Widget _buildProductsView(
      BuildContext context,
      ProductProvider productProvider,
      LanguageProvider languageProvider,
      AppLocalizations localizations) {
    final filteredProducts = _getFilteredProducts(productProvider);

    if (productProvider.products.isEmpty && !productProvider.isLoading) {
      return Container(
        height: 400,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 5))
          ],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.inventory, size: 80, color: Colors.grey[400]),
              SizedBox(height: 16),
              Text(localizations.noProducts,
                  style: TextStyle(
                      fontSize: 18,
                      color: Colors.grey[600],
                      fontWeight: FontWeight.w500)),
              SizedBox(height: 8),
              Text('Click "Add Product" to get started',
                  style: TextStyle(fontSize: 14, color: Colors.grey[500])),
            ],
          ),
        ),
      );
    }

    if (filteredProducts.isEmpty && _isSearchActive) {
      return Container(
        height: 300,
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(15),
          boxShadow: [
            BoxShadow(
                color: Colors.grey.withOpacity(0.1),
                blurRadius: 10,
                offset: Offset(0, 5))
          ],
        ),
        child: Center(
          child: Column(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Icon(Icons.search_off, size: 60, color: Colors.grey[400]),
              SizedBox(height: 16),
              Text(
                languageProvider.isArabic
                    ? 'لم يتم العثور على منتجات'
                    : 'No products found',
                style: TextStyle(
                    fontSize: 16,
                    color: Colors.grey[600],
                    fontWeight: FontWeight.w500),
              ),
            ],
          ),
        ),
      );
    }

    return LayoutBuilder(
      builder: (context, constraints) {
        if (constraints.maxWidth < 600) {
          return _buildProductsList(
              context, filteredProducts, languageProvider, localizations);
        } else {
          return _buildProductsGrid(
            context,
            filteredProducts,
            languageProvider,
            localizations,
            crossAxisCount: constraints.maxWidth < 900
                ? 2
                : constraints.maxWidth < 1200
                ? 3
                : 4,
          );
        }
      },
    );
  }

  Widget _buildProductsGrid(
      BuildContext context,
      List<ProductModel> products,
      LanguageProvider languageProvider,
      AppLocalizations localizations,
      {int crossAxisCount = 3}) {
    return GridView.builder(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      gridDelegate: SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: crossAxisCount,
        crossAxisSpacing: 16,
        mainAxisSpacing: 16,
        childAspectRatio: 0.75,
      ),
      itemCount: products.length,
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductCard(
            context, product, languageProvider, localizations);
      },
    );
  }

  Widget _buildProductsList(
      BuildContext context,
      List<ProductModel> products,
      LanguageProvider languageProvider,
      AppLocalizations localizations) {
    return ListView.separated(
      shrinkWrap: true,
      physics: NeverScrollableScrollPhysics(),
      itemCount: products.length,
      separatorBuilder: (context, index) => SizedBox(height: 12),
      itemBuilder: (context, index) {
        final product = products[index];
        return _buildProductListTile(
            context, product, languageProvider, localizations);
      },
    );
  }

  Widget _buildProductCard(
      BuildContext context,
      ProductModel product,
      LanguageProvider languageProvider,
      AppLocalizations localizations) {
    final isSmallScreen = MediaQuery.of(context).size.width < 400;

    return Card(
      elevation: 8,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 3,
            child: Container(
              width: double.infinity,
              decoration: BoxDecoration(
                borderRadius:
                BorderRadius.vertical(top: Radius.circular(15)),
                color: Colors.grey[100],
              ),
              child: product.hasImages()
                  ? ClipRRect(
                borderRadius:
                BorderRadius.vertical(top: Radius.circular(15)),
                child: CachedNetworkImage(
                  imageUrl: ApiService.getImageUrl(
                      product.getImageUrl(0)),
                  fit: BoxFit.cover,
                  placeholder: (context, url) => Container(
                    color: Colors.grey[200],
                    child: Center(
                      child: CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF667eea)),
                      ),
                    ),
                  ),
                  errorWidget: (context, url, error) {
                    return Container(
                      color: Colors.grey[300],
                      child: Column(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: [
                          Icon(Icons.broken_image,
                              color: Colors.red[300], size: 30),
                          SizedBox(height: 4),
                          Text('Image error',
                              style: TextStyle(
                                  fontSize: 10,
                                  color: Colors.grey[600])),
                        ],
                      ),
                    );
                  },
                ),
              )
                  : Icon(Icons.image, size: 50, color: Colors.grey[400]),
            ),
          ),
          Expanded(
            flex: 3,
            child: Padding(
              padding: EdgeInsets.all(isSmallScreen ? 8 : 12),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    product.getName(languageProvider.isArabic),
                    style: TextStyle(
                        fontSize: isSmallScreen ? 14 : 16,
                        fontWeight: FontWeight.bold),
                    maxLines: 2,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: isSmallScreen ? 4 : 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        languageProvider.isArabic ? 'السعر:' : 'Price:',
                        style: TextStyle(
                            fontSize: isSmallScreen ? 10 : 12,
                            color: Colors.grey[600]),
                      ),
                      Text(
                        product.getFormattedPrice(),
                        style: TextStyle(
                          fontSize: isSmallScreen ? 12 : 14,
                          fontWeight: FontWeight.bold,
                          color: Color(0xFF667eea),
                        ),
                      ),
                    ],
                  ),
                  SizedBox(height: 4),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceBetween,
                    children: [
                      Text(
                        languageProvider.isArabic ? 'الوحدة:' : 'Unit:',
                        style: TextStyle(
                            fontSize: isSmallScreen ? 10 : 12,
                            color: Colors.grey[600]),
                      ),
                      Text(
                        '${product.unit.toStringAsFixed(1)}',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 12 : 14,
                          fontWeight: FontWeight.bold,
                          color: Colors.purple,
                        ),
                      ),
                    ],
                  ),
                  Spacer(),
                  Container(
                    padding: EdgeInsets.symmetric(
                      horizontal: isSmallScreen ? 6 : 8,
                      vertical: isSmallScreen ? 2 : 4,
                    ),
                    decoration: BoxDecoration(
                      color: product.isInStock() ? Colors.green : Colors.red,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Text(
                      product.quantity > 0
                          ? '${product.quantity} ${languageProvider.isArabic ? "متوفر" : "in stock"}'
                          : product.getStockStatus(languageProvider.isArabic),
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: isSmallScreen ? 10 : 12,
                        fontWeight: FontWeight.bold,
                      ),
                    ),
                  ),
                  SizedBox(height: isSmallScreen ? 6 : 8),
                  Row(
                    mainAxisAlignment: MainAxisAlignment.spaceEvenly,
                    children: [
                      _buildActionButton(
                        icon: Icons.visibility,
                        color: Colors.blue,
                        onPressed: () =>
                            _showProductDetails(context, product),
                        size: isSmallScreen ? 30 : 36,
                      ),
                      _buildActionButton(
                        icon: Icons.edit,
                        color: Colors.orange,
                        onPressed: () =>
                            _showProductDialog(context, product: product),
                        size: isSmallScreen ? 30 : 36,
                      ),
                      _buildActionButton(
                        icon: Icons.delete,
                        color: Colors.red,
                        onPressed: () =>
                            _deleteProduct(context, product),
                        size: isSmallScreen ? 30 : 36,
                      ),
                    ],
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildProductListTile(
      BuildContext context,
      ProductModel product,
      LanguageProvider languageProvider,
      AppLocalizations localizations) {
    final isSmallScreen = MediaQuery.of(context).size.width < 400;

    return Card(
      elevation: 4,
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      child: ListTile(
        contentPadding: EdgeInsets.all(isSmallScreen ? 8 : 16),
        leading: Container(
          width: isSmallScreen ? 50 : 60,
          height: isSmallScreen ? 50 : 60,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(8),
            color: Colors.grey[100],
          ),
          child: product.hasImages()
              ? ClipRRect(
            borderRadius: BorderRadius.circular(8),
            child: CachedNetworkImage(
              imageUrl:
              ApiService.getImageUrl(product.getImageUrl(0)),
              fit: BoxFit.cover,
              placeholder: (context, url) => Center(
                child:
                CircularProgressIndicator(strokeWidth: 2),
              ),
              errorWidget: (context, url, error) =>
                  Icon(Icons.error, color: Colors.red),
            ),
          )
              : Icon(Icons.image, color: Colors.grey[400]),
        ),
        title: Text(
          product.getName(languageProvider.isArabic),
          style: TextStyle(
              fontWeight: FontWeight.bold,
              fontSize: isSmallScreen ? 14 : 16),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
        subtitle: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            SizedBox(height: 4),
            Row(
              children: [
                Text(
                  product.getFormattedPrice(),
                  style: TextStyle(
                    fontWeight: FontWeight.bold,
                    color: Color(0xFF667eea),
                    fontSize: isSmallScreen ? 12 : 14,
                  ),
                ),
                SizedBox(width: 8),
                Text(
                  'U:${product.unit.toStringAsFixed(1)}',
                  style: TextStyle(
                      fontSize: isSmallScreen ? 10 : 12,
                      color: Colors.purple),
                ),
                Spacer(),
                Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: isSmallScreen ? 6 : 8,
                    vertical: isSmallScreen ? 1 : 2,
                  ),
                  decoration: BoxDecoration(
                    color:
                    product.isInStock() ? Colors.green : Colors.red,
                    borderRadius: BorderRadius.circular(10),
                  ),
                  child: Text(
                    '${product.quantity}',
                    style: TextStyle(
                        color: Colors.white,
                        fontSize: isSmallScreen ? 10 : 12),
                  ),
                ),
              ],
            ),
          ],
        ),
        trailing: isSmallScreen
            ? PopupMenuButton<String>(
          iconSize: 20,
          onSelected: (value) {
            switch (value) {
              case 'view':
                _showProductDetails(context, product);
                break;
              case 'edit':
                _showProductDialog(context, product: product);
                break;
              case 'delete':
                _deleteProduct(context, product);
                break;
            }
          },
          itemBuilder: (context) => [
            PopupMenuItem(
              value: 'view',
              child: Row(children: [
                Icon(Icons.visibility, color: Colors.blue, size: 18),
                SizedBox(width: 8),
                Text(localizations.viewDetails,
                    style: TextStyle(fontSize: 14)),
              ]),
            ),
            PopupMenuItem(
              value: 'edit',
              child: Row(children: [
                Icon(Icons.edit, color: Colors.orange, size: 18),
                SizedBox(width: 8),
                Text(localizations.edit,
                    style: TextStyle(fontSize: 14)),
              ]),
            ),
            PopupMenuItem(
              value: 'delete',
              child: Row(children: [
                Icon(Icons.delete, color: Colors.red, size: 18),
                SizedBox(width: 8),
                Text(localizations.delete,
                    style: TextStyle(fontSize: 14)),
              ]),
            ),
          ],
        )
            : null,
      ),
    );
  }

  Widget _buildActionButton({
    required IconData icon,
    required Color color,
    required VoidCallback onPressed,
    required double size,
  }) {
    return Container(
      width: size,
      height: size,
      child: IconButton(
        icon: Icon(icon, size: size * 0.5),
        color: Colors.white,
        onPressed: onPressed,
        style: IconButton.styleFrom(
          backgroundColor: color,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(8)),
        ),
      ),
    );
  }

  void _showProductDialog(BuildContext context, {ProductModel? product}) {
    showDialog(
      context: context,
      builder: (context) => ProductDialog(product: product),
    );
  }

  void _showProductDetails(BuildContext context, ProductModel product) {
    showDialog(
      context: context,
      builder: (context) => ProductDetailsDialog(product: product),
    );
  }

  // ============================================================
  // ✅ DELETE PRODUCT — VERSION CORRIGÉE
  // ============================================================
  void _deleteProduct(BuildContext context, ProductModel product) {
    final localizations = AppLocalizations.of(context)!;

    if (product.id == null || product.id!.isEmpty) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(
          content: Text('Error: Product ID is missing'),
          backgroundColor: Colors.red,
          behavior: SnackBarBehavior.floating,
          shape:
          RoundedRectangleBorder(borderRadius: BorderRadius.circular(10)),
        ),
      );
      return;
    }

    showDialog(
      context: context,
      builder: (dialogContext) => AlertDialog(
        shape:
        RoundedRectangleBorder(borderRadius: BorderRadius.circular(15)),
        title: Row(
          children: [
            Icon(Icons.delete, color: Colors.red),
            SizedBox(width: 10),
            Text(localizations.delete),
          ],
        ),
        content: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(localizations.confirmDeleteProduct),
            SizedBox(height: 8),
            Text(
              'Product: ${product.getName(Provider.of<LanguageProvider>(context, listen: false).isArabic)}',
              style:
              TextStyle(fontWeight: FontWeight.bold, fontSize: 14),
            ),
          ],
        ),
        actions: [
          TextButton(
            onPressed: () => Navigator.pop(dialogContext),
            child: Text(localizations.no),
          ),
          ElevatedButton(
            onPressed: () async {
              // ✅ FIX PRINCIPAL: Capturer tout AVANT tout await ou Navigator.pop
              // pour éviter "use of context after async gap"
              final productProvider =
              Provider.of<ProductProvider>(context, listen: false);
              final messenger = ScaffoldMessenger.of(context);
              final String productId = product.id!;

              // ✅ Fermer le dialog de confirmation
              Navigator.pop(dialogContext);

              // ✅ Afficher le loading spinner
              showDialog(
                context: context,
                barrierDismissible: false,
                builder: (_) => Center(
                  child: Container(
                    padding: EdgeInsets.all(24),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(12),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        CircularProgressIndicator(
                          valueColor: AlwaysStoppedAnimation<Color>(
                              Color(0xFF667eea)),
                        ),
                        SizedBox(height: 16),
                        Text('Deleting product...'),
                      ],
                    ),
                  ),
                ),
              );

              try {
                // ✅ Appel API avec le provider capturé (pas Provider.of(context) ici)
                bool success =
                await productProvider.deleteProduct(productId);

                // ✅ Fermer le loading dialog en sécurité
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }

                // ✅ Afficher le résultat avec le messenger capturé
                messenger.showSnackBar(
                  SnackBar(
                    content: Text(success
                        ? localizations.productDeleted
                        : localizations.productDeleteFailed),
                    backgroundColor:
                    success ? Colors.green : Colors.red,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                );
              } catch (e) {
                // ✅ Fermer le loading même en cas d'erreur
                if (Navigator.canPop(context)) {
                  Navigator.pop(context);
                }

                messenger.showSnackBar(
                  SnackBar(
                    content: Text('Error: ${e.toString()}'),
                    backgroundColor: Colors.red,
                    behavior: SnackBarBehavior.floating,
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(10)),
                  ),
                );
              }
            },
            style:
            ElevatedButton.styleFrom(backgroundColor: Colors.red),
            child: Text(localizations.yes,
                style: TextStyle(color: Colors.white)),
          ),
        ],
      ),
    );
  }
}

// ================================================
// PRODUCT DIALOG - AVEC COMPRESSION D'IMAGES
// ================================================

class ProductDialog extends StatefulWidget {
  final ProductModel? product;

  const ProductDialog({Key? key, this.product}) : super(key: key);

  @override
  _ProductDialogState createState() => _ProductDialogState();
}

class _ProductDialogState extends State<ProductDialog> {
  final _formKey = GlobalKey<FormState>();
  final _nameEnController = TextEditingController();
  final _nameArController = TextEditingController();
  final _descriptionEnController = TextEditingController();
  final _descriptionArController = TextEditingController();
  final _priceController = TextEditingController();
  final _unitController = TextEditingController();
  final _quantityController = TextEditingController();

  List<String> _imageUrls = [];
  List<Uint8List> _imagesToUpload = [];

  bool _isLoading = false;
  bool _isUploadingImages = false;

  @override
  void initState() {
    super.initState();
    if (widget.product != null) {
      _nameEnController.text = widget.product!.nameEn ?? '';
      _nameArController.text = widget.product!.nameAr;
      _descriptionEnController.text = widget.product!.descriptionEn ?? '';
      _descriptionArController.text = widget.product!.descriptionAr ?? '';
      _priceController.text = widget.product!.price.toString();
      _unitController.text = widget.product!.unit.toString();
      _quantityController.text = widget.product!.quantity.toString();
      _imageUrls = List.from(widget.product!.images);
    }
  }

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Dialog(
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 10 : 20,
        vertical: isSmallScreen ? 10 : 20,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isSmallScreen ? double.infinity : 800,
          maxHeight: MediaQuery.of(context).size.height * 0.9,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                ),
                borderRadius:
                BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Icon(
                    widget.product == null ? Icons.add_box : Icons.edit,
                    color: Colors.white,
                    size: isSmallScreen ? 24 : 28,
                  ),
                  SizedBox(width: 12),
                  Text(
                    widget.product == null
                        ? localizations.addProduct
                        : localizations.editProduct,
                    style: TextStyle(
                      fontSize: isSmallScreen ? 18 : 22,
                      fontWeight: FontWeight.bold,
                      color: Colors.white,
                    ),
                  ),
                  Spacer(),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close,
                        color: Colors.white,
                        size: isSmallScreen ? 20 : 24),
                  ),
                ],
              ),
            ),
            Expanded(
              child: Form(
                key: _formKey,
                child: SingleChildScrollView(
                  padding: EdgeInsets.all(isSmallScreen ? 12 : 20),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        localizations.getText(
                            'Product Information', 'معلومات المنتج'),
                        style: TextStyle(
                          fontSize: isSmallScreen ? 16 : 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 16),
                      _buildTextFormField(context,
                          controller: _nameEnController,
                          label: localizations.productNameEn,
                          icon: Icons.title,
                          isRequired: false),
                      SizedBox(height: 16),
                      _buildTextFormField(context,
                          controller: _nameArController,
                          label: localizations.productNameAr,
                          icon: Icons.title,
                          textDirection: TextDirection.rtl,
                          isRequired: true,
                          validator: (value) {
                            if (value?.isEmpty == true)
                              return localizations.fieldRequired;
                            return null;
                          }),
                      SizedBox(height: 24),
                      Text(
                        localizations.getText(
                            'Pricing & Stock', 'التسعير والمخزون'),
                        style: TextStyle(
                          fontSize: isSmallScreen ? 16 : 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 16),
                      _buildTextFormField(context,
                          controller: _priceController,
                          label: languageProvider.isArabic
                              ? 'سعر البيع'
                              : 'Sale Price',
                          icon: Icons.attach_money,
                          suffixText: 'DA',
                          keyboardType:
                          TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            if (value?.isEmpty == true)
                              return localizations.fieldRequired;
                            if (double.tryParse(value!) == null)
                              return localizations.invalidPrice;
                            return null;
                          }),
                      SizedBox(height: 16),
                      _buildTextFormField(context,
                          controller: _unitController,
                          label: languageProvider.isArabic
                              ? 'الوحدة'
                              : 'Unit',
                          icon: Icons.straighten,
                          keyboardType:
                          TextInputType.numberWithOptions(decimal: true),
                          validator: (value) {
                            if (value?.isEmpty == true)
                              return localizations.fieldRequired;
                            if (double.tryParse(value!) == null)
                              return 'Invalid unit';
                            return null;
                          }),
                      SizedBox(height: 16),
                      _buildTextFormField(context,
                          controller: _quantityController,
                          label: localizations.quantity,
                          icon: Icons.inventory,
                          keyboardType: TextInputType.number,
                          validator: (value) {
                            if (value?.isEmpty == true)
                              return localizations.fieldRequired;
                            if (int.tryParse(value!) == null)
                              return localizations.invalidQuantity;
                            return null;
                          }),
                      SizedBox(height: 24),
                      Text(
                        localizations.getText('Descriptions', 'الوصف'),
                        style: TextStyle(
                          fontSize: isSmallScreen ? 16 : 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 16),
                      _buildTextFormField(context,
                          controller: _descriptionEnController,
                          label: localizations.descriptionEn,
                          icon: Icons.description,
                          maxLines: 3,
                          isRequired: false),
                      SizedBox(height: 16),
                      _buildTextFormField(context,
                          controller: _descriptionArController,
                          label: localizations.descriptionAr,
                          icon: Icons.description,
                          maxLines: 3,
                          textDirection: TextDirection.rtl,
                          isRequired: false),
                      SizedBox(height: 24),
                      Text(
                        '${localizations.images} (Max 4)',
                        style: TextStyle(
                          fontSize: isSmallScreen ? 16 : 18,
                          fontWeight: FontWeight.bold,
                          color: Colors.grey[800],
                        ),
                      ),
                      SizedBox(height: 16),
                      _buildImageSection(context, isSmallScreen),
                    ],
                  ),
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
              decoration: BoxDecoration(
                color: Colors.grey[50],
                borderRadius:
                BorderRadius.vertical(bottom: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Expanded(
                    child: OutlinedButton(
                      onPressed: () => Navigator.pop(context),
                      style: OutlinedButton.styleFrom(
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: Text(localizations.cancel),
                    ),
                  ),
                  SizedBox(width: 16),
                  Expanded(
                    child: ElevatedButton(
                      onPressed: (_isLoading || _isUploadingImages)
                          ? null
                          : _saveProduct,
                      style: ElevatedButton.styleFrom(
                        backgroundColor: Color(0xFF667eea),
                        padding: EdgeInsets.symmetric(vertical: 16),
                        shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(12)),
                      ),
                      child: (_isLoading || _isUploadingImages)
                          ? SizedBox(
                        height: 20,
                        width: 20,
                        child: CircularProgressIndicator(
                            color: Colors.white, strokeWidth: 2),
                      )
                          : Text(
                        localizations.save,
                        style: TextStyle(
                            color: Colors.white,
                            fontSize: 16,
                            fontWeight: FontWeight.bold),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildTextFormField(
      BuildContext context, {
        required TextEditingController controller,
        required String label,
        required IconData icon,
        TextDirection? textDirection,
        String? suffixText,
        TextInputType? keyboardType,
        int? maxLines = 1,
        String? Function(String?)? validator,
        bool isRequired = true,
      }) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;
    final localizations = AppLocalizations.of(context)!;

    return TextFormField(
      controller: controller,
      textDirection: textDirection,
      keyboardType: keyboardType,
      maxLines: maxLines,
      decoration: InputDecoration(
        labelText: label +
            (isRequired
                ? ' *'
                : ' (${localizations.getText("Optional", "اختياري")})'),
        prefixIcon: Icon(icon, size: isSmallScreen ? 20 : 24),
        suffixText: suffixText,
        border:
        OutlineInputBorder(borderRadius: BorderRadius.circular(12)),
        filled: true,
        fillColor: Colors.grey[50],
        contentPadding: EdgeInsets.symmetric(
          vertical: isSmallScreen ? 14 : 16,
          horizontal: isSmallScreen ? 12 : 16,
        ),
      ),
      validator: isRequired ? validator : null,
    );
  }

  Widget _buildImageSection(BuildContext context, bool isSmallScreen) {
    final imageSize = isSmallScreen ? 80.0 : 120.0;
    final totalImages = _imageUrls.length + _imagesToUpload.length;

    return Column(
      children: [
        if (totalImages > 0)
          Container(
            height: imageSize,
            child: ListView.builder(
              scrollDirection: Axis.horizontal,
              itemCount: totalImages,
              itemBuilder: (context, index) {
                return Container(
                  margin: EdgeInsets.only(right: 12),
                  child: Stack(
                    children: [
                      ClipRRect(
                        borderRadius: BorderRadius.circular(12),
                        child: _buildImageWidget(index, imageSize),
                      ),
                      Positioned(
                        top: 8,
                        right: 8,
                        child: GestureDetector(
                          onTap: () => _removeImage(index),
                          child: Container(
                            padding: EdgeInsets.all(4),
                            decoration: BoxDecoration(
                              color: Colors.red,
                              shape: BoxShape.circle,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withOpacity(0.3),
                                  blurRadius: 4,
                                ),
                              ],
                            ),
                            child: Icon(
                              Icons.close,
                              color: Colors.white,
                              size: isSmallScreen ? 14 : 16,
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                );
              },
            ),
          ),
        SizedBox(height: 12),
        if (totalImages < 4)
          GestureDetector(
            onTap: _isUploadingImages ? null : _pickImage,
            child: Container(
              height: imageSize,
              width: double.infinity,
              decoration: BoxDecoration(
                border: Border.all(
                  color: _isUploadingImages
                      ? Colors.grey[300]!
                      : Color(0xFF667eea),
                  width: 2,
                ),
                borderRadius: BorderRadius.circular(12),
                color: Colors.grey[50],
              ),
              child: _isUploadingImages
                  ? Center(
                child: Column(
                  mainAxisAlignment: MainAxisAlignment.center,
                  children: [
                    CircularProgressIndicator(
                        strokeWidth: 2,
                        valueColor: AlwaysStoppedAnimation<Color>(
                            Color(0xFF667eea))),
                    SizedBox(height: 8),
                    Text('Compressing...',
                        style: TextStyle(
                            color: Colors.grey[600], fontSize: 12)),
                  ],
                ),
              )
                  : Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.add_photo_alternate,
                      size: isSmallScreen ? 30 : 40,
                      color: Color(0xFF667eea)),
                  SizedBox(height: 8),
                  Text('Add Image',
                      style: TextStyle(
                          color: Color(0xFF667eea),
                          fontSize: isSmallScreen ? 14 : 16,
                          fontWeight: FontWeight.w500)),
                  Text('$totalImages/4',
                      style: TextStyle(
                          color: Colors.grey[500],
                          fontSize: isSmallScreen ? 10 : 12)),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildImageWidget(int index, double size) {
    if (index < _imageUrls.length) {
      final imageUrl = ApiService.getImageUrl(_imageUrls[index]);
      return CachedNetworkImage(
        imageUrl: imageUrl,
        width: size,
        height: size,
        fit: BoxFit.cover,
        placeholder: (context, url) => Container(
          width: size,
          height: size,
          color: Colors.grey[200],
          child: Center(child: CircularProgressIndicator(strokeWidth: 2)),
        ),
        errorWidget: (context, url, error) => Container(
          width: size,
          height: size,
          color: Colors.grey[300],
          child: Icon(Icons.error, color: Colors.red),
        ),
      );
    } else {
      final bytesIndex = index - _imageUrls.length;
      return Image.memory(
        _imagesToUpload[bytesIndex],
        width: size,
        height: size,
        fit: BoxFit.cover,
      );
    }
  }

  void _removeImage(int index) {
    setState(() {
      if (index < _imageUrls.length) {
        _imageUrls.removeAt(index);
      } else {
        final bytesIndex = index - _imageUrls.length;
        _imagesToUpload.removeAt(bytesIndex);
      }
    });
  }

  void _pickImage() async {
    final ImagePicker picker = ImagePicker();
    final XFile? image = await picker.pickImage(
      source: ImageSource.gallery,
      imageQuality: 60,
      maxWidth: 800,
      maxHeight: 800,
    );

    if (image != null) {
      try {
        setState(() => _isUploadingImages = true);

        Uint8List imageBytes = await image.readAsBytes();

        final compressed = await ApiService.compressImage(imageBytes,
            quality: 70, minWidth: 800, minHeight: 800);

        if (compressed != null) {
          double sizeInKB = compressed.length / 1024;

          if (sizeInKB > 2000) {
            ScaffoldMessenger.of(context).showSnackBar(
              SnackBar(
                content: Text(
                    'Image trop grande (${sizeInKB.toStringAsFixed(0)} KB). Max 2 MB.'),
                backgroundColor: Colors.orange,
              ),
            );
            setState(() => _isUploadingImages = false);
            return;
          }

          setState(() {
            _imagesToUpload.add(compressed);
            _isUploadingImages = false;
          });
        } else {
          throw Exception('Compression failed');
        }
      } catch (e) {
        ScaffoldMessenger.of(context).showSnackBar(
          SnackBar(
              content: Text('Failed to load image'),
              backgroundColor: Colors.red),
        );
        setState(() => _isUploadingImages = false);
      }
    }
  }

  void _saveProduct() async {
    if (_formKey.currentState!.validate()) {
      setState(() {
        _isLoading = true;
        _isUploadingImages = true;
      });

      final localizations = AppLocalizations.of(context)!;

      // ✅ Capturer avant tout await
      final productProvider =
      Provider.of<ProductProvider>(context, listen: false);
      final messenger = ScaffoldMessenger.of(context);

      try {
        List<String> uploadedImageUrls = List.from(_imageUrls);

        if (_imagesToUpload.isNotEmpty) {
          for (int i = 0; i < _imagesToUpload.length; i++) {
            final imageBytes = _imagesToUpload[i];
            final filename =
                'image_${DateTime.now().millisecondsSinceEpoch}_$i.jpg';

            final uploadResponse = await ApiService.uploadImage(
              imageBytes,
              filename,
              autoCompress: false,
            );

            if (uploadResponse['success']) {
              final imageUrl = uploadResponse['data']['url'];
              uploadedImageUrls.add(imageUrl);
            } else {
              throw Exception(
                  'Failed to upload image $i: ${uploadResponse['message']}');
            }
          }
        }

        setState(() => _isUploadingImages = false);

        final product = ProductModel(
          id: widget.product?.id,
          nameEn: _nameEnController.text.trim().isEmpty
              ? null
              : _nameEnController.text.trim(),
          nameAr: _nameArController.text.trim(),
          descriptionEn: _descriptionEnController.text.trim().isEmpty
              ? null
              : _descriptionEnController.text.trim(),
          descriptionAr: _descriptionArController.text.trim().isEmpty
              ? null
              : _descriptionArController.text.trim(),
          price: double.parse(_priceController.text),
          unit: double.parse(_unitController.text),
          quantity: int.parse(_quantityController.text),
          images: uploadedImageUrls,
          createdAt: widget.product?.createdAt ?? DateTime.now(),
        );

        bool success;
        if (widget.product == null) {
          success = await productProvider.addProduct(product);
        } else {
          success = await productProvider.updateProduct(product);
        }

        setState(() => _isLoading = false);
        Navigator.pop(context);

        messenger.showSnackBar(
          SnackBar(
            content: Text(
              success
                  ? (widget.product == null
                  ? localizations.productAdded
                  : localizations.productUpdated)
                  : (widget.product == null
                  ? localizations.productAddFailed
                  : localizations.productUpdateFailed),
            ),
            backgroundColor: success ? Colors.green : Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        );
      } catch (e) {
        setState(() {
          _isLoading = false;
          _isUploadingImages = false;
        });

        messenger.showSnackBar(
          SnackBar(
            content: Text('Error: ${e.toString()}'),
            backgroundColor: Colors.red,
            behavior: SnackBarBehavior.floating,
            shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10)),
          ),
        );
      }
    }
  }
}

// ================================================
// PRODUCT DETAILS DIALOG
// ================================================

class ProductDetailsDialog extends StatelessWidget {
  final ProductModel product;

  const ProductDetailsDialog({Key? key, required this.product})
      : super(key: key);

  @override
  Widget build(BuildContext context) {
    final languageProvider = Provider.of<LanguageProvider>(context);
    final localizations = AppLocalizations.of(context)!;
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Dialog(
      shape:
      RoundedRectangleBorder(borderRadius: BorderRadius.circular(20)),
      insetPadding: EdgeInsets.symmetric(
        horizontal: isSmallScreen ? 10 : 20,
        vertical: isSmallScreen ? 10 : 20,
      ),
      child: ConstrainedBox(
        constraints: BoxConstraints(
          maxWidth: isSmallScreen ? double.infinity : 700,
          maxHeight: MediaQuery.of(context).size.height * 0.8,
        ),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 16 : 20),
              decoration: BoxDecoration(
                gradient: LinearGradient(
                  colors: [Color(0xFF667eea), Color(0xFF764ba2)],
                ),
                borderRadius:
                BorderRadius.vertical(top: Radius.circular(20)),
              ),
              child: Row(
                children: [
                  Icon(Icons.info,
                      color: Colors.white, size: isSmallScreen ? 24 : 28),
                  SizedBox(width: 12),
                  Expanded(
                    child: Text(
                      localizations.productDetails,
                      style: TextStyle(
                        fontSize: isSmallScreen ? 18 : 22,
                        fontWeight: FontWeight.bold,
                        color: Colors.white,
                      ),
                    ),
                  ),
                  IconButton(
                    onPressed: () => Navigator.pop(context),
                    icon: Icon(Icons.close,
                        color: Colors.white,
                        size: isSmallScreen ? 20 : 24),
                  ),
                ],
              ),
            ),
            Expanded(
              child: SingleChildScrollView(
                padding: EdgeInsets.all(isSmallScreen ? 12 : 20),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    if (product.hasImages()) ...[
                      Container(
                        height: isSmallScreen ? 180 : 250,
                        child: PageView.builder(
                          itemCount: product.getImageCount(),
                          itemBuilder: (context, index) {
                            return Container(
                              margin: EdgeInsets.symmetric(horizontal: 4),
                              child: ClipRRect(
                                borderRadius: BorderRadius.circular(15),
                                child: CachedNetworkImage(
                                  imageUrl: ApiService.getImageUrl(
                                      product.getImageUrl(index)),
                                  fit: BoxFit.cover,
                                  placeholder: (context, url) => Container(
                                    color: Colors.grey[200],
                                    child: Center(
                                        child: CircularProgressIndicator()),
                                  ),
                                  errorWidget: (context, url, error) =>
                                      Container(
                                        color: Colors.grey[300],
                                        child: Column(
                                          mainAxisAlignment:
                                          MainAxisAlignment.center,
                                          children: [
                                            Icon(Icons.error,
                                                color: Colors.red),
                                            SizedBox(height: 8),
                                            Text('Image error',
                                                style:
                                                TextStyle(fontSize: 12)),
                                          ],
                                        ),
                                      ),
                                ),
                              ),
                            );
                          },
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 12 : 20),
                      Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: List.generate(
                          product.getImageCount(),
                              (index) => Container(
                            margin: EdgeInsets.symmetric(horizontal: 4),
                            width: 8,
                            height: 8,
                            decoration: BoxDecoration(
                              color: Colors.grey[400],
                              shape: BoxShape.circle,
                            ),
                          ),
                        ),
                      ),
                      SizedBox(height: isSmallScreen ? 16 : 24),
                    ],
                    _buildDetailSection(context,
                        label: localizations.productName,
                        value:
                        product.getName(languageProvider.isArabic),
                        icon: Icons.title),
                    _buildDetailSection(context,
                        label: languageProvider.isArabic
                            ? 'سعر البيع'
                            : 'Sale Price',
                        value: product.getFormattedPrice(),
                        icon: Icons.attach_money),
                    Row(
                      children: [
                        Expanded(
                          child: _buildDetailSection(context,
                              label: languageProvider.isArabic
                                  ? 'الوحدة'
                                  : 'Unit',
                              value: product.unit.toString(),
                              icon: Icons.straighten),
                        ),
                        SizedBox(width: 16),
                        Expanded(
                          child: _buildDetailSection(context,
                              label: localizations.quantity,
                              value: product.quantity.toString(),
                              icon: Icons.inventory),
                        ),
                      ],
                    ),
                    _buildDetailSection(context,
                        label: localizations.description,
                        value: product
                            .getDescription(languageProvider.isArabic),
                        icon: Icons.description),
                    _buildDetailSection(context,
                        label: localizations.createdAt,
                        value: product.createdAt
                            .toString()
                            .substring(0, 19),
                        icon: Icons.calendar_today),
                  ],
                ),
              ),
            ),
            Container(
              padding: EdgeInsets.all(isSmallScreen ? 12 : 20),
              child: SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: () => Navigator.pop(context),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: Color(0xFF667eea),
                    padding: EdgeInsets.symmetric(
                        vertical: isSmallScreen ? 14 : 16),
                    shape: RoundedRectangleBorder(
                        borderRadius: BorderRadius.circular(12)),
                  ),
                  child: Text(
                    localizations.close,
                    style: TextStyle(
                      color: Colors.white,
                      fontSize: isSmallScreen ? 14 : 16,
                      fontWeight: FontWeight.bold,
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _buildDetailSection(
      BuildContext context, {
        required String label,
        required String value,
        required IconData icon,
        Color? color,
      }) {
    final isSmallScreen = MediaQuery.of(context).size.width < 600;

    return Container(
      margin: EdgeInsets.only(bottom: isSmallScreen ? 12 : 20),
      padding: EdgeInsets.all(isSmallScreen ? 12 : 16),
      decoration: BoxDecoration(
        color: Colors.grey[50],
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: Colors.grey[200]!),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Icon(icon,
                  size: isSmallScreen ? 18 : 20,
                  color: color ?? Color(0xFF667eea)),
              SizedBox(width: 8),
              Text(
                label,
                style: TextStyle(
                  fontSize: isSmallScreen ? 12 : 14,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey[600],
                ),
              ),
            ],
          ),
          SizedBox(height: isSmallScreen ? 6 : 8),
          Text(
            value.isEmpty ? 'N/A' : value,
            style: TextStyle(
              fontSize: isSmallScreen ? 14 : 16,
              color: color ?? Colors.grey[800],
              fontWeight:
              color != null ? FontWeight.bold : FontWeight.normal,
            ),
          ),
        ],
      ),
    );
  }
}