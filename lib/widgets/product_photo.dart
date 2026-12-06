import 'package:flutter/material.dart';
import '../core/api_client.dart';
import 'common.dart';

/// Square product thumbnail: the product's photo when it has one, otherwise
/// the usual box icon. Photos are fetched with the user's token because they
/// are private to the shop.
class ProductPhoto extends StatelessWidget {
  const ProductPhoto({
    super.key,
    required this.api,
    required this.product,
    this.size = 46,
    this.radius = 15,
  });
  final ApiClient api;
  final Map product;
  final double size;
  final double radius;

  @override
  Widget build(BuildContext context) {
    final imageFile = product['imageFile'];
    final placeholder = Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        color: const Color(0xffeaf3f1),
        borderRadius: BorderRadius.circular(radius),
      ),
      child: Icon(Icons.inventory_2_outlined, color: green, size: size * .5),
    );
    if (imageFile == null || '$imageFile'.isEmpty) return placeholder;
    final pixels = (size * MediaQuery.devicePixelRatioOf(context)).round();
    return ClipRRect(
      borderRadius: BorderRadius.circular(radius),
      child: Image.network(
        api.productImageUrl(product['id'], imageFile),
        headers: api.authHeaders,
        width: size,
        height: size,
        cacheWidth: pixels,
        fit: BoxFit.cover,
        errorBuilder: (_, __, ___) => placeholder,
        loadingBuilder: (context, child, progress) =>
            progress == null ? child : placeholder,
      ),
    );
  }
}
