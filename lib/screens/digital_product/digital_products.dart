import 'package:active_ecommerce_cms_demo_app/custom/lang_text.dart';
import 'package:active_ecommerce_cms_demo_app/custom/useful_elements.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shimmer_helper.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/product_repository.dart';
import 'package:active_ecommerce_cms_demo_app/ui_elements/product_card_black.dart';
import 'package:flutter/material.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

import '../product/widgets/digital_porduct_card.dart';

class DigitalProducts extends StatefulWidget {
  const DigitalProducts({super.key});

  @override
  State<DigitalProducts> createState() => _DigitalProductsState();
}

class _DigitalProductsState extends State<DigitalProducts> {
  final ScrollController _mainScrollController = ScrollController();
  final TextEditingController _searchController = TextEditingController();

  bool _dataFetch = false;
  final List<dynamic> _digitalProducts = [];
  int _page = 1;
  int? _totalData = 0;
  bool _showLoadingContainer = false;
  String _searchKey = "";
  bool _showSearchBar = false;

  @override
  void initState() {
    super.initState();
    fetchData();

    _mainScrollController.addListener(() {
      if (_mainScrollController.position.pixels >=
          _mainScrollController.position.maxScrollExtent) {
        if ((_totalData ?? 0) > _digitalProducts.length &&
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
    _searchController.dispose();
    super.dispose();
  }

  void reset() {
    _dataFetch = false;
    _digitalProducts.clear();
    _totalData = 0;
    _page = 1;
    _showLoadingContainer = false;
    setState(() {});
  }

  fetchData() async {
    var digitalProductRes = await ProductRepository().getDigitalProducts(
      page: _page,
      name: _searchKey,
    );

    if (!mounted) return;

    _digitalProducts.addAll(digitalProductRes.products!);
    _totalData = digitalProductRes.meta!.total;
    _dataFetch = true;
    _showLoadingContainer = false;
    setState(() {});
  }

  Future<void> _onPageRefresh() async {
    reset();
    fetchData();
  }

  void onSearchClear() {
    setState(() {
      _showSearchBar = false;
      _searchKey = "";
      _searchController.clear();
    });
    reset();
    fetchData();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: app_language_rtl.$!
          ? TextDirection.rtl
          : TextDirection.ltr,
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

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: MyTheme.bgColour,
      toolbarHeight: 60.h,
      automaticallyImplyLeading: false,
      title: buildAppBarTitle(context),
      elevation: 0.0,
      titleSpacing: 0,
      scrolledUnderElevation: 0.0,
    );
  }

  Widget buildAppBarTitle(BuildContext context) {
    return AnimatedCrossFade(
      firstChild: buildAppBarTitleOption(),
      secondChild: buildAppBarSearchOption(),
      firstCurve: Curves.easeIn,
      secondCurve: Curves.easeIn,
      crossFadeState: _showSearchBar
          ? CrossFadeState.showSecond
          : CrossFadeState.showFirst,
      duration: const Duration(milliseconds: 300),
      sizeCurve: Curves.easeInOut,
    );
  }

  Widget buildAppBarTitleOption() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 4.w),
      child: Row(
        children: [
          UsefulElements.backButton(context, color: MyTheme.dark_font_grey),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.digital_product_ucf,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
                color: MyTheme.dark_font_grey,
              ),
            ),
          ),
          SizedBox(width: 8.w),
          IconButton(
            icon: Image.asset('assets/search.png', height: 20.r, width: 20.r),
            onPressed: () {
              setState(() {
                _showSearchBar = true;
              });
            },
          ),
        ],
      ),
    );
  }

  Widget buildAppBarSearchOption() {
    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      width: double.infinity,
      height: 40.h,
      child: TextField(
        controller: _searchController,
        autofocus: true,
        style: TextStyle(fontSize: 14.sp, color: MyTheme.dark_font_grey),
        onChanged: (txt) {
          _searchKey = txt;
          reset();
          fetchData();
        },
        onSubmitted: (txt) {
          _searchKey = txt;
          reset();
          fetchData();
        },
        decoration: InputDecoration(
          hintText: "Search Digital Products...",
          hintStyle: TextStyle(fontSize: 14.sp, color: MyTheme.textfield_grey),
          suffixIcon: IconButton(
            onPressed: onSearchClear,
            icon: Icon(Icons.clear, color: MyTheme.grey_153, size: 20.r),
          ),
          filled: true,
          fillColor: MyTheme.white,
          enabledBorder: OutlineInputBorder(
            borderSide: BorderSide(color: MyTheme.noColor, width: 0.0),
            borderRadius: BorderRadius.circular(8.r),
          ),
          focusedBorder: OutlineInputBorder(
            borderSide: BorderSide(color: MyTheme.noColor, width: 0.0),
            borderRadius: BorderRadius.circular(8.r),
          ),
          contentPadding: EdgeInsets.symmetric(horizontal: 12.w, vertical: 8.h),
        ),
      ),
    );
  }

  Widget body() {
    if (!_dataFetch) {
      return ShimmerHelper().buildProductGridShimmer(
        scontroller: _mainScrollController,
      );
    }

    if (_digitalProducts.isEmpty) {
      return RefreshIndicator(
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
      onRefresh: _onPageRefresh,
      backgroundColor: MyTheme.bgColour,
      color: MyTheme.accent_color,
      child: CustomScrollView(
        controller: _mainScrollController,
        physics: const BouncingScrollPhysics(
          parent: AlwaysScrollableScrollPhysics(),
        ),
        slivers: [
          SliverPadding(
            padding: EdgeInsets.fromLTRB(
              18.w,
              10.h,
              18.w,
              _showLoadingContainer ? 52.h : 10.h,
            ),
            sliver: SliverMasonryGrid.count(
              crossAxisCount: 2,
              mainAxisSpacing: 10.h,
              crossAxisSpacing: 14.w,
              childCount: _digitalProducts.length,
              itemBuilder: (context, index) {
                return DigitalProductCard(
                  id: _digitalProducts[index].id,
                  slug: _digitalProducts[index].slug,
                  image: _digitalProducts[index].thumbnailImage,
                  name: _digitalProducts[index].name,
                  mainPrice: _digitalProducts[index].mainPrice,
                  strokedPrice: _digitalProducts[index].strokedPrice,
                  hasDiscount: _digitalProducts[index].hasDiscount ?? false,
                  discount: _digitalProducts[index].discount,
                  isWholesale: _digitalProducts[index].isWholesale,
                  customLabels: _digitalProducts[index].customLabels,
                );
              },
            ),
          ),
        ],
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
          _totalData == _digitalProducts.length
              ? AppLocalizations.of(context)!.no_more_products_ucf
              : AppLocalizations.of(context)!.loading_more_products_ucf,
          style: TextStyle(fontSize: 12.sp, color: MyTheme.font_grey),
          maxLines: 1,
          overflow: TextOverflow.ellipsis,
        ),
      ),
    );
  }
}
