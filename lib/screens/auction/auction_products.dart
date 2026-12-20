import 'package:active_ecommerce_cms_demo_app/custom/lang_text.dart';
import 'package:active_ecommerce_cms_demo_app/custom/useful_elements.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shimmer_helper.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/ui_elements/product_card.dart';
import 'package:flutter/material.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../../repositories/auction_products_repository.dart';

class AuctionProducts extends StatefulWidget {
  const AuctionProducts({super.key});

  @override
  State<AuctionProducts> createState() => _AuctionProductsState();
}

class _AuctionProductsState extends State<AuctionProducts> {
  final ScrollController _mainScrollController = ScrollController();

  bool _dataFetch = false;
  final List<dynamic> _auctionProductItems = [];
  int _page = 1;
  int? _totalData = 0;
  bool _showLoadingContainer = false;

  @override
  void initState() {
    super.initState();
    fetchData();

    _mainScrollController.addListener(() {
      if (_mainScrollController.position.pixels >=
          _mainScrollController.position.maxScrollExtent) {
        if ((_totalData ?? 0) > _auctionProductItems.length &&
            !_showLoadingContainer) {
          setState(() {
            _page++;
            _showLoadingContainer = true;
          });
          fetchData();
        }
      }
    });
  }

  @override
  void dispose() {
    _mainScrollController.dispose();
    super.dispose();
  }

  reset() {
    _dataFetch = false;
    _auctionProductItems.clear();
    _totalData = 0;
    _page = 1;
    _showLoadingContainer = false;
    setState(() {});
  }

  fetchData() async {
    var auctionProductResponse =
    await AuctionProductsRepository().getAuctionProducts(page: _page);

    if (!mounted) return;

    _auctionProductItems.addAll(auctionProductResponse.products!);
    _totalData = auctionProductResponse.meta!.total;
    _dataFetch = true;
    _showLoadingContainer = false;
    setState(() {});
  }

  Future<void> _onPageRefresh() async {
    reset();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection:
      app_language_rtl.$! ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: MyTheme.bgColour,
        appBar: buildAppBar(context),
        body: Stack(
          children: [
            body(),
            Align(
              alignment: Alignment.bottomCenter,
              child: buildLoadingContainer(),
            ),
          ],
        ),
      ),
    );
  }

  Container buildLoadingContainer() {
    return Container(
      height: _showLoadingContainer ? 36.h : 0,
      width: double.infinity,
      color: Colors.white,
      child: Center(
        child: Text(
          _totalData == _auctionProductItems.length
              ? AppLocalizations.of(context)!.no_more_products_ucf
              : AppLocalizations.of(context)!.loading_more_products_ucf,
          style: TextStyle(
            fontSize: 12.sp,
            color: MyTheme.font_grey,
          ),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      scrolledUnderElevation: 0.0,
      backgroundColor: MyTheme.bgColour,
      centerTitle: false,
      leading: UsefulElements.backButton(context),
      title: Row(
        children: [
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.auction_product_screen_title,
              style: TextStyle(
                fontSize: 16.sp,
                color: MyTheme.dark_font_grey,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 8.w),
          GestureDetector(
            onTap: () {},
            child: Image.asset(
              'assets/search.png',
              height: 20.r,
              width: 20.r,
            ),
          ),
          SizedBox(width: 16.w),
        ],
      ),
      elevation: 0.0,
      titleSpacing: 0,
    );
  }

  Widget body() {
    if (!_dataFetch) {
      return ShimmerHelper().buildProductGridShimmer(
        scontroller: _mainScrollController,
      );
    }

    if (_auctionProductItems.isEmpty) {
      return RefreshIndicator(
        color: Colors.grey,
        onRefresh: _onPageRefresh,
        child: LayoutBuilder(
          builder: (context, constraints) {
            return SingleChildScrollView(
              physics: const AlwaysScrollableScrollPhysics(),
              child: SizedBox(
                height: constraints.maxHeight,
                child: Center(
                  child: Padding(
                    padding: EdgeInsets.symmetric(horizontal: 24.w),
                    child: Text(
                      LangText(context).local.no_data_is_available,
                      textAlign: TextAlign.center,
                      style: TextStyle(
                        fontSize: 13.sp,
                        color: MyTheme.font_grey,
                      ),
                    ),
                  ),
                ),
              ),
            );
          },
        ),
      );
    }

    return RefreshIndicator(
      color: Colors.grey,
      onRefresh: _onPageRefresh,
      child: CustomScrollView(
        controller: _mainScrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              18.w,
              0,
              18.w,
              _showLoadingContainer ? 52.h : 10.h,
            ),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 14.h,
              crossAxisSpacing: 14.w,
              childCount: _auctionProductItems.length,
              itemBuilder: (context, index) {
                return ProductCard(
                  identifier: 'auction',
                  id: _auctionProductItems[index].id,
                  slug: _auctionProductItems[index].slug,
                  image: _auctionProductItems[index].thumbnailImage,
                  name: _auctionProductItems[index].name,
                  mainPrice: _auctionProductItems[index].mainPrice,
                  strokedPrice: _auctionProductItems[index].strokedPrice,
                  isWholesale: false,
                  hasDiscount: false,
                );
              },
            ),
          ),
        ],
      ),
    );
  }
}