import 'package:flutter/material.dart';
import 'product_details/new_product_details/digital_product/digital_product_details_screen.dart';

class DigitalProductDetails extends StatelessWidget {
  final String slug;

  const DigitalProductDetails({super.key, required this.slug});

  @override
  Widget build(BuildContext context) {
    return DigitalProductDetailsScreen(slug: slug);
  }
}
