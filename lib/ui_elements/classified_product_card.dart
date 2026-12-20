
import 'package:active_ecommerce_cms_demo_app/custom/aiz_image.dart';
import 'package:active_ecommerce_cms_demo_app/custom/box_decorations.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/system_config.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/screens/classified_ads/classified_product_details.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class ClassifiedAdsCard extends StatefulWidget {
  final int? id;
  final String? image;
  final String slug;
  final String? name;
  final String? unitPrice;
  final String? condition;

  const ClassifiedAdsCard({
    super.key,
    this.id,
    this.image,
    required this.slug,
    this.name,
    this.unitPrice,
    this.condition,
  });

  @override
  State<ClassifiedAdsCard> createState() => _ClassifiedAdsCardState();
}

class _ClassifiedAdsCardState extends State<ClassifiedAdsCard>
    with SingleTickerProviderStateMixin {
  @override
  Widget build(BuildContext context) {
    final String price = _formatPrice(widget.unitPrice);
    final String condition = widget.condition ?? "";

    return InkWell(
      borderRadius: BorderRadius.circular(6.r),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return ClassifiedAdsDetails(slug: widget.slug);
            },
          ),
        );
      },
      child: Container(
        decoration: BoxDecorations.buildBoxDecoration_1().copyWith(
          borderRadius: BorderRadius.circular(6.r),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Column(
              mainAxisSize: MainAxisSize.min,
              children: <Widget>[
                AspectRatio(
                  aspectRatio: 1,
                  child: SizedBox(
                    width: double.infinity,
                    child: AIZImage.radiusImage(widget.image ?? '',10, placeholderSize: 150.w)
                  ),
                ),
                SizedBox(
                  width: double.infinity,
                  child: Padding(
                    padding: EdgeInsets.fromLTRB(12.w, 8.h, 12.w, 14.h),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(
                          widget.name ?? '',
                          overflow: TextOverflow.ellipsis,
                          maxLines: (widget.id ?? 0).isEven ? 3 : 2,
                          style: TextStyle(
                            color: MyTheme.font_grey,
                            fontSize: 13.sp,
                            height: 1.2,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                        SizedBox(height: 10.h),
                        Text(
                          price,
                          textAlign: TextAlign.left,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: TextStyle(
                            color: MyTheme.accent_color,
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if (condition.isNotEmpty)
              PositionedDirectional(
                top: 0,
                end: 0,
                child: Container(
                  constraints: BoxConstraints(maxWidth: 90.w),
                  padding: EdgeInsets.symmetric(
                    horizontal: 10.w,
                    vertical: 4.h,
                  ),
                  decoration: BoxDecoration(
                    color: condition == "new"
                        ? MyTheme.golden
                        : MyTheme.accent_color,
                    borderRadius: BorderRadius.only(
                      topRight: Radius.circular(6.r),
                      bottomLeft: Radius.circular(6.r),
                    ),
                    boxShadow: const [
                      BoxShadow(
                        color: Color(0x14000000),
                        offset: Offset(-1, 1),
                        blurRadius: 1,
                      ),
                    ],
                  ),
                  child: Text(
                    condition,
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: const Color(0xffffffff),
                      fontWeight: FontWeight.w700,
                      height: 1.2,
                    ),
                    textHeightBehavior: const TextHeightBehavior(
                      applyHeightToFirstAscent: false,
                    ),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    softWrap: false,
                  ),
                ),
              ),
          ],
        ),
      ),
    );
  }

  String _formatPrice(String? unitPrice) {
    final String price = unitPrice ?? '';
    final currency = SystemConfig.systemCurrency;

    if (currency?.code != null && currency?.symbol != null) {
      return price.replaceAll(currency!.code!, currency.symbol!);
    }

    return price;
  }
}