import 'dart:async';
import 'package:active_ecommerce_cms_demo_app/custom/aiz_route.dart';
import 'package:active_ecommerce_cms_demo_app/custom/device_info.dart';
import 'package:active_ecommerce_cms_demo_app/custom/lang_text.dart';
import 'package:active_ecommerce_cms_demo_app/custom/toast_component.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/auth_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/presenter/unRead_notification_counter.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/chat_repository.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/profile_repository.dart';
import 'package:active_ecommerce_cms_demo_app/screens/auction/auction_products.dart';
import 'package:active_ecommerce_cms_demo_app/screens/blog_list_screen.dart';
import 'package:active_ecommerce_cms_demo_app/screens/classified_ads/classified_ads.dart';
import 'package:active_ecommerce_cms_demo_app/screens/classified_ads/my_classified_ads.dart';
import 'package:active_ecommerce_cms_demo_app/screens/coupon/coupons.dart';
import 'package:active_ecommerce_cms_demo_app/screens/digital_product/digital_products.dart';
import 'package:active_ecommerce_cms_demo_app/screens/filter.dart';
import 'package:active_ecommerce_cms_demo_app/screens/product/top_selling_products.dart';
import 'package:active_ecommerce_cms_demo_app/screens/profile/recent_view_widget.dart';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_request_list.dart';
import 'package:active_ecommerce_cms_demo_app/screens/settings.dart';
import 'package:active_ecommerce_cms_demo_app/screens/wholesales_screen.dart';
import 'package:active_ecommerce_cms_demo_app/screens/wishlist/widgets/page_animation.dart';
import 'package:badges/badges.dart' as badges;
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:go_router/go_router.dart';
import 'package:one_context/one_context.dart';
import 'package:provider/provider.dart';
import 'package:route_transitions/route_transitions.dart';
import '../../presenter/cart_counter.dart';
import '../../repositories/auth_repository.dart';
import '../../repositories/product_repository.dart';
import '../auction/auction_bidded_products.dart';
import '../auction/auction_purchase_history.dart';
import '../chat/messenger_list.dart';
import '../club_point.dart';
import '../digital_product/purchased_digital_produts.dart';
import '../followed_sellers.dart';
import '../main.dart';
import '../notification/notification_list.dart';
import '../orders/order_list.dart';
import '../uploads/upload_file.dart';
import '../wallet.dart';
import '../wishlist/wishlist.dart';

class Profile extends StatefulWidget {
  const Profile({super.key, this.showBackButton = false});

  final bool showBackButton;

  @override
  State<Profile> createState() => _ProfileState();
}

class _ProfileState extends State<Profile> {
  final ScrollController _mainScrollController = ScrollController();
  final CartCounter counter = CartCounter();
  int _unreadMessageCounter = 0;
  int? _cartCounter = 0;
  String _cartCounterString = "00";
  int? _wishlistCounter = 0;
  String _wishlistCounterString = "00";
  int? _orderCounter = 0;
  String _orderCounterString = "00";
  late BuildContext loadingcontext;
  List<dynamic> recentViewedProducts = [];
  bool recentProductsLoaded = false;

  @override
  void initState() {
    super.initState();
    if (is_logged_in.$ == true) {
      fetchAll();
    }
  }

  @override
  void dispose() {
    _mainScrollController.dispose();
    super.dispose();
  }

  Future<bool> _showPermissionDialog(
    BuildContext context,
    String purpose,
  ) async {
    bool? userAgreed = await showDialog<bool>(
      context: context,
      barrierDismissible: false,
      builder: (BuildContext dialogContext) => AlertDialog(
        backgroundColor: Colors.white,
        title: const Text("Permission Required"),
        content: Text(purpose, textAlign: TextAlign.center),
        actions: <Widget>[
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(false),
            child: Text(AppLocalizations.of(context)!.deny_ucf),
          ),
          TextButton(
            onPressed: () => Navigator.of(dialogContext).pop(true),
            child: const Text("Agree"),
          ),
        ],
      ),
    );
    return userAgreed ?? false;
  }

  Future<void> _onPageRefresh() async {
    reset();
    fetchAll();
  }

  onPopped(value) async {
    reset();
    fetchAll();
  }

  fetchAll() {
    fetchCounters();
    fetchRecentProducts();
    getNotificationCount();
    fetchUnreadMessageCount();
  }

  fetchRecentProducts() async {
    var response = await ProductRepository().lastViewProduct();
    if (mounted) {
      recentViewedProducts = response.products ?? [];
      recentProductsLoaded = true;
      setState(() {});
    }
  }

  Future<void> fetchUnreadMessageCount() async {
    try {
      int unreadCount = 0;
      int page = 1;
      int lastPage = 1;

      do {
        final response = await ChatRepository().getConversationResponse(
          page: page,
        );
        final List<dynamic> conversations = List<dynamic>.from(
          response.conversationItemList ?? [],
        );
        unreadCount += conversations
            .where((item) => item.senderViewed != 1)
            .length;
        final dynamic responseLastPage = response.meta?.lastPage;
        lastPage = responseLastPage is int
            ? responseLastPage
            : int.tryParse(responseLastPage.toString()) ?? page;
        page++;
      } while (page <= lastPage);

      if (mounted) {
        setState(() {
          _unreadMessageCounter = unreadCount;
        });
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _unreadMessageCounter = 0;
        });
      }
    }
  }

  getNotificationCount() async {
    Provider.of<UnReadNotificationCounter>(context, listen: false).getCount();
  }

  fetchCounters() async {
    var profileCountersResponse = await ProfileRepository()
        .getProfileCountersResponse();

    _cartCounter = profileCountersResponse.cartItemCount;
    _wishlistCounter = profileCountersResponse.wishlistItemCount;
    _orderCounter = profileCountersResponse.orderCount;

    _cartCounterString = counterText(_cartCounter.toString(), defaultLength: 2);
    _wishlistCounterString = counterText(
      _wishlistCounter.toString(),
      defaultLength: 2,
    );
    _orderCounterString = counterText(
      _orderCounter.toString(),
      defaultLength: 2,
    );

    if (!mounted) return;
    setState(() {});
  }

  deleteAccountReq() async {
    loading();
    var response = await AuthRepository().getAccountDeleteResponse();
    if (!mounted) return;
    if (response.result) {
      AuthHelper().clearUserData();
      Navigator.pop(loadingcontext);
      context.go("/");
    }
    ToastComponent.showDialog(response.message);
  }

  String counterText(String txt, {int defaultLength = 3}) {
    var blankZeros = defaultLength == 3 ? "000" : "00";
    var leadingZeros = "";
    if (defaultLength == 3 && txt.length == 1) {
      leadingZeros = "00";
    } else if (defaultLength == 3 && txt.length == 2) {
      leadingZeros = "0";
    } else if (defaultLength == 2 && txt.length == 1) {
      leadingZeros = "0";
    }

    var newtxt = (txt == "" || txt == null.toString()) ? blankZeros : txt;

    if (defaultLength > txt.length) {
      newtxt = leadingZeros + newtxt;
    }

    return newtxt;
  }

  reset() {
    _cartCounter = 0;
    _cartCounterString = "00";
    _wishlistCounter = 0;
    _wishlistCounterString = "00";
    _orderCounter = 0;
    _orderCounterString = "00";
    if (mounted) setState(() {});
  }

  List<int> listItem = [0, 1, 2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12];

  onTapLogout(BuildContext context) async {
    AuthHelper().clearUserData();
    reset();
    context.go("/");
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: app_language_rtl.$!
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: buildView(context),
    );
  }

  Widget buildView(context) {
    return Container(
      color: MyTheme.accent_color,
      height: DeviceInfo(context).height,
      child: Stack(
        children: [
          Container(
            height: DeviceInfo(context).height! / 1.6,
            width: DeviceInfo(context).width,
            color: MyTheme.accent_color,
            alignment: Alignment.topRight,
            child: Image.asset("assets/background_1.png"),
          ),
          Scaffold(
            backgroundColor: Colors.transparent,
            appBar: buildCustomAppBar(context),
            body: buildBody(),
          ),
        ],
      ),
    );
  }

  RefreshIndicator buildBody() {
    return RefreshIndicator(
      color: MyTheme.accent_color,
      backgroundColor: MyTheme.white,
      onRefresh: _onPageRefresh,
      displacement: 10,
      child: buildBodyChildren(),
    );
  }

  CustomScrollView buildBodyChildren() {
    return CustomScrollView(
      controller: _mainScrollController,
      physics: const ClampingScrollPhysics(),
      slivers: [
        SliverList(
          delegate: SliverChildListDelegate([
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: buildCountersRow(),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 0.w),
              child: buildOrderQuickTabs(),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 0.w),
              child: buildSettingAndAddonsHorizontalMenu(),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 0.w),
              child: buildShoppingSection(),
            ),
            if (is_logged_in.$ &&
                recentProductsLoaded &&
                recentViewedProducts.isNotEmpty)
              Padding(
                padding: EdgeInsets.symmetric(horizontal: 0.w),
                child: ProfileRecentlyViewedSection(
                  products: recentViewedProducts,
                ),
              ),

            Container(
              color: Colors.white,
              child: Column(
                children: [
                  buildLogout(),
                  SizedBox(height: 100.h),
                ],
              ),
            ),

            if (is_logged_in.$ == false)
              Container(
                height: 140.h,
                width: double.infinity,
                color: Colors.white,
              ),
          ]),
        ),
      ],
    );
  }

  PreferredSize buildCustomAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: Size(DeviceInfo(context).width!, 95.h),
      child: SafeArea(
        child: Column(
          children: [
            Align(
              alignment: Alignment.topRight,
              child: Container(
                margin: EdgeInsets.only(right: 18.w),
                height: 25.h,
                child: InkWell(
                  onTap: () {
                    Navigator.pushAndRemoveUntil(
                      context,
                      MaterialPageRoute(builder: (context) => const Main()),
                      (route) => false,
                    );
                  },
                  child: Icon(Icons.close, color: MyTheme.white, size: 20.sp),
                ),
              ),
            ),
            Padding(
              padding: EdgeInsets.symmetric(horizontal: 18.w),
              child: buildAppbarSection(),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildOrderQuickTabs() {
    return Container(
      margin: EdgeInsets.only(top: 12.h),
      padding: EdgeInsets.symmetric(vertical: 4.h),
      decoration: BoxDecoration(color: MyTheme.bgColour),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  "Orders",
                  style: TextStyle(
                    fontSize: 14.sp,
                    color: MyTheme.dark_font_grey,
                    fontWeight: FontWeight.bold,
                  ),
                ),
                GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) => OrderList(
                          initialDeliveryStatus: '',
                          initialPaymentStatus: '',
                        ),
                      ),
                    );
                  },
                  child: Text(
                    "VIEW ALL",
                    style: TextStyle(
                      fontSize: 10.sp,
                      color: MyTheme.accent_color,
                      fontWeight: FontWeight.w500,
                      letterSpacing: 0.5,
                    ),
                  ),
                ),
              ],
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceEvenly,
              children: [
                _buildOrderTab(
                  icon: Icons.receipt_long_outlined,
                  label: "To pay",
                  bgColor: const Color(0xFFFCE4EC),
                  iconColor: const Color(0xFFC62828),
                  deliveryStatus: "",
                  paymentStatus: "unpaid",
                ),
                _buildOrderTab(
                  icon: Icons.check_circle_outline_rounded,
                  label: "Confirmed",
                  bgColor: const Color(0xFFE8F5E9),
                  iconColor: const Color(0xFF2E7D32),
                  deliveryStatus: "confirmed",
                  paymentStatus: "",
                ),
                _buildOrderTab(
                  icon: Icons.local_shipping_outlined,
                  label: "On the way",
                  bgColor: const Color(0xFFE3F2FD),
                  iconColor: const Color(0xFF1565C0),
                  deliveryStatus: "on_the_way",
                  paymentStatus: "",
                ),
                _buildOrderTab(
                  icon: Icons.inventory_2_outlined,
                  label: "Delivered",
                  bgColor: const Color(0xFFE0F2F1),
                  iconColor: const Color(0xFF00695C),
                  deliveryStatus: "delivered",
                  paymentStatus: "",
                ),
                _buildOrderTab(
                  icon: Icons.payments_outlined,
                  label: "Paid",
                  bgColor: const Color(0xFFE8EAF6),
                  iconColor: const Color(0xFF3949AB),
                  deliveryStatus: "",
                  paymentStatus: "paid",
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildOrderTab({
    required IconData icon,
    required String label,
    required Color bgColor,
    required Color iconColor,
    required String deliveryStatus,
    required String paymentStatus,
  }) {
    final bool isLoggedIn = is_logged_in.$;

    return GestureDetector(
      onTap: isLoggedIn
          ? () {
              Navigator.push(
                context,
                MaterialPageRoute(
                  builder: (context) => OrderList(
                    initialDeliveryStatus: deliveryStatus,
                    initialPaymentStatus: paymentStatus,
                  ),
                ),
              );
            }
          : () {
              showLoginWarning();
            },
      child: Container(
        width: 72.w,
        margin: EdgeInsets.symmetric(horizontal: 2.w),
        padding: EdgeInsets.symmetric(vertical: 8.h, horizontal: 2.w),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Container(
              width: 40.w,
              height: 40.w,
              decoration: BoxDecoration(
                color: isLoggedIn ? bgColor : Colors.grey.shade200,
                shape: BoxShape.circle,
              ),
              child: Icon(
                icon,
                color: isLoggedIn ? iconColor : MyTheme.medium_grey_50,
                size: 18.sp,
              ),
            ),
            SizedBox(height: 5.h),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 11.sp,
                color: isLoggedIn
                    ? MyTheme.dark_font_grey
                    : MyTheme.medium_grey_50,
                fontWeight: FontWeight.w500,
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget buildShoppingSection() {
    List<Widget> shoppingItems = [
      _buildShoppingCard(
        imagePath: "assets/products.png",
        label: LangText(context).local.top_selling_products_ucf,
        bgColor: const Color(0xFFFFF7EB),
        onTap: () {
          AIZRoute.push(context, TopSellingProducts());
        },
      ),
    ];

    if (whole_sale_addon_installed.$) {
      shoppingItems.add(
        _buildShoppingCard(
          imagePath: "assets/wholesale.png",
          label: 'Wholesale',
          bgColor: const Color(0xFFF0F8FF),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => WholesalesScreen()),
            );
          },
        ),
      );
    }
    if (classified_product_status.$) {
      shoppingItems.add(
        _buildShoppingCard(
          imagePath: "assets/classified_product.png",
          label: 'All Classified Ads',
          bgColor: const Color(0xFFF9F5FF),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => ClassifiedAds()),
            );
          },
        ),
      );
    }

    shoppingItems.add(
      _buildShoppingCard(
        imagePath: "assets/download.png",
        label: LangText(context).local.all_digital_products_ucf,
        bgColor: const Color(0xFFFBFFF5),
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => DigitalProducts()),
          );
        },
      ),
    );

    if (classified_product_status.$ && is_logged_in.$) {
      shoppingItems.add(
        _buildShoppingCard(
          imagePath: "assets/my_clissified.png",
          label: 'My Classified Ads',
          bgColor: const Color(0xFFFFF5FF),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => MyClassifiedAds()),
            );
          },
        ),
      );
    }
    if (vendor_system.$ && is_logged_in.$) {
      shoppingItems.add(
        _buildShoppingCard(
          imagePath: "assets/follow_seller.png",
          label: LangText(context).local.followed_sellers_ucf,
          bgColor: const Color(0xFFFFFFF5),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(builder: (context) => FollowedSellers()),
            );
          },
        ),
      );
    }

    if (auction_addon_installed.$) {
      shoppingItems.add(
        _buildShoppingCard(
          imagePath: "assets/auction.png",
          label: LangText(context).local.auction_ucf,
          bgColor: const Color(0xFFFFF0F0),
          onTap: () {
            OneContext().push(
              MaterialPageRoute(builder: (_) => AuctionProducts()),
            );
          },
        ),
      );
    }
    if (vendor_system.$) {
      shoppingItems.add(
        _buildShoppingCard(
          imagePath: "assets/shop.png",
          label: LangText(context).local.browse_all_sellers_ucf,
          bgColor: const Color(0xFFF1FFF0),
          onTap: () {
            Navigator.push(
              context,
              MaterialPageRoute(
                builder: (context) => Filter(selectedFilter: "sellers"),
              ),
            );
          },
        ),
      );
    }

    return Container(
      padding: EdgeInsets.fromLTRB(16.w, 10.h, 0, 12.h),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Text(
                "Shopping",
                style: TextStyle(
                  fontSize: 14.sp,
                  color: MyTheme.dark_font_grey,
                  fontWeight: FontWeight.bold,
                ),
              ),
              const Spacer(),
              Icon(
                Icons.arrow_forward_ios,
                size: 14.sp,
                color: MyTheme.medium_grey,
              ),
              SizedBox(width: 16.w),
            ],
          ),
          SizedBox(height: 8.h),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            child: Row(
              children: [
                ...shoppingItems,
                SizedBox(width: 40.w),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildShoppingCard({
    required String imagePath,
    required String label,
    required Color bgColor,
    required VoidCallback onTap,
  }) {
    // Use a fixed logical size that scales with screen
    final double cardSize = 90.w;

    return GestureDetector(
      onTap: onTap,
      child: Container(
        width: cardSize,
        height: cardSize,
        margin: EdgeInsets.only(right: 12.w),
        padding: EdgeInsets.all(8.w),
        decoration: BoxDecoration(
          color: bgColor,
          borderRadius: BorderRadius.circular(12.r),
        ),
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Image.asset(
              imagePath,
              height: 26.w,
              width: 26.w,
              color: MyTheme.accent_color,
            ),
            SizedBox(height: 8.h),
            Text(
              label,
              textAlign: TextAlign.center,
              maxLines: 2,
              overflow: TextOverflow.ellipsis,
              style: TextStyle(
                fontSize: 10.sp,
                color: MyTheme.dark_font_grey,
                fontWeight: FontWeight.w500,
                height: 1.2,
              ),
            ),
          ],
        ),
      ),
    );
  }

  SizedBox buildBottomVerticalCardListItem(
    String img,
    String label, {
    Function()? onPressed,
    bool isDisable = false,
  }) {
    return SizedBox(
      height: 40.h,
      child: TextButton(
        onPressed: onPressed,
        style: TextButton.styleFrom(
          splashFactory: NoSplash.splashFactory,
          alignment: Alignment.center,
          padding: EdgeInsets.zero,
        ),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.center,
          children: [
            Padding(
              padding: EdgeInsets.only(right: 24.w),
              child: Image.asset(
                img,
                height: 16.w,
                width: 16.w,
                color: isDisable ? MyTheme.grey_153 : MyTheme.dark_font_grey,
              ),
            ),
            Text(
              label,
              style: TextStyle(
                fontSize: 12.sp,
                color: isDisable ? MyTheme.grey_153 : MyTheme.dark_font_grey,
              ),
            ),
          ],
        ),
      ),
    );
  }

  InkWell buildHorizontalSettingItem(
    bool isLogin,
    String img,
    String text,
    Function() onTap,
  ) {
    return InkWell(
      onTap: onTap,
      child: Column(
        children: [
          Image.asset(
            img,
            height: 16.w,
            width: 16.w,
            color: isLogin ? MyTheme.white : MyTheme.blue_grey,
          ),
          SizedBox(height: 5.h),
          Text(
            text,
            textAlign: TextAlign.center,
            style: TextStyle(
              fontSize: 10.sp,
              color: isLogin ? MyTheme.white : MyTheme.blue_grey,
              fontWeight: FontWeight.w500,
            ),
          ),
        ],
      ),
    );
  }

  showLoginWarning() {
    return ToastComponent.showDialog(
      AppLocalizations.of(context)!.you_need_to_log_in,
    );
  }

  deleteWarningDialog() {
    return showDialog(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(
          LangText(context).local.delete_account_warning_title,
          style: TextStyle(fontSize: 15.sp, color: MyTheme.dark_font_grey),
        ),
        content: Text(
          LangText(context).local.delete_account_warning_description,
          style: TextStyle(fontSize: 13.sp, color: MyTheme.dark_font_grey),
        ),
        actions: [
          TextButton(
            onPressed: () {
              pop(context);
            },
            child: Text(LangText(context).local.no_ucf),
          ),
          TextButton(
            onPressed: () {
              pop(context);
              deleteAccountReq();
            },
            child: Text(LangText(context).local.yes_ucf),
          ),
        ],
      ),
    );
  }

  Widget buildSettingAndAddonsHorizontalMenu() {
    final List<Widget> children = [
      if (wallet_system_status.$)
        buildSettingAndAddonsHorizontalMenuItem(
          "assets/wallet.png",
          "My Wallet",
          () {
            Navigator.push(context, PageAnimation.fadeRoute(Wallet()));
          },
        ),
      buildSettingAndAddonsHorizontalMenuItem(
        "assets/heart.png",
        AppLocalizations.of(context)!.my_wishlist_ucf.replaceAll('My', ''),
        () {
          Navigator.push(context, PageAnimation.fadeRoute(Wishlist()));
        },
      ),
      if (conversation_system_status.$)
        buildSettingAndAddonsHorizontalMenuItem(
          "assets/messages.png",
          "Messages",
          is_logged_in.$
              ? () {
                  Navigator.push(
                    context,
                    PageAnimation.fadeRoute(MessengerList()),
                  ).then((value) {
                    fetchUnreadMessageCount();
                  });
                }
              : () => null,
          badgeCount: _unreadMessageCounter,
        ),
      if (club_point_addon_installed.$)
        buildSettingAndAddonsHorizontalMenuItem(
          "assets/points.png",
          "Club Point",
          is_logged_in.$
              ? () {
                  Navigator.push(context, PageAnimation.fadeRoute(Clubpoint()));
                }
              : () => null,
        ),
      if (refund_addon_installed.$)
        buildSettingAndAddonsHorizontalMenuItem(
          "assets/refund.png",
          "Refunds",
          is_logged_in.$
              ? () {
                  Navigator.push(
                    context,
                    PageAnimation.fadeRoute(RefundRequestList()),
                  );
                }
              : () => null,
        ),
      buildSettingAndAddonsHorizontalMenuItem(
        "assets/download.png",
        "Downloads",
        is_logged_in.$
            ? () {
                Navigator.push(
                  context,
                  PageAnimation.fadeRoute(PurchasedDigitalProducts()),
                );
              }
            : () => null,
      ),
      buildSettingAndAddonsHorizontalMenuItem(
        "assets/coupon.png",
        LangText(context).local.coupons_ucf,
        is_logged_in.$
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => Coupons()),
                );
              }
            : () => null,
      ),
      buildSettingAndAddonsHorizontalMenuItem(
        "assets/blog.png",
        'Blogs',
        is_logged_in.$
            ? () {
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (context) => BlogListScreen()),
                );
              }
            : () => null,
      ),
      if (auction_addon_installed.$)
        buildSettingAndAddonsHorizontalMenuItem(
          "assets/auction_bided.png",
          "Bidded",
          is_logged_in.$
              ? () {
                  OneContext().push(
                    MaterialPageRoute(builder: (_) => AuctionBiddedProducts()),
                  );
                }
              : () => null,
        ),
      if (auction_addon_installed.$)
        buildSettingAndAddonsHorizontalMenuItem(
          "assets/auction_history.png",
          "Bid History",
          is_logged_in.$
              ? () {
                  OneContext().push(
                    MaterialPageRoute(builder: (_) => AuctionPurchaseHistory()),
                  );
                }
              : () => null,
        ),
      buildSettingAndAddonsHorizontalMenuItem(
        "assets/upload.png",
        "Media",
        is_logged_in.$
            ? () async {
                String purpose =
                    "To upload files, the app needs access to your device's storage.";
                bool userAgreed = await _showPermissionDialog(context, purpose);
                if (!context.mounted) return;
                if (userAgreed) {
                  Navigator.push(
                    context,
                    PageAnimation.fadeRoute(UploadFile()),
                  );
                } else {
                  ToastComponent.showDialog(
                    "Permission is required to upload files.",
                  );
                }
              }
            : () => null,
      ),
    ];

    int halfLength = (children.length / 2).ceil();
    List<Widget> topRow = children.sublist(0, halfLength);
    List<Widget> bottomRow = children.sublist(halfLength);

    return Container(
      width: DeviceInfo(context).width,
      padding: EdgeInsets.only(top: 8.h),
      decoration: const BoxDecoration(color: Colors.white),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Padding(
            padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 2.h),
            child: Text(
              'More Features',
              style: TextStyle(
                fontSize: 14.sp,
                color: MyTheme.dark_font_grey,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
          SingleChildScrollView(
            scrollDirection: Axis.horizontal,
            physics: const BouncingScrollPhysics(),
            padding: EdgeInsets.only(
              left: 14.w,
              right: 16.w,
              top: 8.h,
              bottom: 14.h,
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Row(
                  children: topRow
                      .map(
                        (item) => Padding(
                          padding: EdgeInsets.only(right: 8.w),
                          child: item,
                        ),
                      )
                      .toList(),
                ),
                SizedBox(height: 12.h),
                Row(
                  children: bottomRow
                      .map(
                        (item) => Padding(
                          padding: EdgeInsets.only(right: 5.w),
                          child: item,
                        ),
                      )
                      .toList(),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Container buildSettingAndAddonsHorizontalMenuItem(
    String img,
    String text,
    Function() onTap, {
    int badgeCount = 0,
  }) {
    final bool showBadge = is_logged_in.$ && badgeCount > 0;
    final double itemWidth = 76.w;
    final double itemHeight = 68.w;

    return Container(
      width: itemWidth,
      height: itemHeight,
      decoration: BoxDecoration(borderRadius: BorderRadius.circular(16.r)),
      child: Material(
        color: Colors.white,
        borderRadius: BorderRadius.circular(16.r),
        child: InkWell(
          borderRadius: BorderRadius.circular(16.r),
          onTap: is_logged_in.$
              ? onTap
              : () {
                  showLoginWarning();
                },
          child: Padding(
            padding: EdgeInsets.symmetric(horizontal: 4.w),
            child: Column(
              mainAxisAlignment: MainAxisAlignment.center,
              children: [
                Stack(
                  clipBehavior: Clip.none,
                  children: [
                    Image.asset(
                      img,
                      width: 22.w,
                      height: 22.w,
                      color: is_logged_in.$
                          ? MyTheme.accent_color
                          : MyTheme.medium_grey_50,
                    ),
                    if (showBadge)
                      Positioned(
                        right: -8.w,
                        top: -8.w,
                        child: Container(
                          constraints: BoxConstraints(
                            minWidth: 16.w,
                            minHeight: 16.w,
                          ),
                          padding: EdgeInsets.symmetric(
                            horizontal: 4.w,
                            vertical: 2.h,
                          ),
                          decoration: BoxDecoration(
                            color: Colors.redAccent,
                            borderRadius: BorderRadius.circular(20.r),
                            border: Border.all(
                              color: Colors.white,
                              width: 1.5.w,
                            ),
                          ),
                          child: Text(
                            badgeCount > 99 ? '99+' : badgeCount.toString(),
                            textAlign: TextAlign.center,
                            style: TextStyle(
                              color: Colors.white,
                              fontSize: 8.sp,
                              fontWeight: FontWeight.bold,
                              height: 1,
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
                SizedBox(height: 10.h),
                Text(
                  text,
                  textAlign: TextAlign.center,
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                  style: TextStyle(
                    color: is_logged_in.$
                        ? Colors.grey.shade700
                        : MyTheme.medium_grey_50,
                    fontSize: 10.sp,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildCountersRow() {
    return Container(
      margin: EdgeInsets.only(top: 5.h, bottom: 0),
      decoration: BoxDecoration(
        color: Colors.white.withValues(alpha: 0.25),
        borderRadius: BorderRadius.circular(12.r),
      ),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceEvenly,
        children: [
          Expanded(
            child: buildCountersRowItem(_cartCounterString, "CART", () {}),
          ),
          Container(
            width: 1,
            height: 45.h,
            color: Colors.white.withOpacity(0.2),
          ),
          Expanded(
            child: buildCountersRowItem(_wishlistCounterString, "WISHLIST", () {
              Navigator.push(context, PageAnimation.fadeRoute(Wishlist()));
            }),
          ),
          Container(
            width: 1,
            height: 45.h,
            color: Colors.white.withOpacity(0.2),
          ),
          Expanded(
            child: buildCountersRowItem(_orderCounterString, "ORDERED", () {
              Navigator.push(
                context,
                PageAnimation.fadeRoute(
                  OrderList(
                    initialDeliveryStatus: '',
                    initialPaymentStatus: '',
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget buildCountersRowItem(
    String counter,
    String title,
    VoidCallback ontap,
  ) {
    final double endValue = double.tryParse(counter) ?? 0;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 14.h),
      child: GestureDetector(
        onTap: ontap,
        child: Column(
          mainAxisAlignment: MainAxisAlignment.center,
          children: [
            TweenAnimationBuilder<double>(
              key: ValueKey(counter),
              tween: Tween<double>(begin: 0, end: endValue),
              duration: const Duration(milliseconds: 600),
              curve: Curves.fastOutSlowIn,
              builder: (context, value, child) {
                return Text(
                  value.toInt().toString(),
                  style: TextStyle(
                    fontSize: 20.sp,
                    color: Colors.white,
                    fontWeight: FontWeight.bold,
                  ),
                );
              },
            ),
            SizedBox(height: 4.h),
            Text(
              title,
              style: TextStyle(
                fontSize: 10.sp,
                color: Colors.white.withOpacity(0.7),
                fontWeight: FontWeight.w600,
                letterSpacing: 0.5,
              ),
            ),
          ],
        ),
      ),
    );
  }

  /// Logout button
  Widget buildLogout() {
    if (!is_logged_in.$) return const SizedBox.shrink();

    return Container(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      decoration: const BoxDecoration(color: Colors.white),
      child: Container(
        width: double.infinity,
        margin: EdgeInsets.only(top: 15.h, bottom: 0.h),
        decoration: BoxDecoration(
          color: Colors.grey.shade200,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(color: Colors.grey.shade200),
        ),
        child: Material(
          color: Colors.transparent,
          child: InkWell(
            borderRadius: BorderRadius.circular(14.r),
            onTap: () async {
              bool? confirmLogout = await showDialog<bool>(
                context: context,
                builder: (context) {
                  return AlertDialog(
                    backgroundColor: Colors.white,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16.r),
                    ),
                    title: Text(
                      "Logout",
                      style: TextStyle(
                        fontWeight: FontWeight.bold,
                        fontSize: 18.sp,
                      ),
                    ),
                    content: Text(
                      "Are you sure you want to logout?",
                      style: TextStyle(fontSize: 13.sp),
                    ),
                    actions: [
                      TextButton(
                        onPressed: () => Navigator.pop(context, false),
                        child: Text(
                          "Cancel",
                          style: TextStyle(
                            color: Colors.grey.shade700,
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                      ElevatedButton(
                        style: ElevatedButton.styleFrom(
                          backgroundColor: Colors.redAccent,
                          elevation: 0,
                        ),
                        onPressed: () => Navigator.pop(context, true),
                        child: Text(
                          "OK",
                          style: TextStyle(
                            color: Colors.white,
                            fontSize: 13.sp,
                          ),
                        ),
                      ),
                    ],
                  );
                },
              );

              if (confirmLogout == true) {
                await AuthHelper().clearUserData();
                reset();
                if (context.mounted) context.go("/");
              }
            },
            child: Padding(
              padding: EdgeInsets.symmetric(horizontal: 10.w, vertical: 12.h),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.center,
                children: [
                  Icon(
                    Icons.logout_rounded,
                    color: Colors.redAccent,
                    size: 20.sp,
                  ),
                  SizedBox(width: 8.w),
                  Text(
                    "Logout",
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.redAccent,
                    ),
                  ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget buildAppbarSection() {
    return Container(
      alignment: Alignment.center,
      height: 70.h,
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Padding(
            padding: EdgeInsets.only(right: 14.w),
            child: Container(
              width: 52.w,
              height: 52.w,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(10.r),
              ),
              child: is_logged_in.$
                  ? ClipRRect(
                      borderRadius: BorderRadius.circular(10.r),
                      child: Image.network(
                        "${avatar_original.$}",
                        height: 52.w,
                        width: 52.w,
                        fit: BoxFit.cover,
                        loadingBuilder: (context, child, loadingProgress) {
                          if (loadingProgress == null) return child;
                          return Image.asset(
                            'assets/placeholder.png',
                            fit: BoxFit.cover,
                          );
                        },
                        errorBuilder: (context, error, stackTrace) {
                          return Image.asset(
                            'assets/profile_placeholder.png',
                            fit: BoxFit.cover,
                          );
                        },
                      ),
                    )
                  : Image.asset(
                      'assets/profile_placeholder.png',
                      fit: BoxFit.cover,
                    ),
            ),
          ),

          Expanded(child: buildUserInfo()),

          SizedBox(width: 8.w),

          if (!is_logged_in.$)
            GestureDetector(
              onTap: () {
                context.push("/users/login");
              },
              child: Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.15),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(Icons.login, size: 18.sp, color: Colors.white),
              ),
            ),

          if (is_logged_in.$) ...[
            GestureDetector(
              onTap: () {
                Navigator.push(
                  context,
                  PageAnimation.fadeRoute(NotificationList()),
                ).then((value) {
                  onPopped(value);
                });
              },
              child: badges.Badge(
                position: badges.BadgePosition.topEnd(top: -4, end: -4),
                badgeStyle: badges.BadgeStyle(
                  shape: badges.BadgeShape.circle,
                  badgeColor: Colors.redAccent,
                  padding: const EdgeInsets.all(5),
                ),
                badgeContent: Consumer<UnReadNotificationCounter>(
                  builder: (context, notification, child) {
                    return Text(
                      "${notification.unReadNotificationCounter}",
                      style: TextStyle(
                        fontSize: 6.sp,
                        color: Colors.white,
                        fontWeight: FontWeight.bold,
                      ),
                    );
                  },
                ),
                child: Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: Colors.white.withValues(alpha: 0.15),
                    borderRadius: BorderRadius.circular(12.r),
                  ),
                  child: Icon(
                    Icons.notifications_none_outlined,
                    color: Colors.white,
                    size: 20.sp,
                  ),
                ),
              ),
            ),

            SizedBox(width: 8.w),

            GestureDetector(
              onTap: () {
                Navigator.of(context).push(
                  MaterialPageRoute(builder: (context) => const Settings()),
                );
              },
              child: Container(
                padding: EdgeInsets.all(10.w),
                decoration: BoxDecoration(
                  color: Colors.white.withValues(alpha: 0.25),
                  borderRadius: BorderRadius.circular(12.r),
                ),
                child: Icon(Icons.settings, color: Colors.white, size: 20.sp),
              ),
            ),
          ],
        ],
      ),
    );
  }

  Widget buildUserInfo() {
    String nameVal = user_name.$ ?? "";
    String emailVal = user_email.$ ?? "";
    String phoneVal = user_phone.$ ?? "";
    String guestEmailVal = guestEmail.$ ?? "";

    bool hasUserInfo = is_logged_in.$ ||
        nameVal.isNotEmpty ||
        emailVal.isNotEmpty ||
        guestEmailVal.isNotEmpty;

    String displayName = nameVal.isNotEmpty
        ? nameVal
        : guestEmailVal.isNotEmpty
            ? "Guest User"
            : "";

    String displayEmail = emailVal.isNotEmpty
        ? emailVal
        : phoneVal.isNotEmpty
            ? phoneVal
            : guestEmailVal;

    return hasUserInfo
        ? Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Text(
                displayName.isNotEmpty ? displayName : "Guest User",
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: TextStyle(
                  fontSize: 14.sp,
                  color: MyTheme.white,
                  fontWeight: FontWeight.w600,
                ),
              ),
              if (displayEmail.isNotEmpty)
                Padding(
                  padding: EdgeInsets.only(top: 4.h),
                  child: Text(
                    displayEmail,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                    style: TextStyle(color: MyTheme.light_grey, fontSize: 12.sp),
                  ),
                ),
            ],
          )
        : Text(
            LangText(context).local.login_or_reg,
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
            style: TextStyle(
              fontSize: 14.sp,
              color: MyTheme.white,
              fontWeight: FontWeight.bold,
            ),
          );
  }

  loading() {
    showDialog(
      context: context,
      builder: (context) {
        loadingcontext = context;
        return AlertDialog(
          content: Row(
            children: [
              const CircularProgressIndicator(),
              SizedBox(width: 10.w),
              Text(
                AppLocalizations.of(context)!.please_wait_ucf,
                style: TextStyle(fontSize: 13.sp),
              ),
            ],
          ),
        );
      },
    );
  }
}
