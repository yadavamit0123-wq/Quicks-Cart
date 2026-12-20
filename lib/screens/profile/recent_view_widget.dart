import 'package:active_ecommerce_cms_demo_app/helpers/main_helpers.dart';
import 'package:flutter/material.dart';
import '../../my_theme.dart';
import '../product/last_view_product.dart';
import '../product/product_details/new_product_details/product_details_screen.dart';

class ProfileRecentlyViewedSection extends StatefulWidget {
  final List<dynamic> products;
  const ProfileRecentlyViewedSection({super.key, required this.products});

  @override
  State<ProfileRecentlyViewedSection> createState() =>
      _ProfileRecentlyViewedSectionState();
}

class _ProfileRecentlyViewedSectionState
    extends State<ProfileRecentlyViewedSection> {
  @override
  Widget build(BuildContext context) {
    return Container(
      padding: const EdgeInsets.symmetric(vertical: 16, horizontal: 12),
      decoration: BoxDecoration(color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                "Recently Viewed",
                style: TextStyle(
                  fontSize: 14,
                  color: MyTheme.dark_font_grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
              InkWell(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => const LastViewProduct(),
                    ),
                  );
                },
                child: Row(
                  children: [
                    Text(
                      "View More",
                      style: TextStyle(
                        fontSize: 12,
                        color: MyTheme.medium_grey,
                      ),
                    ),
                    Icon(
                      Icons.keyboard_arrow_right,
                      size: 14,
                      color: MyTheme.medium_grey,
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 14),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: widget.products.take(10).map<Widget>((product) {
                return _buildRecentProductCard(context, product);
              }).toList(),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildRecentProductCard(BuildContext context, dynamic product) {
    bool hasDiscount = product.hasDiscount ?? false;

    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (_) => ProductDetails(slug: product.slug.toString()),
          ),
        );
      },
      child: Container(
        width: 105,
        margin: const EdgeInsets.only(right: 12),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Container(
              height: 105,
              width: 105,
              decoration: BoxDecoration(
                color: const Color(0xFFF9F9F9),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Stack(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(8),
                    child: Image.network(
                      product.thumbnailImage ?? "",
                      fit: BoxFit.cover,
                      height: 105,
                      width: 105,
                      errorBuilder: (context, error, stackTrace) => const Icon(
                        Icons.image_not_supported,
                        color: Colors.grey,
                      ),
                    ),
                  ),
                  if (hasDiscount)
                    Positioned(
                      top: 0,
                      left: 0,
                      child: Container(
                        padding: const EdgeInsets.symmetric(
                          horizontal: 6,
                          vertical: 3,
                        ),
                        decoration: const BoxDecoration(
                          color: MyTheme.accent_color,
                          borderRadius: BorderRadius.only(
                            topLeft: Radius.circular(8),
                            bottomRight: Radius.circular(8),
                          ),
                        ),
                        child: Row(
                          mainAxisSize: MainAxisSize.min,
                          children: [
                            const Icon(
                              Icons.arrow_downward,
                              size: 9,
                              color: Colors.white,
                            ),
                            const SizedBox(width: 2),
                            Text(
                              "${product.discount}",
                              style: const TextStyle(
                                color: Colors.white,
                                fontSize: 9,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ),
                ],
              ),
            ),
            const SizedBox(height: 8),
            Text(
              convertPrice(product.mainPrice ?? ""),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                color: MyTheme.accent_color,
                fontSize: 14,
                fontWeight: FontWeight.bold,
              ),
            ),
            if (hasDiscount && product.strokedPrice != null)
              Text(
                convertPrice(product.strokedPrice),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: const TextStyle(
                  color: Colors.grey,
                  fontSize: 12,
                  decoration: TextDecoration.lineThrough,
                  decorationColor: Colors.grey,
                ),
              )
            else
              const SizedBox(height: 14),
          ],
        ),
      ),
    );
  }
}
