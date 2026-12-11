import 'package:flutter/material.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'dart:convert';
class ImageHelper {
  // Remplacez par l'URL de votre serveur
  static const String baseUrl = 'https://tamer.icu';

  /// Construire l'URL complète de l'image
  static String getFullImageUrl(String imagePath) {
    // Si l'image est déjà une URL complète, la retourner
    if (imagePath.startsWith('http://') || imagePath.startsWith('https://')) {
      return imagePath;
    }

    // Si c'est un chemin relatif, ajouter l'URL de base
    if (imagePath.startsWith('/')) {
      return '$baseUrl$imagePath';
    }

    // Sinon, ajouter le chemin complet
    return '$baseUrl/$imagePath';
  }

  /// Widget pour afficher une image de produit avec gestion d'erreur
  static Widget buildProductImage({
    required String imagePath,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
    Widget? placeholder,
    Widget? errorWidget,
  }) {
    final String fullUrl = getFullImageUrl(imagePath);

    return CachedNetworkImage(
      imageUrl: fullUrl,
      width: width,
      height: height,
      fit: fit,
      placeholder: (context, url) => placeholder ?? Container(
        color: Colors.grey[200],
        child: const Center(
          child: CircularProgressIndicator(),
        ),
      ),
      errorWidget: (context, url, error) => errorWidget ?? Container(
        color: Colors.grey[300],
        child: const Icon(
          Icons.broken_image,
          size: 50,
          color: Colors.grey,
        ),
      ),
    );
  }

  /// Vérifier si une image est en base64
  static bool isBase64Image(String image) {
    return image.startsWith('data:image');
  }

  /// Widget pour afficher une image (base64 ou URL)
  static Widget buildFlexibleImage({
    required String imageSource,
    double? width,
    double? height,
    BoxFit fit = BoxFit.cover,
  }) {
    if (isBase64Image(imageSource)) {
      // C'est une image base64 (pour l'upload)
      final base64Data = imageSource.split(',')[1];
      final bytes = base64Decode(base64Data);

      return Image.memory(
        bytes,
        width: width,
        height: height,
        fit: fit,
      );
    } else {
      // C'est une URL (pour l'affichage)
      return buildProductImage(
        imagePath: imageSource,
        width: width,
        height: height,
        fit: fit,
      );
    }
  }
}

// Import nécessaire pour base64Decode


/// Exemple d'utilisation dans un widget
class ProductImageExample extends StatelessWidget {
  final String imagePath;

  const ProductImageExample({
    Key? key,
    required this.imagePath,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return Column(
      children: [
        // Méthode 1: Image simple
        ImageHelper.buildProductImage(
          imagePath: imagePath,
          width: 200,
          height: 200,
          fit: BoxFit.cover,
        ),

        const SizedBox(height: 20),

        // Méthode 2: Image flexible (base64 ou URL)
        ImageHelper.buildFlexibleImage(
          imageSource: imagePath,
          width: 200,
          height: 200,
          fit: BoxFit.cover,
        ),

        const SizedBox(height: 20),

        // Méthode 3: Image avec personnalisation
        ImageHelper.buildProductImage(
          imagePath: imagePath,
          width: 300,
          height: 200,
          fit: BoxFit.contain,
          placeholder: Container(
            color: Colors.blue[50],
            child: const Center(
              child: Text('Chargement...'),
            ),
          ),
          errorWidget: Container(
            color: Colors.red[50],
            child: const Center(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(Icons.error_outline, size: 40, color: Colors.red),
                  SizedBox(height: 8),
                  Text('Erreur de chargement'),
                ],
              ),
            ),
          ),
        ),
      ],
    );
  }
}

/// GridView de produits avec images
class ProductGridExample extends StatelessWidget {
  final List<String> productImages;

  const ProductGridExample({
    Key? key,
    required this.productImages,
  }) : super(key: key);

  @override
  Widget build(BuildContext context) {
    return GridView.builder(
      gridDelegate: const SliverGridDelegateWithFixedCrossAxisCount(
        crossAxisCount: 2,
        crossAxisSpacing: 10,
        mainAxisSpacing: 10,
        childAspectRatio: 1,
      ),
      itemCount: productImages.length,
      itemBuilder: (context, index) {
        return ClipRRect(
          borderRadius: BorderRadius.circular(12),
          child: ImageHelper.buildProductImage(
            imagePath: productImages[index],
            fit: BoxFit.cover,
          ),
        );
      },
    );
  }
}