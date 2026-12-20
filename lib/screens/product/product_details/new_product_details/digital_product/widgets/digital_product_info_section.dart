import 'dart:async';
import 'dart:math';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../../../helpers/shimmer_helper.dart';
import '../../../../../../helpers/shared_value_helper.dart';
import '../../../../../../my_theme.dart';
import '../../../../../brand_products.dart';
import '../provider/digital_product_details_provider.dart';

class DigitalProductInfoSection extends StatefulWidget {
  final DigitalProductDetailsProvider provider;
  final VoidCallback onAskTap;

  const DigitalProductInfoSection({
    super.key,
    required this.provider,
    required this.onAskTap,
  });

  @override
  State<DigitalProductInfoSection> createState() => _DigitalProductInfoSectionState();
}

class _DigitalProductInfoSectionState extends State<DigitalProductInfoSection>
    with TickerProviderStateMixin {
  int _currentViewers = 0;
  Timer? _viewerTimer;

  late AnimationController _iconAnimationController;
  late Animation<Color?> _iconColorAnimation;

  @override
  void initState() {
    super.initState();
    widget.provider.addListener(_onProviderUpdated);

    // Initialize animation controllers
    _iconAnimationController = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 1500),
    )..repeat(reverse: true);

    _iconColorAnimation = ColorTween(
      begin: const Color(0xff94A3B8), // Slate 400
      end: const Color(0xffEF4444), // Red 500
    ).animate(_iconAnimationController);

    if (widget.provider.productDetails != null) {
      _initViewersAndSale();
    }
  }

  void _onProviderUpdated() {
    if (widget.provider.productDetails != null && _currentViewers == 0) {
      _initViewersAndSale();
    }
  }

  void _initViewersAndSale() {
    final product = widget.provider.productDetails!;

    // 1. Initialize random viewer counter
    int minV = product.minViewer ?? 10;
    int maxV = product.maxViewer ?? 50;

    if (mounted) {
      setState(() {
        _currentViewers = minV + Random().nextInt(maxV - minV + 1);
      });
    }

    _viewerTimer = Timer.periodic(const Duration(seconds: 5), (timer) {
      if (!mounted) return;
      setState(() {
        int adjustment = Random().nextInt(5) - 2;
        _currentViewers += adjustment;
        if (_currentViewers < minV) _currentViewers = minV;
        if (_currentViewers > maxV) _currentViewers = maxV;
      });
    });
  }

  @override
  void dispose() {
    widget.provider.removeListener(_onProviderUpdated);
    _iconAnimationController.dispose();
    _viewerTimer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    if (widget.provider.productDetails == null) {
      return Padding(
        padding: EdgeInsets.symmetric(vertical: 10.h),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            ShimmerHelper().buildBasicShimmer(height: 50.0.h),
            SizedBox(height: 10.h),
            ShimmerHelper().buildBasicShimmer(height: 20.0.h, width: 100.w),
            SizedBox(height: 10.h),
            ShimmerHelper().buildBasicShimmer(height: 40.0.h, width: 190.w),
          ],
        ),
      );
    }

    final product = widget.provider.productDetails!;

    String displaySku = "";
    if (widget.provider.variant != null &&
        widget.provider.variant!.isNotEmpty) {
      displaySku = widget.provider.variant!;
    } else {
      displaySku = product.productSku ?? "N/A";
    }

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 12.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            product.name ?? "",
            style: TextStyle(
              color: const Color(0xff343434),
              fontWeight: FontWeight.bold,
              fontSize: 14.sp,
              height: 1.3,
            ),
            maxLines: 3,
          ),
          SizedBox(height: 10.h),

          Row(
            children: [
              Text("Brand  ", style: MyTheme.smallTextGrey()),
              InkWell(
                onTap: () {
                  if (product.brand?.slug != null) {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) =>
                            BrandProducts(slug: product.brand!.slug!),
                      ),
                    );
                  }
                },
                child: Text(
                  product.brand?.name ?? "No Brand",
                  style: TextStyle(
                    color: MyTheme.accent_color,
                    fontWeight: FontWeight.w600,
                    fontSize: 11.sp,
                  ),
                ),
              ),
            ],
          ),
          SizedBox(height: 8.h),

          InkWell(
            onTap: widget.onAskTap,
            child: Row(
              mainAxisSize: MainAxisSize.min,
              children: [
                Icon(
                  CupertinoIcons.question_circle_fill,
                  size: 14.sp,
                  color: MyTheme.accent_color,
                ),
                SizedBox(width: 6.w),
                Text(
                  "Ask about this product",
                  style: TextStyle(
                    color: MyTheme.accent_color,
                    fontSize: 11.sp,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
          SizedBox(height: 4.h),

          Row(
            children: [
              RatingBar(
                itemSize: 14.0.sp,
                ignoreGestures: true,
                initialRating:
                double.tryParse(product.rating.toString()) ?? 0.0,
                direction: Axis.horizontal,
                allowHalfRating: true,
                itemCount: 5,
                ratingWidget: RatingWidget(
                  full: const Icon(Icons.star, color: Colors.amber),
                  half: const Icon(Icons.star_half, color: Colors.amber),
                  empty: const Icon(Icons.star, color: Color(0xffE2E8F0)),
                ),
                itemPadding: EdgeInsets.only(right: 2.0.w),
                onRatingUpdate: (rating) {},
              ),
              SizedBox(width: 6.w),
              Text(
                "${product.rating?.toStringAsFixed(1) ?? '0.0'}/5.0 (${product.ratingCount ?? 0} reviews)",
                style: TextStyle(
                  color: const Color(0xff64748B),
                  fontSize: 12.sp,
                  fontWeight: FontWeight.w500,
                ),
              ),
            ],
          ),


          if (product.minViewer != null && product.maxViewer != null)
            Row(
              children: [
                AnimatedBuilder(
                  animation: _iconColorAnimation,
                  builder: (context, _) {
                    return Icon(
                      Icons.remove_red_eye_rounded,
                      size: 16.sp,
                      color: _iconColorAnimation.value,
                    );
                  },
                ),
                SizedBox(width: 6.w),
                Text(
                  "$_currentViewers People are viewing right now",
                  style: MyTheme.smallTextGrey(),
                ),
              ],
            ),
          SizedBox(height: 12.h),

          Text("Pricing", style: MyTheme.headingTextGrey()),
          SizedBox(height: 6.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.all(12.r),
            decoration: BoxDecoration(
              color: const Color(0xffF8FAFC),
              borderRadius: BorderRadius.circular(8.r),
            ),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        crossAxisAlignment: CrossAxisAlignment.baseline,
                        textBaseline: TextBaseline.alphabetic,
                        children: [
                          Flexible(
                            child: Text(
                              product.priceHighLow != null &&
                                  product.priceHighLow!.isNotEmpty
                                  ? widget.provider.formatPrice(
                                product.priceHighLow!
                                    .replaceAll("From", "")
                                    .replaceAll("to", "-")
                                    .trim(),
                              )
                                  : widget.provider.formatPrice(
                                widget.provider.singlePriceString,
                              ),
                              style: TextStyle(
                                color: const Color(0xff0F172A),
                                fontSize: 16.sp,
                                fontWeight: FontWeight.bold,
                              ),
                            ),
                          ),
                          Text(
                            " /${product.unit ?? 'PC'}",
                            style: TextStyle(
                              color: const Color(0xff64748B),
                              fontSize: 12.sp,
                              fontWeight: FontWeight.w500,
                            ),
                          ),
                        ],
                      ),
                      if (product.hasDiscount == true &&
                          product.strokedPrice != null &&
                          product.strokedPrice!.isNotEmpty) ...[
                        SizedBox(height: 4.h),
                        Text(
                          widget.provider.formatPrice(product.strokedPrice),
                          style: TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: const Color(0xff94A3B8),
                            decorationColor: const Color(0xff94A3B8),
                            fontSize: 12.sp,
                          ),
                        ),
                      ],
                      SizedBox(height: 8.h),
                      Row(
                        children: [
                          if (product.hasDiscount == true &&
                              product.discount != null)
                            Container(
                              padding: EdgeInsets.symmetric(
                                horizontal: 6.w,
                                vertical: 3.h,
                              ),
                              decoration: BoxDecoration(
                                color: const Color(0xffF97316),
                                borderRadius: BorderRadius.circular(4.r),
                              ),
                              child: Text(
                                product.discount!,
                                style: TextStyle(
                                  color: Colors.white,
                                  fontSize: 11.sp,
                                  fontWeight: FontWeight.bold,
                                ),
                              ),
                            ),
                        ],
                      ),
                      if (product.downloads != null &&
                          product.downloads!.isNotEmpty)
                        Padding(
                          padding: EdgeInsets.only(left: 0.w, top: 10.h),
                          child: InkWell(
                            onTap: () async {
                              var url = Uri.parse(product.downloads!);
                              await launchUrl(
                                url,
                                mode: LaunchMode.externalApplication,
                              );
                            },
                            child: Row(
                              mainAxisSize: MainAxisSize.min,
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                Icon(
                                  Icons.download_rounded,
                                  size: 18.sp,
                                  color: MyTheme.accent_color,
                                ),
                                SizedBox(width: 2.h),
                                Text(
                                  "product specification",
                                  style: TextStyle(
                                    color: MyTheme.accent_color,
                                    fontSize: 11.sp,
                                    fontWeight: FontWeight.w500,
                                    height: 1.1,
                                  ),
                                ),
                              ],
                            ),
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
    );
  }
}
