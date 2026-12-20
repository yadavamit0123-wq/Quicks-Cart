import 'package:active_ecommerce_cms_demo_app/custom/common_functions.dart';
import 'package:active_ecommerce_cms_demo_app/custom/device_info.dart';
import 'package:active_ecommerce_cms_demo_app/custom/lang_text.dart';
import 'package:active_ecommerce_cms_demo_app/custom/toast_component.dart';
import 'package:active_ecommerce_cms_demo_app/custom/useful_elements.dart';
import 'package:active_ecommerce_cms_demo_app/data_model/classified_ads_response.dart';
import 'package:active_ecommerce_cms_demo_app/data_model/user_info_response.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shimmer_helper.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/profile_repository.dart';
import 'package:active_ecommerce_cms_demo_app/screens/classified_ads/classified_product_details.dart';
import 'package:active_ecommerce_cms_demo_app/screens/package/packages.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

import '../../repositories/classified_product_repository.dart';
import 'classified_product_add.dart';
import 'classified_product_edit.dart';

class MyClassifiedAds extends StatefulWidget {
  final bool fromBottomBar;

  const MyClassifiedAds({super.key, this.fromBottomBar = false});

  @override
  State<MyClassifiedAds> createState() => _MyClassifiedAdsState();
}

class _MyClassifiedAdsState extends State<MyClassifiedAds> {
  bool _isProductInit = false;
  bool _showMoreProductLoadingContainer = false;

  List<ClassifiedAdsMiniData> _productList = [];
  UserInformation? _userInfo;

  String _remainingProduct = "40";
  String? _currentPackageName = "...";
  late BuildContext? loadingContext;
  late BuildContext switchContext;
  BuildContext? featuredSwitchContext;

  final ScrollController _scrollController = ScrollController(
    initialScrollOffset: 0,
  );

  int _page = 1;

  getProductList() async {
    var productResponse = await ClassifiedProductRepository()
        .getOwnClassifiedProducts(page: _page);

    if (!mounted) return;

    if (productResponse.data!.isEmpty) {
      ToastComponent.showDialog(LangText(context).local.no_more_products_ucf);
    }

    _productList.addAll(productResponse.data!);
    _showMoreProductLoadingContainer = false;
    _isProductInit = true;
    setState(() {});
  }

  getUserInfo() async {
    var userInfoRes = await ProfileRepository().getUserInfoResponse();

    if (!mounted) return;

    if (userInfoRes.data.isNotEmpty) {
      _userInfo = userInfoRes.data.first;
      _remainingProduct = _userInfo!.remainingUploads.toString();
      _currentPackageName = _userInfo!.packageName;
    }

    setState(() {});
  }

  deleteProduct(int? id) async {
    loading();
    var response = await ClassifiedProductRepository()
        .getDeleteClassifiedProductResponse(id);

    if (!mounted) return;

    Navigator.pop(loadingContext!);

    if (response.result) {
      resetAll();
    }

    ToastComponent.showDialog(response.message, duration: 3);
  }

  productStatusChange(int? index, bool value, setState, id) async {
    loading();
    var response = await ClassifiedProductRepository()
        .getStatusChangeClassifiedProductResponse(id, value ? 1 : 0);

    if (!mounted) return;

    Navigator.pop(loadingContext!);

    if (response.result) {
      _productList[index!].status = value;
      resetAll();
    }

    Navigator.pop(switchContext);
    ToastComponent.showDialog(response.message, duration: 3);
  }

  scrollControllerPosition() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _showMoreProductLoadingContainer = true;
        setState(() {
          _page++;
        });
        getProductList();
      }
    });
  }

  cleanAll() {
    _isProductInit = false;
    _showMoreProductLoadingContainer = false;
    _productList = [];
    _page = 1;
    _remainingProduct = "....";
    _currentPackageName = "...";
    setState(() {});
  }

  fetchAll() {
    getProductList();
    getUserInfo();
  }

  resetAll() {
    cleanAll();
    fetchAll();
  }

  _tabOption(int index, productId, listIndex) async {
    switch (index) {
      case 0:
        showChangeStatusDialog(listIndex, productId);
        break;
      case 1:
        showDeleteWarningDialog(productId);
        break;
      case 2:
        bool? result = await Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ClassifiedProductEdit(productId: productId),
          ),
        );

        if (result == true) {
          resetAll();
        }
        break;
      default:
        break;
    }
  }

  void dismissLoading() {
    if (loadingContext != null) {
      Navigator.of(loadingContext!).pop();
      loadingContext = null;
    }
  }

  @override
  void initState() {
    scrollControllerPosition();
    fetchAll();
    super.initState();
  }

  @override
  void dispose() {
    _scrollController.dispose();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: app_language_rtl.$!
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Scaffold(
        appBar: AppBar(
          scrolledUnderElevation: 0.0,
          elevation: 0,
          title: Text(
            LangText(context).local.my_products_ucf,
            style: TextStyle(
              fontSize: 16.sp,
              fontWeight: FontWeight.bold,
              color: MyTheme.dark_font_grey,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          backgroundColor: MyTheme.bgColour,
          leading: UsefulElements.backButton(context),
        ),
        backgroundColor: MyTheme.bgColour,
        body: buildBody(context),
      ),
    );
  }

  Widget buildBody(BuildContext context) {
    return RefreshIndicator(
      color: MyTheme.accent_color,
      backgroundColor: MyTheme.bgColour,
      triggerMode: RefreshIndicatorTriggerMode.anywhere,
      onRefresh: () async {
        resetAll();
      },
      child: SingleChildScrollView(
        physics: const AlwaysScrollableScrollPhysics(),
        controller: _scrollController,
        child: Column(
          children: [
            SizedBox(height: 4.h),
            buildTop2BoxContainer(context),
            SizedBox(height: 10.h),
            Visibility(
              visible: classified_product_status.$,
              child: buildPackageUpgradeContainer(context),
            ),
            SizedBox(height: 10.h),
            _isProductInit
                ? productsContainer()
                : ShimmerHelper().buildListShimmer(
                    itemCount: 20,
                    itemHeight: 60.0.h,
                  ),
          ],
        ),
      ),
    );
  }

  Widget buildPackageUpgradeContainer(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 20.w),
      child: InkWell(
        onTap: () {
          Navigator.push(
            context,
            MaterialPageRoute(builder: (context) => UpdatePackage()),
          ).then((value) {
            resetAll();
          });
        },
        child: Container(
          padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
          width: double.infinity,
          constraints: BoxConstraints(minHeight: 42.h),
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6.r),
            border: Border.all(color: MyTheme.accent_color, width: 1.w),
            color: const Color(0xffFBEAE6),
          ),
          child: Row(
            children: [
              Image.asset("assets/package.png", height: 20.r, width: 20.r),
              SizedBox(width: 5.w),
              Flexible(
                child: Text(
                  LangText(context).local.current_package_ucf,
                  style: TextStyle(fontSize: 10.sp, color: MyTheme.grey_153),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 8.w),
              Flexible(
                child: Text(
                  _currentPackageName ?? "...",
                  style: TextStyle(
                    fontSize: 10.sp,
                    color: MyTheme.accent_color,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
              SizedBox(width: 8.w),
              Text(
                LangText(context).local.upgrade_package_ucf,
                style: TextStyle(
                  fontSize: 11.sp,
                  color: MyTheme.accent_color,
                  fontWeight: FontWeight.bold,
                ),
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
              ),
              SizedBox(width: 6.w),
              Image.asset(
                "assets/next_arrow.png",
                color: MyTheme.accent_color,
                height: 9.r,
                width: 7.r,
              ),
            ],
          ),
        ),
      ),
    );
  }

  Container buildTop2BoxContainer(BuildContext context) {
    return Container(
      margin: EdgeInsets.symmetric(horizontal: 18.w),
      child: Row(
        children: [
          Expanded(
            child: Container(
              padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(6.r),
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: 0.08),
                    spreadRadius: 0.5.r,
                    blurRadius: 20.r,
                    offset: Offset(0, 10.h),
                  ),
                ],
                color: MyTheme.accent_color,
              ),
              constraints: BoxConstraints(minHeight: 75.h),
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.center,
                children: [
                  Text(
                    LangText(context).local.remaining_uploads,
                    style: CommonFunctions.dashboardBoxText(
                      context,
                    ).copyWith(fontSize: 11.sp),
                    textAlign: TextAlign.center,
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                  SizedBox(height: 4.h),
                  Text(
                    _remainingProduct,
                    style: CommonFunctions.dashboardBoxNumber(
                      context,
                    ).copyWith(fontSize: 18.sp),
                    maxLines: 1,
                    overflow: TextOverflow.ellipsis,
                  ),
                ],
              ),
            ),
          ),
          SizedBox(width: 10.w),
          Expanded(
            child: InkWell(
              onTap: () {
                final remaining = int.tryParse(_remainingProduct) ?? 0;

                if (remaining == 0) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(builder: (context) => UpdatePackage()),
                  ).then((value) {
                    resetAll();
                  });

                  ToastComponent.showDialog(
                    LangText(context).local.classified_product_limit_expired,
                  );
                } else {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) => ClassifiedProductAdd(),
                    ),
                  ).then((value) => resetAll());
                }
              },
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 8.w, vertical: 12.h),
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(6.r),
                  boxShadow: [
                    BoxShadow(
                      color: Colors.black.withValues(alpha: 0.08),
                      spreadRadius: 0.5.r,
                      blurRadius: 20.r,
                      offset: Offset(0, 10.h),
                    ),
                  ],
                  color: const Color(0xffFEF0D7),
                  border: Border.all(
                    color: const Color(0xffFFA800),
                    width: 1.w,
                  ),
                ),
                constraints: BoxConstraints(minHeight: 75.h),
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Text(
                      LangText(context).local.add_new_products_ucf,
                      style: CommonFunctions.dashboardBoxText(context).copyWith(
                        color: MyTheme.accent_color,
                        fontSize: 12.sp,
                        fontWeight: FontWeight.bold,
                      ),
                      textAlign: TextAlign.center,
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 7.h),
                    Image.asset(
                      "assets/add.png",
                      color: MyTheme.accent_color,
                      height: 18.r,
                      width: 18.r,
                    ),
                  ],
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget productsContainer() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 16.w),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            LangText(context).local.all_products_ucf,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: MyTheme.accent_color,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
          SizedBox(height: 10.h),
          if (_productList.isEmpty)
            Padding(
              padding: EdgeInsets.only(top: 40.h),
              child: Center(
                child: Text(
                  LangText(context).local.no_data_is_available,
                  style: TextStyle(fontSize: 13.sp, color: MyTheme.font_grey),
                ),
              ),
            )
          else
            ListView.separated(
              separatorBuilder: (context, index) =>
                  Divider(color: MyTheme.mainColor),
              physics: const NeverScrollableScrollPhysics(),
              itemCount: _productList.length + 1,
              shrinkWrap: true,
              itemBuilder: (context, index) {
                if (index == _productList.length) {
                  return moreProductLoading();
                }

                return productItem(
                  index: index,
                  productId: _productList[index].id,
                  imageUrl: _productList[index].thumbnailImage,
                  slug: _productList[index].slug,
                  productTitle: _productList[index].name!,
                  productPrice: _productList[index].unitPrice,
                  condition: _productList[index].condition.toString(),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget productItem({
    int? index,
    productId,
    String? slug,
    String? imageUrl,
    required String productTitle,
    String? productPrice,
    String? condition,
  }) {
    return GestureDetector(
      onTap: () {
        Navigator.push(
          context,
          MaterialPageRoute(
            builder: (context) => ClassifiedAdsDetails(slug: slug ?? ''),
          ),
        );
      },
      child: Container(
        constraints: BoxConstraints(minHeight: 82.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(6.r),
        ),
        clipBehavior: Clip.antiAlias,
        child: Stack(
          children: [
            Row(
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                UsefulElements.roundImageWithPlaceholder(
                  width: 88.w,
                  height: 82.h,
                  fit: BoxFit.cover,
                  url: imageUrl,
                  borderRadius: BorderRadius.only(
                    topLeft: Radius.circular(5.r),
                    bottomLeft: Radius.circular(5.r),
                  ),
                ),
                SizedBox(width: 8.w),
                Expanded(
                  child: Padding(
                    padding: EdgeInsetsDirectional.only(
                      top: 12.h,
                      bottom: 12.h,
                      end: 4.w,
                    ),
                    child: Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(
                          child: Padding(
                            padding: EdgeInsets.only(top: 18.h),
                            child: Text(
                              productTitle,
                              textAlign: TextAlign.start,
                              maxLines: 2,
                              overflow: TextOverflow.ellipsis,
                              style: TextStyle(
                                color: const Color(0xff3E4447),
                                fontSize: 13.sp,
                                fontWeight: FontWeight.normal,
                                height: 1.25,
                              ),
                            ),
                          ),
                        ),
                        showOptions(listIndex: index, productId: productId),
                      ],
                    ),
                  ),
                ),
              ],
            ),
            if ((condition ?? "").isNotEmpty)
              PositionedDirectional(
                top: 0,
                start: 0,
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
                      topLeft: Radius.circular(6.r),
                      bottomRight: Radius.circular(6.r),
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
                    condition ?? "",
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

  showDeleteWarningDialog(id) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: Colors.white,
        shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(8.r)),
        title: Text(
          LangText(context).local.do_you_want_to_delete_it,
          style: TextStyle(
            fontWeight: FontWeight.bold,
            fontSize: 18.sp,
            color: Colors.red,
          ),
        ),
        content: Text(
          'Are you sure you want to delete this product?',
          style: TextStyle(fontWeight: FontWeight.w400, fontSize: 14.sp),
        ),
        actions: [
          TextButton(
            child: Text(
              LangText(context).local.cancel_ucf,
              style: TextStyle(fontSize: 13.sp),
            ),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          TextButton(
            onPressed: () {
              Navigator.pop(context);
              deleteProduct(id);
            },
            child: Text(
              LangText(context).local.yes_ucf,
              style: TextStyle(fontSize: 13.sp),
            ),
          ),
        ],
      ),
    );
  }

  Widget showOptions({listIndex, productId}) {
    return SizedBox(
      width: 36.w,
      child: PopupMenuButton<MenuOptions>(
        color: Colors.white,
        offset: Offset(-12.w, 0),
        child: Container(
          width: 36.w,
          padding: EdgeInsets.symmetric(horizontal: 14.w),
          alignment: Alignment.topRight,
          child: Image.asset(
            "assets/more.png",
            width: 3.r,
            height: 15.r,
            fit: BoxFit.contain,
            color: MyTheme.grey_153,
          ),
        ),
        onSelected: (MenuOptions result) {
          _tabOption(result.index, productId, listIndex);
        },
        itemBuilder: (BuildContext context) => <PopupMenuEntry<MenuOptions>>[
          PopupMenuItem<MenuOptions>(
            value: MenuOptions.Edit,
            child: Text(
              LangText(context).local.edit_ucf,
              style: TextStyle(fontSize: 13.sp),
            ),
          ),
          PopupMenuItem<MenuOptions>(
            value: MenuOptions.Status,
            child: Text(
              LangText(context).local.status_ucf,
              style: TextStyle(fontSize: 13.sp),
            ),
          ),
          PopupMenuItem<MenuOptions>(
            value: MenuOptions.Delete,
            child: Text(
              LangText(context).local.delete_ucf,
              style: TextStyle(fontSize: 13.sp),
            ),
          ),
        ],
      ),
    );
  }

  void showChangeStatusDialog(int? index, id) {
    showDialog(
      context: context,
      builder: (context) {
        switchContext = context;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              backgroundColor: Colors.white,
              shape: RoundedRectangleBorder(
                borderRadius: BorderRadius.circular(6.r),
              ),
              content: SizedBox(
                width: DeviceInfo(context).width,
                child: Row(
                  mainAxisAlignment: MainAxisAlignment.spaceBetween,
                  crossAxisAlignment: CrossAxisAlignment.center,
                  children: [
                    Expanded(
                      child: Text(
                        _productList[index!].status!
                            ? LangText(context).local.published_ucf
                            : LangText(context).local.unpublished_ucf,
                        style: TextStyle(
                          fontSize: 13.sp,
                          fontWeight: FontWeight.w500,
                          color: Colors.black,
                        ),
                        maxLines: 1,
                        overflow: TextOverflow.ellipsis,
                      ),
                    ),
                    Transform.scale(
                      scale: 0.8,
                      child: Switch(
                        value: _productList[index].status!,
                        activeThumbColor: Colors.green,
                        activeTrackColor: const Color(0xffE9E9F0),
                        inactiveThumbColor: MyTheme.grey_153,
                        onChanged: (value) {
                          productStatusChange(index, value, setState, id);
                        },
                      ),
                    ),
                  ],
                ),
              ),
            );
          },
        );
      },
    );
  }

  void showFeaturedUnFeaturedDialog(int index, id) {
    showDialog(
      context: context,
      builder: (context) {
        featuredSwitchContext = context;
        return StatefulBuilder(
          builder: (context, setState) {
            return AlertDialog(
              content: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Expanded(
                    child: Text(
                      _productList[index].published!
                          ? LangText(context).local.published_ucf
                          : LangText(context).local.unpublished_ucf,
                      style: TextStyle(
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w500,
                        color: Colors.black,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                  ),
                  Switch(
                    value: _productList[index].published!,
                    activeThumbColor: Colors.green,
                    inactiveThumbColor: MyTheme.grey_153,
                    onChanged: (value) {},
                  ),
                ],
              ),
            );
          },
        );
      },
    );
  }

  loading() {
    showDialog(
      context: context,
      builder: (context) {
        loadingContext = context;
        return AlertDialog(
          content: Row(
            children: [
              SizedBox(
                height: 22.r,
                width: 22.r,
                child: const CircularProgressIndicator(),
              ),
              SizedBox(width: 10.w),
              Expanded(
                child: Text(
                  LangText(context).local.loading_ucf,
                  style: TextStyle(fontSize: 13.sp),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
              ),
            ],
          ),
        );
      },
    );
  }

  Widget moreProductLoading() {
    return _showMoreProductLoadingContainer
        ? Container(
            alignment: Alignment.center,
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: SizedBox(
              height: 40.r,
              width: 40.r,
              child: const CircularProgressIndicator(),
            ),
          )
        : SizedBox(height: 5.h, width: 5.w);
  }
}

enum MenuOptions { Status, Delete, Edit }
