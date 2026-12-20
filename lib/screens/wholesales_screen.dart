
import 'package:active_ecommerce_cms_demo_app/custom/aiz_image.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shimmer_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/system_config.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/product_repository.dart';

import 'package:active_ecommerce_cms_demo_app/data_model/wholesale_model.dart';
import 'package:active_ecommerce_cms_demo_app/screens/auction/auction_products_details.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/new_product_details/product_details_screen.dart';
import 'package:flutter/material.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';

class WholesalesScreen extends StatefulWidget {
  const WholesalesScreen({super.key});

  @override
  State<WholesalesScreen> createState() => _WholesalesScreenState();
}

class _WholesalesScreenState extends State<WholesalesScreen> {
  ScrollController? _scrollController;

  @override
  void initState() {
    super.initState();
    _scrollController = ScrollController();
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: MyTheme.bgColour,
      appBar: buildAppBar(context),
      body: buildProductList(context),
    );
  }

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor:MyTheme.bgColour,
      scrolledUnderElevation: 0.0,
      leading: Builder(
        builder: (context) => IconButton(
          icon: Icon(
            CupertinoIcons.arrow_left,
            color: MyTheme.dark_grey,
            size: 22.r,
          ),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      title: Text(
        AppLocalizations.of(context)!.wholesale_products_ucf,
        style: TextStyle(
          fontSize: 16.sp,
          color: MyTheme.dark_font_grey,
          fontWeight: FontWeight.bold,
        ),
        maxLines: 1,
        overflow: TextOverflow.ellipsis,
      ),
      elevation: 0.0,
      titleSpacing: 0,
    );
  }

  Widget buildProductList(BuildContext context) {
    return FutureBuilder<WholesaleProductModel>(
      future: ProductRepository().getWholesaleProducts(),
      builder: (context, snapshot) {
        if (snapshot.connectionState == ConnectionState.waiting) {
          return ShimmerHelper().buildProductGridShimmer(
            scontroller: _scrollController,
          );
        }

        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasError) {
            return Center(
              child: Text(
                'Error loading products',
                style: TextStyle(fontSize: 13.sp),
              ),
            );
          }

          final productResponse = snapshot.data;
          if (productResponse == null || productResponse.products.isEmpty) {
            return Center(
              child: Padding(
                padding: EdgeInsets.symmetric(horizontal: 24.w),
                child: Text(
                  AppLocalizations.of(context)!.no_data_is_available,
                  textAlign: TextAlign.center,
                  style: TextStyle(fontSize: 13.sp),
                ),
              ),
            );
          }

          final products = productResponse.products.data;

          return CustomScrollView(
            controller: _scrollController,
            physics: const BouncingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverPadding(
                padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 10.h),
                sliver: SliverMasonryGrid.count(
                  crossAxisCount: 2,
                  mainAxisSpacing: 14.h,
                  crossAxisSpacing: 14.w,
                  childCount: products.length,
                  itemBuilder: (context, index) {
                    var product = products[index];

                    return WholeSalesProductCard(
                      id: product.id,
                      slug: product.slug,
                      image: product.thumbnailImage,
                      name: product.name,
                      mainPrice: product.basePrice.toString(),
                      strokedPrice: product.baseDiscountedPrice.toString(),
                      hasDiscount: product.discount != 0.0,
                      discount: product.discountPercentage,
                      isWholesale: true,
                    );
                  },
                ),
              ),
            ],
          );
        }

        return ShimmerHelper().buildProductGridShimmer(
          scontroller: _scrollController,
        );
      },
    );
  }

  @override
  void dispose() {
    _scrollController?.dispose();
    super.dispose();
  }
}

class WholeSalesProductCard extends StatefulWidget {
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

  const WholeSalesProductCard({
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
  });

  @override
  State<WholeSalesProductCard> createState() => _WholeSalesProductCardState();
}

class _WholeSalesProductCardState extends State<WholeSalesProductCard> {
  @override
  Widget build(BuildContext context) {
    return InkWell(
      borderRadius: BorderRadius.circular(10.r),
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) {
              return widget.identifier == 'auction'
                  ? AuctionProductsDetails(slug: widget.slug)
                  : ProductDetails(slug: widget.slug);
            },
          ),
        );
      },
      child: Stack(
        clipBehavior: Clip.none,
        children: [
          Column(
            children: <Widget>[
              AspectRatio(
                aspectRatio: 1,
                child: Stack(
                  children: [
                    SizedBox(
                      width: double.infinity,
                      child:AIZImage.radiusImage( widget.image ?? 'assets/placeholder.png', 10,placeholderSize: 150.w)
                    ),
                    if (whole_sale_addon_installed.$ && widget.isWholesale!)
                      PositionedDirectional(
                        top: 8.h,
                        start: 8.w,
                        child: Container(
                          padding: EdgeInsets.symmetric(
                            horizontal: 10.w,
                            vertical: 3.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.blueGrey,
                            borderRadius: BorderRadius.only(
                              topLeft: Radius.circular(6.r),
                              bottomRight: Radius.circular(6.r),
                            ),
                            boxShadow: const [
                              BoxShadow(
                                color: Color(0x14000000),
                                offset: Offset(1, 1),
                                blurRadius: 1,
                              ),
                            ],
                          ),
                          child: Text(
                            "Wholesale",
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: Colors.white,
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
              SizedBox(
                width: double.infinity,
                child: Padding(
                  padding: EdgeInsets.fromLTRB(8.w, 8.h, 8.w, 12.h),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        widget.name ?? 'No Name',
                        overflow: TextOverflow.ellipsis,
                        maxLines: 2,
                        style: TextStyle(
                          color: MyTheme.font_grey,
                          fontSize: 13.sp,
                          height: 1.25,
                          fontWeight: FontWeight.w400,
                        ),
                      ),
                      SizedBox(height: 7.h),
                      if (widget.hasDiscount)
                        Text(
                          formatPrice(widget.mainPrice),
                          textAlign: TextAlign.left,
                          overflow: TextOverflow.ellipsis,
                          maxLines: 1,
                          style: TextStyle(
                            decoration: TextDecoration.lineThrough,
                            color: MyTheme.medium_grey,
                            fontSize: 11.sp,
                            fontWeight: FontWeight.w400,
                          ),
                        )
                      else
                        SizedBox(height: 13.h),
                      SizedBox(height: 3.h),
                      Text(
                        formatPrice(widget.strokedPrice),
                        textAlign: TextAlign.left,
                        overflow: TextOverflow.ellipsis,
                        maxLines: 1,
                        style: MyTheme.priceText(
                          color: MyTheme.price_color,
                        ).copyWith(
                          fontSize: 13.sp,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ],
          ),
          if (widget.hasDiscount)
            PositionedDirectional(
              top: 8.h,
              start: 8.w,
              child: Container(
                height: 22.h,
                constraints: BoxConstraints(minWidth: 48.w, maxWidth: 85.w),
                padding: EdgeInsets.symmetric(horizontal: 6.w),
                decoration: BoxDecoration(
                  color: MyTheme.accent_color,
                  borderRadius: BorderRadius.circular(10.r),
                  boxShadow: const [
                    BoxShadow(
                      color: Color(0x14000000),
                      offset: Offset(-1, 1),
                      blurRadius: 1,
                    ),
                  ],
                ),
                alignment: Alignment.center,
                child: Text(
                  formatPrice(widget.mainPrice),
                  style: TextStyle(
                    fontSize: 9.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.w700,
                    height: 1.1,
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
    );
  }

  String formatPrice(String? price) {
    final symbol = SystemConfig.systemCurrency?.symbol ?? '';
    return "$symbol ${price ?? ''}";
  }
}