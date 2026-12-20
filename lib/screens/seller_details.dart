
import 'package:active_ecommerce_cms_demo_app/custom/aiz_image.dart';
import 'package:active_ecommerce_cms_demo_app/custom/box_decorations.dart';
import 'package:active_ecommerce_cms_demo_app/custom/btn.dart';
import 'package:active_ecommerce_cms_demo_app/custom/device_info.dart';
import 'package:active_ecommerce_cms_demo_app/custom/lang_text.dart';
import 'package:active_ecommerce_cms_demo_app/custom/toast_component.dart';
import 'package:active_ecommerce_cms_demo_app/custom/useful_elements.dart';
import 'package:active_ecommerce_cms_demo_app/data_model/shop_details_response.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shimmer_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/system_config.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/product_repository.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/shop_repository.dart';
import 'package:active_ecommerce_cms_demo_app/screens/auction/auction_products_details.dart';
import 'package:active_ecommerce_cms_demo_app/screens/auth/login.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/new_product_details/product_details_screen.dart';
import 'package:carousel_slider/carousel_slider.dart';
import 'package:flutter/material.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';
import 'package:flutter_rating_bar/flutter_rating_bar.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_staggered_grid_view/flutter_staggered_grid_view.dart';

class SellerDetails extends StatefulWidget {
  final String slug;

  const SellerDetails({super.key, required this.slug});

  @override
  State<SellerDetails> createState() => _SellerDetailsState();
}

class _SellerDetailsState extends State<SellerDetails> {
  final ScrollController _mainScrollController = ScrollController();

  //init
  int _currentSlider = 0;
  final List<dynamic> _carouselImageList = [];
  Shop? _shopDetails;

  final List<dynamic> _newArrivalProducts = [];
  bool _newArrivalProductInit = false;
  final List<dynamic> _topProducts = [];
  final List<dynamic> _featuredProducts = [];
  bool? _isThisSellerFollowed;

  final List<dynamic> _allProductList = [];
  int _page = 1;

  int tabOptionIndex = 0;

  @override
  void initState() {
    fetchAll();

    _mainScrollController.addListener(() {
      if (_mainScrollController.position.pixels ==
          _mainScrollController.position.maxScrollExtent) {
        if (tabOptionIndex == 2) {
          ToastComponent.showDialog(
            LangText(context).local.loading_more_products_ucf,
          );
          setState(() {
            _page++;
          });
          fetchAllProductData();
        }
      }
    });
    super.initState();
  }

  Future addFollow(id) async {
    var shopResponse = await ShopRepository().followedAdd(_shopDetails?.id);
    _isThisSellerFollowed = shopResponse.result;
    setState(() {});
    ToastComponent.showDialog(shopResponse.message);
  }

  Future removedFollow(id) async {
    var shopResponse = await ShopRepository().followedRemove(id);

    if (shopResponse.result) {
      _isThisSellerFollowed = false;
      setState(() {});
    }
    ToastComponent.showDialog(shopResponse.message);
  }

  Future checkFollowed() async {
    if (SystemConfig.systemUser != null &&
        SystemConfig.systemUser!.id != null) {
      var shopResponse = await ShopRepository().followedCheck(
        _shopDetails?.id ?? 0,
      );

      _isThisSellerFollowed = shopResponse.result;
      setState(() {});
    }
  }

  @override
  void dispose() {
    _mainScrollController.dispose();
    super.dispose();
  }

  fetchAllProductData() async {
    var productResponse = await ProductRepository().getShopProducts(
      id: _shopDetails?.id ?? 0,
      page: _page,
    );
    _allProductList.addAll(productResponse.products!);
    setState(() {});
  }

  fetchAll() {
    fetchShopDetails();
  }

  fetchOthers() {
    checkFollowed();
    fetchNewArrivalProducts();
    fetchTopProducts();
    fetchFeaturedProducts();
    fetchAllProductData();
  }

  fetchShopDetails() async {
    var shopDetailsResponse = await ShopRepository().getShopInfo(widget.slug);

    if (shopDetailsResponse.shop != null) {
      _shopDetails = shopDetailsResponse.shop;
    }

    if (_shopDetails != null) {
      fetchOthers();
      _shopDetails?.sliders?.forEach((slider) {
        _carouselImageList.add(slider);
      });
    }

    setState(() {});
  }

  fetchNewArrivalProducts() async {
    var newArrivalProductResponse = await ShopRepository()
        .getNewFromThisSellerProducts(id: _shopDetails?.id);
    _newArrivalProducts.addAll(newArrivalProductResponse.products!);
    _newArrivalProductInit = true;

    setState(() {});
  }

  fetchTopProducts() async {
    var topProductResponse = await ShopRepository()
        .getTopFromThisSellerProducts(id: _shopDetails?.id);
    _topProducts.addAll(topProductResponse.products!);
  }

  fetchFeaturedProducts() async {
    var featuredProductResponse = await ShopRepository()
        .getfeaturedFromThisSellerProducts(id: _shopDetails?.id);
    _featuredProducts.addAll(featuredProductResponse.products!);
  }

  reset() {
    _shopDetails = null;
    _carouselImageList.clear();
    _newArrivalProducts.clear();
    _topProducts.clear();
    _featuredProducts.clear();
    _newArrivalProductInit = false;

    _allProductList.clear();
    _page = 1;
    _isThisSellerFollowed = null;

    setState(() {});
  }

  Future<void> _onPageRefresh() async {
    reset();
    fetchAll();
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
        body: RefreshIndicator(
          color: MyTheme.accent_color,
          backgroundColor: Colors.white,
          onRefresh: _onPageRefresh,
          child: CustomScrollView(
            controller: _mainScrollController,
            physics: const ClampingScrollPhysics(
              parent: AlwaysScrollableScrollPhysics(),
            ),
            slivers: [
              SliverList(
                delegate: SliverChildListDelegate([
                  buildCarouselSlider(context),
                  Padding(
                    padding: EdgeInsets.fromLTRB(18.w, 16.h, 18.w, 0.0),
                    child: _shopDetails == null
                        ? buildShopDetailsShimmer()
                        : buildShopDetails(),
                  ),
                  Padding(
                    padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 0.0),
                    child: _shopDetails == null
                        ? buildTabOptionShimmer(context)
                        : buildTabOption(context),
                  ),
                  buildTabBarBody(context),
                ]),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget buildTabBarBody(BuildContext context) {
    if (tabOptionIndex == 1) {
      return _shopDetails != null
          ? buildTopSelling(context)
          : ShimmerHelper().buildProductGridShimmer();
    }
    if (tabOptionIndex == 2) {
      return _shopDetails != null
          ? buildAllProducts(context)
          : ShimmerHelper().buildProductGridShimmer();
    }

    return _shopDetails != null
        ? buildStoreHome(context)
        : buildStoreHomeShimmer(context);
  }

  Container buildTopSelling(BuildContext context) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 0.0),
            child: Text(
              AppLocalizations.of(context)!.top_selling_products_ucf,
              style: TextStyle(
                color: MyTheme.font_grey,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          buildTopSellingProducts(),
        ],
      ),
    );
  }

  Container buildAllProducts(BuildContext context) {
    return Container(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 0.0),
            child: Text(
              AppLocalizations.of(context)!.all_products_ucf,
              style: TextStyle(
                color: MyTheme.font_grey,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
          buildAllProductList(),
        ],
      ),
    );
  }

  Widget buildStoreHome(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        if (_featuredProducts.isNotEmpty) buildFeaturedProductsSection(),
        SizedBox(height: 24.h),
        Container(
          color: MyTheme.bgColour,
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(20.w, 10.h, 0.0, 4.h),
                child: Text(
                  AppLocalizations.of(context)!.new_arrivals_products_ucf,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 15.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ),
              buildNewArrivalProducts(context),
            ],
          ),
        ),
      ],
    );
  }

  Widget buildStoreHomeShimmer(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        buildFeaturedProductsShimmerSection(),
        Padding(
          padding: EdgeInsets.fromLTRB(18.w, 20.h, 18.w, 0.0),
          child: ShimmerHelper().buildBasicShimmer(
            height: 15.h,
            width: 90.w,
            radius: 0,
          ),
        ),
        ShimmerHelper().buildProductGridShimmer(),
      ],
    );
  }

  //Featured Products
  Widget buildFeaturedProductsSection() {
    return Padding(
      padding: EdgeInsets.only(top: 16.h),
      child: Container(
        height: 296.h,
        decoration: BoxDecoration(color: Color(0xffF2F1F6)),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Padding(
              padding: EdgeInsets.only(left: 20.w, top: 20.h),
              child: Text(
                LangText(context).local.featured_products_ucf,
                style: TextStyle(
                  fontSize: 18.sp,
                  fontWeight: FontWeight.bold,
                  color: const Color.fromARGB(255, 0, 0, 0),
                ),
              ),
            ),
            Container(
              height: 240.h,
              padding: EdgeInsets.only(top: 15.h),
              width: double.infinity,
              child: ListView.separated(
                scrollDirection: Axis.horizontal,
                padding: EdgeInsets.only(left: 20.w),
                itemBuilder: (context, index) {
                  return SizedBox(
                    height: 200.h,
                    width: 140.w,
                    child: FeaturedProductCard(
                      id: _featuredProducts[index].id,
                      slug: _featuredProducts[index].slug,
                      image: _featuredProducts[index].thumbnailImage,
                      name: _featuredProducts[index].name,
                      mainPrice: _featuredProducts[index].mainPrice,
                      strokedPrice: _featuredProducts[index].strokedPrice,
                      isWholesale: null,
                    ),
                  );
                },
                separatorBuilder: (context, index) {
                  return Container(width: 14.w);
                },
                itemCount: _featuredProducts.length,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildFeaturedProductsShimmerSection() {
    return Container(
      margin: EdgeInsets.only(top: 20.h),
      height: 280.h,
      decoration: BoxDecoration(
        color: MyTheme.mainColor,
        image: DecorationImage(image: AssetImage("assets/background_1.png")),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.only(left: 18.w, top: 20.h),
            child: Column(
              children: [
                ShimmerHelper().buildBasicShimmer(
                  height: 15.h,
                  width: 90.w,
                  radius: 0,
                ),
              ],
            ),
          ),
          Container(
            height: 239.h,
            padding: EdgeInsets.only(top: 10.h, bottom: 20.h),
            width: double.infinity,
            child: ListView.separated(
              itemCount: 10,
              scrollDirection: Axis.horizontal,
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              itemBuilder: (context, index) {
                return SizedBox(
                  height: 196.h,
                  width: 124.w,
                  child: ShimmerHelper().buildBasicShimmer(
                    height: 196.h,
                    width: 124.w,
                  ),
                );
              },
              separatorBuilder: (context, index) {
                return Container(width: 14.w);
              },
            ),
          ),
        ],
      ),
    );
  }


  Widget buildTabOption(BuildContext context) {
    final tabs = [
      LangText(context).local.store_home_ucf,
      LangText(context).local.top_selling_products_ucf,
      LangText(context).local.all_products_ucf,
    ];

    return SizedBox(
      height: 31.h,
      child: ListView.separated(
        scrollDirection: Axis.horizontal,
        padding: EdgeInsets.zero,
        itemCount: tabs.length,
        separatorBuilder: (_, __) => SizedBox(width: 8.w),
        itemBuilder: (context, index) {
          return buildTabOptionItem(
            context,
            index,
            tabs[index],
          );
        },
      ),
    );
  }
  Widget buildTabOptionShimmer(BuildContext context) {
    return Container(
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceBetween,
        children: [
          AnimatedContainer(
            duration: Duration(milliseconds: 800),
            height: 30.h,
            width: DeviceInfo(context).width! / 4,
            decoration: BoxDecorations.buildBoxDecoration_1(),
            child: ShimmerHelper().buildBasicShimmer(
              height: 30.h,
              width: DeviceInfo(context).width! / 4,
            ),
          ),
          AnimatedContainer(
            duration: Duration(milliseconds: 800),
            height: 30.h,
            width: DeviceInfo(context).width! / 4,
            decoration: BoxDecorations.buildBoxDecoration_1(),
            child: ShimmerHelper().buildBasicShimmer(
              height: 30.h,
              width: DeviceInfo(context).width! / 4,
            ),
          ),
          AnimatedContainer(
            duration: Duration(milliseconds: 800),
            height: 30.h,
            width: DeviceInfo(context).width! / 4,
            decoration: BoxDecorations.buildBoxDecoration_1(),
            child: ShimmerHelper().buildBasicShimmer(
              height: 30.h,
              width: DeviceInfo(context).width! / 4,
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTabOptionItem(
      BuildContext context,
      int index,
      String text,
      ) {
    final bool isSelected = tabOptionIndex == index;

    return AnimatedContainer(
      duration: const Duration(milliseconds: 250),
      curve: Curves.easeInOut,
      height: 31.h,
      padding: EdgeInsets.symmetric(horizontal: 14.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(8.r),
        color: isSelected ? MyTheme.accent_color : MyTheme.white,
        border: Border.all(
          color: isSelected
              ? MyTheme.accent_color
              : Colors.grey.shade300,
        ),
      ),
      child: Material(
        color: Colors.transparent,
        child: InkWell(
          borderRadius: BorderRadius.circular(8.r),
          onTap: () {
            if (tabOptionIndex != index) {
              setState(() {
                tabOptionIndex = index;
              });
            }
          },
          child: Center(
            child: Text(
              text,
              maxLines: 1,
              style: TextStyle(
                fontSize: 10.sp,
                color: isSelected
                    ? MyTheme.white
                    : MyTheme.dark_font_grey,
                fontWeight:
                isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
          ),
        ),
      ),
    );
  }
  //Top Carousel Slider
  buildCarouselSlider(context) {
    if (_shopDetails == null) {
      return Padding(
        padding: EdgeInsets.all(16.r),
        child: ShimmerHelper().buildBasicShimmer(height: 100.h),
      );
    } else if (_carouselImageList.isNotEmpty) {
      return Container(
        width: double.infinity,
        decoration: BoxDecoration(),
        child: CarouselSlider(
          options: CarouselOptions(
            height: 177.h,
            aspectRatio: 3.7,
            viewportFraction: 1.0,
            initialPage: 0,
            enableInfiniteScroll: true,
            reverse: false,
            autoPlay: true,
            autoPlayInterval: Duration(seconds: 5),
            autoPlayAnimationDuration: Duration(milliseconds: 1000),
            autoPlayCurve: Curves.easeInExpo,
            enlargeCenterPage: false,
            scrollDirection: Axis.horizontal,
            onPageChanged: (index, reason) {
              setState(() {
                _currentSlider = index;
              });
            },
          ),
          items: _carouselImageList.map((i) {
            return Builder(
              builder: (BuildContext context) {
                return Stack(
                  children: <Widget>[
                    SizedBox(
                      height: 177.h,
                      width: double.infinity,
                      child: ClipRRect(
                        child: FadeInImage.assetNetwork(
                          placeholder: 'assets/placeholder_rectangle.png',
                          image: i,
                          fit: BoxFit.cover,
                        ),
                      ),
                    ),
                    Align(
                      alignment: Alignment.bottomCenter,
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.center,
                        children: _carouselImageList.map((url) {
                          int index = _carouselImageList.indexOf(url);
                          return Container(
                            width: 8.w,
                            height: 8.h,
                            margin: EdgeInsets.symmetric(
                              vertical: 10.h,
                              horizontal: 4.w,
                            ),
                            decoration: BoxDecoration(
                              shape: BoxShape.circle,
                              border: Border.all(
                                color: _currentSlider == index
                                    ? Colors.white
                                    : Color(0xffE62E04),
                                width: 1.0,
                              ),
                              color: _currentSlider == index
                                  ? Color(0xffE62E04)
                                  : Colors.transparent,
                              boxShadow: [
                                BoxShadow(
                                  color: Colors.black.withValues(alpha: 0.2),
                                  spreadRadius: 2,
                                  blurRadius: 4,
                                  offset: Offset(0, 2),
                                ),
                              ],
                            ),
                          );
                        }).toList(),
                      ),
                    ),
                  ],
                );
              },
            );
          }).toList(),
        ),
      );
    } else {
      return Container();
    }
  }

  Widget buildTopSellingProducts() {
    return MasonryGridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 14.h,
      crossAxisSpacing: 14.w,
      itemCount: _topProducts.length,
      shrinkWrap: true,
      padding: EdgeInsets.only(top: 10.h, bottom: 10.h, left: 18.w, right: 18.w),
      physics: NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return FeaturedProductCard(
          id: _topProducts[index].id,
          slug: _topProducts[index].slug,
          image: _topProducts[index].thumbnailImage,
          name: _topProducts[index].name,
          mainPrice: _topProducts[index].mainPrice,
          strokedPrice: _topProducts[index].strokedPrice,
          hasDiscount: _topProducts[index].hasDiscount ?? false,
          discount: _topProducts[index].discount,
          isWholesale: _topProducts[index].isWholesale,
        );
      },
    );
  }

  ///New Arrivals Product
  Widget buildNewArrivalProducts(context) {
    if (!_newArrivalProductInit && _newArrivalProducts.isEmpty) {
      return SingleChildScrollView(
        child: ShimmerHelper().buildProductGridShimmer(),
      );
    } else if (_newArrivalProducts.isNotEmpty) {
      return MasonryGridView.count(
        crossAxisCount: 2,
        mainAxisSpacing: 14.h,
        crossAxisSpacing: 14.w,
        itemCount: _newArrivalProducts.length,
        shrinkWrap: true,
        padding: EdgeInsets.only(top: 10.h, bottom: 10.h, left: 18.w, right: 18.w),
        physics: NeverScrollableScrollPhysics(),
        itemBuilder: (context, index) {
          return FeaturedProductCard(
            id: _newArrivalProducts[index].id,
            slug: _newArrivalProducts[index].slug,
            image: _newArrivalProducts[index].thumbnailImage,
            name: _newArrivalProducts[index].name,
            mainPrice: _newArrivalProducts[index].mainPrice,
            strokedPrice: _newArrivalProducts[index].strokedPrice,
            hasDiscount: _newArrivalProducts[index].hasDiscount ?? false,
            discount: _newArrivalProducts[index].discount,
            isWholesale: _newArrivalProducts[index].isWholesale,
          );
        },
      );
    } else if (_newArrivalProducts.isEmpty) {
      return Center(
        child: Text(AppLocalizations.of(context)!.no_product_is_available),
      );
    } else {
      return Container();
    }
  }

  Widget buildAllProductList() {
    return MasonryGridView.count(
      crossAxisCount: 2,
      mainAxisSpacing: 14.h,
      crossAxisSpacing: 14.w,
      itemCount: _allProductList.length,
      shrinkWrap: true,
      padding: EdgeInsets.only(top: 10.h, bottom: 10.h, left: 18.w, right: 18.w),
      physics: NeverScrollableScrollPhysics(),
      itemBuilder: (context, index) {
        return FeaturedProductCard(
          id: _allProductList[index].id,
          slug: _allProductList[index].slug,
          image: _allProductList[index].thumbnailImage,
          name: _allProductList[index].name,
          mainPrice: _allProductList[index].mainPrice,
          strokedPrice: _allProductList[index].strokedPrice,
          hasDiscount: _allProductList[index].hasDiscount ?? false,
          discount: _allProductList[index].discount,
          isWholesale: _allProductList[index].isWholesale,
        );
      },
    );
  }

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: MyTheme.bgColour,
      scrolledUnderElevation: 0.0,
      toolbarHeight: 50.h,
      leading: Builder(
        builder: (context) => IconButton(
          padding: EdgeInsets.zero,
          icon: UsefulElements.backButton(context),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      title: buildAppbarShopTitle(),
      elevation: 0.0,
      titleSpacing: 0,
    );
  }

  //Shop details
  Widget buildShopDetails() {
    return Container(
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: <Widget>[
          Container(
            width: 60.w,
            height: 60.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(6.r),
              boxShadow: [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.04),
                  blurRadius: 10,
                  spreadRadius: 0.0,
                  offset: Offset(0.0, 5.0),
                ),
              ],
            ),
            padding: EdgeInsets.all(8.r),
            child: AIZImage.radiusImage(_shopDetails?.logo ?? "", 5)
          ),
          Container(
            padding: EdgeInsets.only(left: 10.w),
            width: DeviceInfo(context).width! / 2.5,
            height: 60.h,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _shopDetails?.name ?? "",
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    color: Colors.black,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                buildRatingWithCountRow(),
                Text(
                  _shopDetails?.address ?? "",
                  overflow: TextOverflow.ellipsis,
                  maxLines: 1,
                  style: TextStyle(
                    color: Color(0xff6B7377),
                    fontSize: 10.sp,
                    fontWeight: FontWeight.normal,
                  ),
                ),
              ],
            ),
          ),
          Spacer(),
          Container(
            height: 28.h,
            width: 91.w,
            decoration: BoxDecoration(
              color: Color(0xffFEF0D7),

              borderRadius: BorderRadius.circular(3.r),
            ),
            child: Btn.basic(
              padding: EdgeInsets.zero,
              color: _isThisSellerFollowed != null && _isThisSellerFollowed!
                  ? MyTheme.green_light
                  : MyTheme.amber,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6.r),
                side: BorderSide(
                  color: _isThisSellerFollowed != null && _isThisSellerFollowed!
                      ? MyTheme.green
                      : MyTheme.golden,
                ),
              ),
              onPressed: () {
                if (!is_logged_in.$) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return Login();
                      },
                    ),
                  );
                  return;
                }
                if (_isThisSellerFollowed != null) {
                  if (_isThisSellerFollowed!) {
                    removedFollow(_shopDetails?.id);
                  } else {
                    addFollow(_shopDetails?.id);
                  }
                }
              },
              child: Text(
                _isThisSellerFollowed != null && _isThisSellerFollowed!
                    ? LangText(context).local.followed_ucf
                    : LangText(context).local.follow_ucf,
                style: TextStyle(
                  fontSize: 10.sp,
                  color: _isThisSellerFollowed != null && _isThisSellerFollowed!
                      ? MyTheme.green
                      : MyTheme.golden,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildShopDetailsShimmer() {
    return Row(
      crossAxisAlignment: CrossAxisAlignment.center,
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        Container(
          width: 60.w,
          height: 60.h,
          decoration: BoxDecorations.buildBoxDecoration_1(),
          child: ClipRRect(
            borderRadius: BorderRadius.circular(5.r),
            child: ShimmerHelper().buildBasicShimmer(height: 60.h, width: 60.w),
          ),
        ),
        Flexible(
          child: Container(
            padding: EdgeInsets.only(left: 10.w),
            width: DeviceInfo(context).width! / 2,
            height: 60.h,
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                ShimmerHelper().buildBasicShimmer(
                  height: 16.h,
                  width: DeviceInfo(context).width! / 4,
                ),
                ShimmerHelper().buildBasicShimmer(
                  height: 16.h,
                  width: DeviceInfo(context).width! / 4,
                ),
                ShimmerHelper().buildBasicShimmer(
                  height: 16.h,
                  width: DeviceInfo(context).width! / 4,
                ),
              ],
            ),
          ),
        ),
        Container(
          height: 30.h,
          decoration: BoxDecorations.buildBoxDecoration_1(),
          child: ShimmerHelper().buildBasicShimmer(
            height: 30.h,
            width: DeviceInfo(context).width! / 4,
          ),
        ),
      ],
    );
  }

  buildAppbarShopTitle() {
    return Row(
      mainAxisAlignment: MainAxisAlignment.start,
      children: <Widget>[
        SizedBox(
          width: DeviceInfo(context).width! - 70,
          child: Text(
            _shopDetails?.name ?? "",
            overflow: TextOverflow.ellipsis,
            maxLines: 1,
            style: TextStyle(
              color: MyTheme.dark_font_grey,
              fontSize: 14.sp,
              fontWeight: FontWeight.w600,
            ),
          ),
        ),
      ],
    );
  }

  Row buildRatingWithCountRow() {
    return Row(
      children: [
        RatingBar(
          itemSize: 14.w,
          ignoreGestures: true,
          initialRating: double.parse((_shopDetails?.rating ?? 0).toString()),
          direction: Axis.horizontal,
          allowHalfRating: true,
          itemCount: 5,
          ratingWidget: RatingWidget(
            full: Icon(Icons.star, color: Colors.amber),
            half: Icon(Icons.star_half, color: Colors.amber),
            empty: Icon(Icons.star, color: Color.fromRGBO(224, 224, 225, 1)),
          ),
          onRatingUpdate: (rating) {},
        ),
      ],
    );
  }
}

//Featured Products
class FeaturedProductCard extends StatefulWidget {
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

  const FeaturedProductCard({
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
  State<FeaturedProductCard> createState() => _FeaturedProductCardState();
}


class _FeaturedProductCardState extends State<FeaturedProductCard> {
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
                  : ProductDetails(slug: widget.slug);
            },
          ),
        );
      },
      child: Container(
        child: Stack(
          children: [
            Column(
              children: <Widget>[
                AspectRatio(
                  aspectRatio: 1,
                  child: SizedBox(
                    width: double.infinity,
                    child: AIZImage.radiusImage(
                      widget.image ?? 'assets/placeholder.png',
                      10.r,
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
                        padding: EdgeInsets.fromLTRB(16.w, 5.h, 16.w, 0),
                        child: Text(
                          widget.name ?? 'No Name',
                          overflow: TextOverflow.ellipsis,
                          maxLines: 2,
                          style: TextStyle(
                            color: MyTheme.font_grey,
                            fontSize: 14.sp,
                            height: 1.2,
                            fontWeight: FontWeight.w400,
                          ),
                        ),
                      ),
                      if (widget.hasDiscount)
                        Padding(
                          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 0),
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
                              fontWeight: FontWeight.normal,
                            ),
                          ),
                        )
                      else
                        SizedBox(height: 4.h),
                      Padding(
                        padding: EdgeInsets.fromLTRB(16.w, 0, 16.w, 16.h),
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
                          style: MyTheme.priceText(color: MyTheme.blackColour),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            Positioned.fill(
              child: Align(
                alignment: Alignment.topRight,
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.end,
                  children: [
                    if (widget.hasDiscount)
                      Container(
                        height: 20.h,
                        width: 48.w,
                        margin: EdgeInsets.only(top: 8.h, right: 8.w, bottom: 15.h),
                        decoration: BoxDecoration(
                          color: MyTheme.accent_color,
                          borderRadius: BorderRadius.circular(10.r),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0x14000000),
                              offset: Offset(-1, 1),
                              blurRadius: 1,
                            ),
                          ],
                        ),
                        child: Center(
                          child: Text(
                            widget.discount ?? '',
                            style: TextStyle(
                              fontSize: 10.sp,
                              color: Colors.white,
                              fontWeight: FontWeight.w700,
                              height: 1.8,
                            ),
                            textHeightBehavior: TextHeightBehavior(
                              applyHeightToFirstAscent: false,
                            ),
                            softWrap: false,
                          ),
                        ),
                      ),

                    if (whole_sale_addon_installed.$ && (widget.isWholesale ?? false))
                      Container(
                        padding: EdgeInsets.symmetric(
                          horizontal: 12.w,
                          vertical: 4.h,
                        ),
                        decoration: BoxDecoration(
                          color: Colors.blueGrey,
                          borderRadius: BorderRadius.only(
                            topRight: Radius.circular(6.r),
                            bottomLeft: Radius.circular(6.r),
                          ),
                          boxShadow: [
                            BoxShadow(
                              color: const Color(0x14000000),
                              offset: Offset(-1, 1),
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
                            height: 1.8,
                          ),
                          textHeightBehavior: TextHeightBehavior(
                            applyHeightToFirstAscent: false,
                          ),
                          softWrap: false,
                        ),
                      ),
                  ],
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}