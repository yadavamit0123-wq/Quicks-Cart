import 'package:active_ecommerce_cms_demo_app/custom/aiz_image.dart';
import 'package:active_ecommerce_cms_demo_app/data_model/product_mini_response.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/system_config.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/screens/auction/auction_products_details.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/digital_product_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class DigitalProductCard extends StatefulWidget {
  final dynamic identifier;
  final int? id;
  final String slug;
  final String? image;
  final String? name;
  final String? mainPrice;
  final String? strokedPrice;
  final bool hasDiscount;
  final bool? isWholesale;
  final String? discount;
  final double? rating;
  final int? ratingCount;
  final int? sales;
  final List<CustomLabel>? customLabels;

  const DigitalProductCard({
    super.key,
    this.identifier,
    required this.slug,
    this.id,
    this.image,
    this.name,
    this.mainPrice,
    this.strokedPrice,
    this.hasDiscount = false,
    this.isWholesale = false,
    this.discount,
    this.rating,
    this.ratingCount,
    this.sales,
    this.customLabels,
  });

  @override
  State<DigitalProductCard> createState() => _DigitalProductCardState();
}

class _DigitalProductCardState extends State<DigitalProductCard> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return widget.identifier == 'auction'
                  ? AuctionProductsDetails(slug: widget.slug)
                  : DigitalProductDetails(slug: widget.slug);
            },
          ),
        );
      },
      child: Stack(
        children: [
          Column(
            children: <Widget>[
              AspectRatio(
                aspectRatio: 1,
                child: SizedBox(
                  width: double.infinity,
                  child: AIZImage.radiusImage(
                    widget.image,
                    10.r,
                    fit: BoxFit.cover,
                    isShadow: false,
                    placeholderSize: 200.w,
                  ),
                ),
              ),
              SizedBox(
                width: double.infinity,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Padding(
                      padding: EdgeInsets.fromLTRB(0.w, 5.h, 16.w, 0),
                      child: Text(
                        widget.name ?? 'No Name',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        style: MyTheme.productNameStyle(),
                      ),
                    ),
                    if (widget.hasDiscount)
                      Padding(
                        padding: EdgeInsets.fromLTRB(0.w, 5.h, 16.w, 0),
                        child: Text(
                          SystemConfig.systemCurrency != null
                              ? widget.strokedPrice?.replaceAll(
                                      SystemConfig.systemCurrency!.code!,
                                      SystemConfig.systemCurrency!.symbol!,
                                    ) ??
                                    ''
                              : widget.strokedPrice ?? '',
                          textAlign: TextAlign.left,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: MyTheme.medium_grey,
                            decorationColor: MyTheme.medium_grey,
                            fontSize: 12.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      )
                    else
                      SizedBox(height: 3.0.h),
                    Padding(
                      padding: EdgeInsets.fromLTRB(0.w, 0, 16.w, 0.h),
                      child: Text(
                        SystemConfig.systemCurrency != null
                            ? widget.mainPrice?.replaceAll(
                                    SystemConfig.systemCurrency!.code!,
                                    SystemConfig.systemCurrency!.symbol!,
                                  ) ??
                                  ''
                            : widget.mainPrice ?? '',
                        textAlign: TextAlign.left,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: MyTheme.priceText(color: MyTheme.price_color),
                      ),
                    ),
                    // Rating & Sold Section
                    if ((widget.rating ?? 0) > 0)
                      Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 2.h),
                        child: Row(
                          children: [
                            Icon(Icons.star, size: 14.sp, color: Colors.amber),
                            SizedBox(width: 4.w),
                            Text(
                              widget.rating!.toStringAsFixed(1),
                              style: TextStyle(
                                fontSize: 12.sp,
                                fontWeight: FontWeight.w600,
                                color: Colors.black87,
                              ),
                            ),
                            SizedBox(width: 2.w),
                            Text(
                              "(${widget.ratingCount ?? 0})",
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: Colors.grey,
                              ),
                            ),
                            Spacer(),
                            // Sold
                            Text(
                              " ${((widget.ratingCount ?? 0) > (widget.sales ?? 0) ? widget.ratingCount : widget.sales) ?? 0} Sold",
                              style: TextStyle(
                                fontSize: 10.sp,
                                color: Colors.grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                  ],
                ),
              ),
            ],
          ),

          // Compact Labels Section
          Positioned(
            top: 6.h,
            left: 6.w,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                // Discount badge
                if (widget.hasDiscount)
                  Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: buildBadge(
                      text: widget.discount ?? '',
                      backgroundColor: MyTheme.accent_color,
                    ),
                  ),

                // Custom Labels
                if (widget.customLabels != null &&
                    widget.customLabels!.isNotEmpty)
                  ...widget.customLabels!.map(
                    (label) => Padding(
                      padding: EdgeInsets.only(bottom: 4.h),
                      child: buildBadge(
                        text: label.text ?? '',
                        backgroundColor:
                            _parseColor(label.backgroundColor) ??
                            MyTheme.accent_color,
                        textColor: _parseTextColor(label.textColor),
                      ),
                    ),
                  ),

                // Wholesale badge
                if (whole_sale_addon_installed.$ &&
                    (widget.isWholesale ?? false))
                  Padding(
                    padding: EdgeInsets.only(bottom: 4.h),
                    child: buildBadge(
                      text: "Wholesale",
                      backgroundColor: Colors.blueGrey,
                    ),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Color? _parseColor(String? hexColor) {
    if (hexColor == null) return null;
    try {
      final hex = hexColor.replaceAll('#', '');
      return Color(int.parse('FF$hex', radix: 16));
    } catch (_) {
      return null;
    }
  }

  Color _parseTextColor(String? textColor) {
    if (textColor?.toLowerCase() == 'dark') return Colors.black;
    return Colors.white;
  }

  // Optimized Badge Style
  Widget buildBadge({
    required String text,
    required Color backgroundColor,
    Color textColor = Colors.white,
  }) {
    return Container(
      height: 16.h,
      padding: EdgeInsets.symmetric(horizontal: 6.w),
      decoration: BoxDecoration(
        color: backgroundColor,
        borderRadius: BorderRadius.circular(6.r),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withValues(alpha: 0.1),
            blurRadius: 2,
            offset: Offset(0, 1),
          ),
        ],
      ),
      child: Center(
        child: Text(
          text,
          style: TextStyle(
            fontSize: 8.sp,
            fontWeight: FontWeight.w600,
            color: textColor,
            height: 1.0,
          ),
        ),
      ),
    );
  }
}
