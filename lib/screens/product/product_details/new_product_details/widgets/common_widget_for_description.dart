import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import '../../../../../helpers/shimmer_helper.dart';
import '../../../../../ui_elements/mini_product_card.dart';

class ProductRowSection extends StatelessWidget {
  final String sectionTitle;
  final List<dynamic> products;
  final bool isLoading;
  final double height;

  const ProductRowSection({
    super.key,
    required this.sectionTitle,
    required this.products,
    this.isLoading = false,
    this.height = 220.0,
  });

  @override
  Widget build(BuildContext context) {
    // 1. If not loading and product list is empty, completely hide the entire section (Title + Spacing + List)
    if (!isLoading && products.isEmpty) {
      return const SizedBox.shrink();
    }

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        // 2. Top cushion spacing which also hides when there are no products
        SizedBox(height: 10.h),

        // 3. Section Title text
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 16.w),
          child: Text(sectionTitle, style: MyTheme.headingTextGrey()),
        ),

        // 4. Horizontal Product List or Shimmer Loading State
        SizedBox(
          height: height.h,
          child: isLoading
              ? ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.symmetric(
                    horizontal: 16.w,
                    vertical: 8.h,
                  ),
                  itemCount: 3,
                  separatorBuilder: (context, index) => SizedBox(width: 10.w),
                  itemBuilder: (context, index) => ShimmerHelper()
                      .buildBasicShimmer(height: (height - 20).h, width: 140.w),
                )
              : ListView.separated(
                  scrollDirection: Axis.horizontal,
                  padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 8.h),
                  itemCount: products.length,
                  separatorBuilder: (context, index) => SizedBox(width: 10.w),
                  itemBuilder: (context, index) {
                    final product = products[index];
                    return MiniProductCard(
                      id: product.id,
                      slug: product.slug,
                      image: product.thumbnailImage,
                      name: product.name,
                      mainPrice: product.mainPrice,
                      strokedPrice: product.strokedPrice,
                      isWholesale: product.isWholesale,
                      discount: product.discount,
                      hasDiscount: product.hasDiscount,
                    );
                  },
                ),
        ),
      ],
    );
  }
}
