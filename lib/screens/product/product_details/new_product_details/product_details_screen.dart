import 'dart:async';
import 'package:active_ecommerce_cms_demo_app/providers/whatsapp_provider.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/new_product_details/provider/product_details_provider.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/new_product_details/widgets/bottom_action_bar.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/new_product_details/widgets/common_widget_for_description.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/new_product_details/widgets/product_description_section.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/new_product_details/widgets/product_info_section.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/new_product_details/widgets/product_policy_section.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/new_product_details/widgets/product_queries_section.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/new_product_details/widgets/product_review_section.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/new_product_details/widgets/product_variant_section.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/new_product_details/widgets/seller_info_chat.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/product_details/widget_for_product_details/product_media_slider.dart';
import 'package:badges/badges.dart' as badges;
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:provider/provider.dart';
import 'package:share_plus/share_plus.dart';
import '../../../../custom/box_decorations.dart';
import '../../../../custom/btn.dart';
import '../../../../custom/device_info.dart';
import '../../../../custom/lang_text.dart';
import '../../../../helpers/shared_value_helper.dart';
import '../../../../my_theme.dart';
import '../../../../presenter/cart_counter.dart';
import '../../../checkout/cart.dart';
import '../../widgets/tappable_icon_widget.dart';

class ProductDetails extends StatelessWidget {
  final String slug;

  const ProductDetails({super.key, required this.slug});

  @override
  Widget build(BuildContext context) {
    return ChangeNotifierProvider(
      create: (context) => ProductDetailsProvider(slug)..fetchAll(context),
      child: const ProductDetailsView(),
    );
  }
}

class ProductDetailsView extends StatelessWidget {
  const ProductDetailsView({super.key});

  @override
  Widget build(BuildContext context) {
    return const ProductDetailsViewContent();
  }
}

class ProductDetailsViewContent extends StatefulWidget {
  const ProductDetailsViewContent({super.key});

  @override
  State<ProductDetailsViewContent> createState() =>
      _ProductDetailsViewContentState();
}

class _ProductDetailsViewContentState extends State<ProductDetailsViewContent>
    with TickerProviderStateMixin {
  final ScrollController _mainScrollController = ScrollController();
  final ValueNotifier<double> _scrollPositionNotifier = ValueNotifier<double>(
    0.0,
  );
  late TabController _tabController;

  final GlobalKey _descriptionKey = GlobalKey();
  final GlobalKey _relatedKey = GlobalKey();
  final GlobalKey _reviewsKey = GlobalKey();
  final GlobalKey _queriesKey = GlobalKey();
  final GlobalKey _frequentlyKey = GlobalKey();
  final GlobalKey _sellerProductsKey = GlobalKey();
  final GlobalKey _lastViewedKey = GlobalKey();

  bool _isProgrammaticScroll = false;
  int _lastCheckTime = 0;

  @override
  void initState() {
    super.initState();
    int tabLength = is_logged_in.$ ? 7 : 6;
    _tabController = TabController(length: tabLength, vsync: this);
    _mainScrollController.addListener(_onScroll);

    Future.microtask(() {
      Provider.of<WhatsAppProvider>(context, listen: false).load();
    });
  }

  @override
  void dispose() {
    _mainScrollController.removeListener(_onScroll);
    _mainScrollController.dispose();
    _scrollPositionNotifier.dispose();
    _tabController.dispose();
    super.dispose();
  }

  void _onScroll() {
    _scrollPositionNotifier.value = _mainScrollController.position.pixels;
    if (_isProgrammaticScroll) return;

    final int now = DateTime.now().millisecondsSinceEpoch;
    if (now - _lastCheckTime < 100) {
      return;
    }
    _lastCheckTime = now;

    final double stickyThreshold = 56.h + 48.h + 24.h;

    double getSectionTop(GlobalKey key) {
      final box = key.currentContext?.findRenderObject() as RenderBox?;
      return box != null ? box.localToGlobal(Offset.zero).dy : double.infinity;
    }

    final relatedTop = getSectionTop(_relatedKey);
    final reviewsTop = getSectionTop(_reviewsKey);
    final queriesTop = getSectionTop(_queriesKey);
    final frequently = getSectionTop(_frequentlyKey);
    final sellerTop = getSectionTop(_sellerProductsKey);

    final lastViewedTop = is_logged_in.$
        ? getSectionTop(_lastViewedKey)
        : double.infinity;

    int currentTab = 0;
    if (is_logged_in.$ && lastViewedTop <= stickyThreshold) {
      currentTab = 6;
    } else if (sellerTop <= stickyThreshold) {
      currentTab = 5;
    } else if (frequently <= stickyThreshold) {
      currentTab = 4;
    } else if (queriesTop <= stickyThreshold) {
      currentTab = 3;
    } else if (reviewsTop <= stickyThreshold) {
      currentTab = 2;
    } else if (relatedTop <= stickyThreshold) {
      currentTab = 1;
    } else {
      currentTab = 0;
    }
    if (!_isProgrammaticScroll && _tabController.index != currentTab) {
      _tabController.index = currentTab;
    }
  }

  void _scrollToSection(GlobalKey key, int tabIndex) {
    _isProgrammaticScroll = true;
    _tabController.index = tabIndex;

    final box = key.currentContext?.findRenderObject() as RenderBox?;
    if (box != null) {
      final position = box.localToGlobal(Offset.zero);
      final currentScroll = _mainScrollController.offset;
      final pinnedOffset = 56.h + 48.h;
      final targetOffset = currentScroll + position.dy - pinnedOffset;

      _mainScrollController
          .animateTo(
            targetOffset.clamp(
              0.0,
              _mainScrollController.position.maxScrollExtent,
            ),
            duration: const Duration(milliseconds: 350),
            curve: Curves.easeInOut,
          )
          .then((_) {
            Future.delayed(const Duration(milliseconds: 50), () {
              _isProgrammaticScroll = false;
            });
          });
    } else {
      _isProgrammaticScroll = false;
    }
  }

  onPressShare(context, ProductDetailsProvider provider) {
    return showDialog(
      context: context,
      builder: (BuildContext context) {
        return StatefulBuilder(
          builder: (context, StateSetter setModalState) {
            return AlertDialog(
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(10.r),
              ),
              backgroundColor: MyTheme.white,
              contentPadding: EdgeInsets.only(
                top: 36.0.h,
                left: 36.0.w,
                right: 36.0.w,
                bottom: 2.0.h,
              ),
              content: SizedBox(
                width: 400.w,
                child: SingleChildScrollView(
                  child: Column(
                    children: [
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.0.h),
                        child: GestureDetector(
                          onTap: () {
                            provider.onCopyTap();
                            setModalState(() {});
                            final link = provider.productDetails?.link;
                            if (link != null) {
                              Clipboard.setData(ClipboardData(text: link));
                            }
                          },
                          child: Container(
                            width: 160.w,
                            height: 40.h,
                            decoration: BoxDecoration(
                              color: const Color.fromRGBO(253, 253, 253, 1),
                              borderRadius: BorderRadius.circular(8.0.r),
                              border: Border.all(color: MyTheme.light_grey),
                            ),
                            child: Center(
                              child: provider.showCopied
                                  ? Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.check,
                                          color: Colors.green,
                                          size: 18.sp,
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.copied_ucf,
                                          style: TextStyle(
                                            color: MyTheme.medium_grey,
                                            fontSize: 12.sp,
                                          ),
                                        ),
                                      ],
                                    )
                                  : Row(
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      children: [
                                        Icon(
                                          Icons.copy,
                                          color: MyTheme.medium_grey,
                                          size: 18.sp,
                                        ),
                                        SizedBox(width: 6.w),
                                        Text(
                                          AppLocalizations.of(
                                            context,
                                          )!.copy_product_link_ucf,
                                          style: TextStyle(
                                            color: MyTheme.medium_grey,
                                          ),
                                        ),
                                      ],
                                    ),
                            ),
                          ),
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(bottom: 8.0.h),
                        child: GestureDetector(
                          onTap: () =>
                              Share.share(provider.productDetails!.link!),
                          child: Container(
                            width: 160.w,
                            height: 40.h,
                            decoration: BoxDecoration(
                              color: MyTheme.accent_color,
                              borderRadius: BorderRadius.circular(8.0.r),
                            ),
                            padding: EdgeInsets.fromLTRB(10.w, 0, 5.w, 0),
                            child: Row(
                              children: [
                                Icon(
                                  CupertinoIcons.arrowshape_turn_up_right,
                                  color: Colors.white,
                                  size: 18.sp,
                                ),
                                SizedBox(width: 5.w),
                                Text(
                                  AppLocalizations.of(
                                    context,
                                  )!.share_options_ucf,
                                  style: TextStyle(color: Colors.white),
                                ),
                              ],
                            ),
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              actions: [
                Btn.minWidthFixHeight(
                  minWidth: 75.w,
                  height: 30.h,
                  color: const Color.fromRGBO(253, 253, 253, 1),
                  shape: RoundedRectangleBorder(
                    borderRadius: BorderRadius.circular(8.0.r),
                    side: BorderSide(color: MyTheme.light_grey),
                  ),
                  child: Text(
                    LangText(context).local.close_all_capital,
                    style: TextStyle(color: MyTheme.font_grey),
                  ),
                  onPressed: () =>
                      Navigator.of(context, rootNavigator: true).pop(),
                ),
              ],
            );
          },
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    final provider = context.watch<ProductDetailsProvider>();

    List<Tab> tabList = [
      const Tab(text: "Description"),
      const Tab(text: "Related Products"),
      const Tab(text: "Reviews & Ratings"),
      const Tab(text: "Product Queries"),
      const Tab(text: "Frequently Bought"),
      const Tab(text: "More From Seller"),
    ];
    if (is_logged_in.$) {
      tabList.add(const Tab(text: "Last Viewed"));
    }
    return Directionality(
      textDirection: app_language_rtl.$!
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Scaffold(
        floatingActionButton: ProductFloatingActionButton(provider: provider),
        floatingActionButtonLocation: FloatingActionButtonLocation.endFloat,
        extendBody: true,
        backgroundColor: MyTheme.bgColour,
        bottomNavigationBar: ProductBottomAppBar(provider: provider),
        body: RefreshIndicator(
          color: MyTheme.accent_color,
          backgroundColor: Colors.white,
          displacement: 10.0,
          edgeOffset: 0,
          onRefresh: () => provider.onPageRefresh(context),
          child: CustomScrollView(
            controller: _mainScrollController,
            physics: const ClampingScrollPhysics(),
            slivers: <Widget>[
              SliverAppBar(
                elevation: 0,
                scrolledUnderElevation: 0.0,
                backgroundColor: MyTheme.bgColour,
                pinned: true,
                stretch: true,
                automaticallyImplyLeading: false,
                expandedHeight: 355.0.h,
                title: ValueListenableBuilder<double>(
                  valueListenable: _scrollPositionNotifier,
                  builder: (context, scrollPos, child) {
                    return AnimatedOpacity(
                      opacity: scrollPos > 250 ? 1 : 0,
                      duration: const Duration(milliseconds: 200),
                      child: IgnorePointer(
                        ignoring: scrollPos <= 250,
                        child: Container(
                          padding: EdgeInsets.only(left: 8.w),
                          width: DeviceInfo(context).width! / 1,
                          child: Text(
                            "${provider.productDetails != null ? provider.productDetails!.name : ''}",
                            style: TextStyle(
                              color: MyTheme.dark_font_grey,
                              fontSize: 13.sp,
                              fontWeight: FontWeight.bold,
                            ),
                          ),
                        ),
                      ),
                    );
                  },
                ),
                flexibleSpace: FlexibleSpaceBar(
                  stretchModes: const [],
                  background: Stack(
                    children: [
                      Positioned.fill(
                        child: ProductMediaSlider(
                          onPurchase: () => provider.addToCart(
                            mode: "buy_now",
                            context: context,
                          ),
                          price: provider.formatPrice(
                            provider.singlePriceString,
                          ),
                          mediaList: provider.mediaList,
                          carouselController: provider.carouselController,
                        ),
                      ),
                      Padding(
                        padding: EdgeInsets.only(
                          top: 48.h,
                          left: 33.w,
                          right: 33.w,
                        ),
                        child: Row(
                          children: [
                            Builder(
                              builder: (context) => SizedBox(
                                width: 40.w,
                                height: 40.h,
                                child: InkWell(
                                  borderRadius: BorderRadius.circular(20.r),
                                  onTap: () {
                                    if (Navigator.of(context).canPop()) {
                                      Navigator.of(context).pop();
                                    } else if (context.canPop()) {
                                      context.pop();
                                    } else {
                                      context.go("/");
                                    }
                                  },
                                  child: Center(
                                    child: Container(
                                      decoration:
                                          BoxDecorations.buildCircularButtonDecorationForProductDetails(),
                                      width: 36.w,
                                      height: 36.h,
                                      child: Center(
                                        child: Icon(
                                          CupertinoIcons.arrow_left,
                                          color: MyTheme.dark_font_grey,
                                          size: 20.sp,
                                        ),
                                      ),
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            const Spacer(),
                            InkWell(
                              onTap: () {
                                Navigator.push(
                                  context,
                                  MaterialPageRoute(
                                    builder: (context) =>
                                        Cart(hasBottomnav: false),
                                  ),
                                ).then(
                                  (value) => provider.onPageRefresh(context),
                                );
                              },
                              child: Container(
                                decoration:
                                    BoxDecorations.buildCircularButtonDecorationForProductDetails(),
                                width: 32.w,
                                height: 32.h,
                                padding: EdgeInsets.all(2.r),
                                child: badges.Badge(
                                  position: badges.BadgePosition.topEnd(
                                    top: -6.h,
                                    end: -6.w,
                                  ),
                                  badgeStyle: badges.BadgeStyle(
                                    shape: badges.BadgeShape.circle,
                                    badgeColor: MyTheme.accent_color,
                                    borderRadius: BorderRadius.circular(10.r),
                                  ),
                                  badgeAnimation:
                                      const badges.BadgeAnimation.slide(
                                        toAnimate: true,
                                      ),
                                  stackFit: StackFit.loose,
                                  badgeContent: Consumer<CartCounter>(
                                    builder: (context, cart, child) {
                                      return Text(
                                        "${cart.cartCounter}",
                                        style: TextStyle(
                                          fontSize: 12.sp,
                                          color: Colors.white,
                                        ),
                                      );
                                    },
                                  ),
                                  child: Center(
                                    child: Image.asset(
                                      "assets/cart.png",
                                      color: MyTheme.dark_font_grey,
                                      height: 16.h,
                                    ),
                                  ),
                                ),
                              ),
                            ),
                            SizedBox(width: 15.w),
                            InkWell(
                              onTap: () => onPressShare(context, provider),
                              child: TappableIconWidget(
                                icon: Icons.share_outlined,
                                color: MyTheme.dark_font_grey,
                              ),
                            ),
                            SizedBox(width: 15.w),
                            InkWell(
                              onTap: () => provider.onWishTap(context),
                              child: TappableIconWidget(
                                icon: Icons.favorite,
                                color: provider.isInWishList
                                    ? const Color.fromRGBO(230, 46, 4, 1)
                                    : MyTheme.dark_font_grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              SliverToBoxAdapter(
                child: Padding(
                  padding: EdgeInsets.symmetric(vertical: 5.h),
                  child: Container(
                    padding: EdgeInsets.symmetric(horizontal: 16.w),
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(6.r),
                      color: Colors.white,
                    ),
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        ProductInfoSection(
                          provider: provider,
                          onAskTap: () => _scrollToSection(_queriesKey, 3),
                        ),
                        ProductSellerSection(provider: provider),
                        ProductVariantSection(provider: provider),
                        ProductPoliciesSection(provider: provider),
                      ],
                    ),
                  ),
                ),
              ),

              // --- STICKY TAB BAR SLIVER ---
              SliverPersistentHeader(
                pinned: true,
                delegate: StickyTabsHeaderDelegate(
                  tabController: _tabController,
                  tabs: tabList,
                  onTabTap: (index) {
                    if (index == 0) {
                      _scrollToSection(_descriptionKey, 0);
                    } else if (index == 1) {
                      _scrollToSection(_relatedKey, 1);
                    } else if (index == 2) {
                      _scrollToSection(_reviewsKey, 2);
                    } else if (index == 3) {
                      _scrollToSection(_queriesKey, 3);
                    } else if (index == 4) {
                      _scrollToSection(_frequentlyKey, 4);
                    } else if (index == 5) {
                      _scrollToSection(_sellerProductsKey, 5);
                    } else if (index == 6 && is_logged_in.$) {
                      _scrollToSection(_lastViewedKey, 6);
                    }
                  },
                ),
              ),

              // 1. Description Section
              SliverToBoxAdapter(
                child: Container(
                  key: _descriptionKey,
                  child: Column(
                    children: [
                      SizedBox(height: 24.h),
                      ProductDescriptionSection(provider: provider),
                    ],
                  ),
                ),
              ),

              // 2. Related Products Section
              SliverToBoxAdapter(
                child: Container(
                  key: _relatedKey,
                  child: ProductRowSection(
                    sectionTitle: 'Related Products',
                    products: provider.relatedProducts,
                    isLoading: !provider.relatedProductInit,
                    height: 220.0,
                  ),
                ),
              ),

              // 3. Reviews & Ratings Section
              SliverToBoxAdapter(
                child: Container(
                  key: _reviewsKey,
                  child: Column(
                    children: [
                      SizedBox(height: 24.h),
                      ProductReviewsSection(provider: provider),
                    ],
                  ),
                ),
              ),

              // 4. Product Queries Section
              SliverToBoxAdapter(
                child: Container(
                  key: _queriesKey,
                  child: Column(
                    children: [ProductQueriesSection(provider: provider)],
                  ),
                ),
              ),

              // 5. Frequently Bought Together Section
              SliverToBoxAdapter(
                child: Container(
                  key: _frequentlyKey,
                  child: ProductRowSection(
                    sectionTitle: 'Frequently Bought Together',
                    products: provider.frequentlyBoughtProducts,
                    isLoading: !provider.frequentlyBoughtInit,
                    height: 218.0,
                  ),
                ),
              ),

              // 6. More From Seller Section
              SliverToBoxAdapter(
                child: Container(
                  key: _sellerProductsKey,
                  child: ProductRowSection(
                    sectionTitle: "Products From This Seller",
                    products: provider.productFromSeller,
                    isLoading: !provider.topProductInit,
                    height: 218.0,
                  ),
                ),
              ),

              SliverToBoxAdapter(
                child: Visibility(
                  visible: is_logged_in.$,
                  child: Container(
                    key: _lastViewedKey,
                    child: Column(
                      children: [
                        ProductRowSection(
                          sectionTitle: 'Last Viewed Products',

                          products: provider.lastViewedProducts,

                          isLoading: !provider.lastViewedInit,
                          height: 220.0,
                        ),
                        SizedBox(height: 150.h),
                      ],
                    ),
                  ),
                ),
              ),
              SliverToBoxAdapter(child: SizedBox(height: 150.h)),
            ],
          ),
        ),
      ),
    );
  }
}

class StickyTabsHeaderDelegate extends SliverPersistentHeaderDelegate {
  final TabController tabController;
  final Function(int) onTabTap;
  final List<Tab> tabs;
  StickyTabsHeaderDelegate({
    required this.tabController,
    required this.onTabTap,
    required this.tabs,
  });

  @override
  double get minExtent => 48.h;
  @override
  double get maxExtent => 48.h;

  @override
  Widget build(
    BuildContext context,
    double shrinkOffset,
    bool overlapsContent,
  ) {
    return Container(
      height: 48.h,
      decoration: BoxDecoration(
        color: Colors.white,
        border: Border(
          bottom: BorderSide(color: const Color(0xFFE2E8F0), width: 1.h),
        ),
        boxShadow: overlapsContent
            ? [
                BoxShadow(
                  color: Colors.black.withValues(alpha: 0.05),
                  blurRadius: 4.r,
                  offset: const Offset(0, 2),
                ),
              ]
            : null,
      ),
      child: TabBar(
        controller: tabController,
        isScrollable: true,
        padding: EdgeInsets.zero,
        tabAlignment: TabAlignment.start,
        indicatorColor: MyTheme.accent_color,
        indicatorSize: TabBarIndicatorSize.tab,
        indicatorWeight: 2.h,
        labelColor: Colors.grey.shade700,
        labelStyle: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.bold,
          fontFamily: 'Public Sans',
        ),
        unselectedLabelColor: Colors.grey.shade700,
        unselectedLabelStyle: TextStyle(
          fontSize: 13.sp,
          fontWeight: FontWeight.normal,
        ),
        onTap: onTabTap,
        tabs: tabs,
      ),
    );
  }

  @override
  bool shouldRebuild(covariant StickyTabsHeaderDelegate oldDelegate) {
    return oldDelegate.tabController != tabController;
  }
}
