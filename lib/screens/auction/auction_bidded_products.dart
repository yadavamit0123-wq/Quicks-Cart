

import 'package:active_ecommerce_cms_demo_app/repositories/auction_products_repository.dart';
import 'package:active_ecommerce_cms_demo_app/screens/checkout/cart.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';

import '../../custom/my_widget.dart';
import '../../custom/toast_component.dart';
import '../../custom/useful_elements.dart';
import '../../data_model/auction_bidded_products.dart';
import '../../helpers/main_helpers.dart';
import '../../helpers/shared_value_helper.dart';
import '../../helpers/shimmer_helper.dart';
import '../../my_theme.dart';
import '../../repositories/cart_repository.dart';

class AuctionBiddedProducts extends StatefulWidget {
  const AuctionBiddedProducts({super.key});

  @override
  State<AuctionBiddedProducts> createState() => _AuctionBiddedProductsState();
}

class _AuctionBiddedProductsState extends State<AuctionBiddedProducts> {
  final ScrollController _scrollController = ScrollController(
    initialScrollOffset: 0,
  );

  bool _isDataFetch = false;
  int _page = 1;
  bool _showMoreProductLoadingContainer = false;
  List<AuctionBiddedProduct> _biddedList = [];

  resetAll() {
    cleanAll();
    fetchAll();
  }

  cleanAll() {
    _isDataFetch = false;
    _showMoreProductLoadingContainer = false;
    _biddedList = [];
    _page = 1;

    setState(() {});
  }

  getBiddedList() async {
    var biddedResponse =
    await AuctionProductsRepository().getAuctionBiddedProducts(page: _page);

    if (!mounted) return;

    if (biddedResponse.data!.isEmpty) {
      ToastComponent.showDialog(
        AppLocalizations.of(context)!.no_more_products_ucf,
      );
    }

    _biddedList.addAll(biddedResponse.data!);
    _showMoreProductLoadingContainer = false;
    _isDataFetch = true;
    setState(() {});
  }

  scrollControllerPosition() {
    _scrollController.addListener(() {
      if (_scrollController.position.pixels ==
          _scrollController.position.maxScrollExtent) {
        _showMoreProductLoadingContainer = true;
        setState(() {
          _page++;
        });
        getBiddedList();
      }
    });
  }

  fetchAll() {
    getBiddedList();
    setState(() {});
  }

  addToCart(id) async {
    var cartAddResponse = await CartRepository().getCartAddResponse(
      id,
      "",
      user_id.$,
      1,
    );

    if (!mounted) return;

    if (cartAddResponse.result == false) {
      ToastComponent.showDialog(cartAddResponse.message);
      return;
    } else {
      resetAll();
      fetchAll();
      Navigator.push(
        context,
        MaterialPageRoute(
          builder: (context) {
            return Cart(hasBottomnav: false);
          },
        ),
      ).then((value) {
        resetAll();
      });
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
      textDirection:
      app_language_rtl.$! ? TextDirection.rtl : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: MyTheme.bgColour,
        appBar: buildAppBar(context),
        body: RefreshIndicator(
          triggerMode: RefreshIndicatorTriggerMode.anywhere,
          backgroundColor: Colors.white,
          color: MyTheme.accent_color,
          onRefresh: () async {
            resetAll();
          },
          child: SingleChildScrollView(
            physics: const AlwaysScrollableScrollPhysics(),
            controller: _scrollController,
            child: Column(
              children: [

                _isDataFetch
                    ? productsContainer()
                    : ShimmerHelper().buildListShimmer(
                  itemCount: 20,
                  itemHeight: 80.0.h,
                ),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget productsContainer() {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 15.w),
      child: ListView.builder(
        physics: const NeverScrollableScrollPhysics(),
        itemCount: _biddedList.length + 1,
        shrinkWrap: true,
        itemBuilder: (context, index) {
          if (index == _biddedList.length) {
            return moreProductLoading();
          }

          return auctionProductItem(
            index: index,
            productId: _biddedList[index].id,
            name: _biddedList[index].name,
            imageUrl: _biddedList[index].thumbnailImage,
            myBid: _biddedList[index].myBid,
            highestBid: _biddedList[index].highestBid,
            endDate: _biddedList[index].auctionEndDate,
            action: _biddedList[index].action,
            isBuyable: _biddedList[index].isBuyable,
          );
        },
      ),
    );
  }

  Widget auctionProductItem({
    int? index,
    int? productId,
    String? name,
    String? imageUrl,
    String? myBid,
    String? highestBid,
    String? endDate,
    String? action,
    bool? isBuyable,
  }) {
    return Column(
      children: [
        Padding(
          padding:.only(bottom: 4,top: 15),
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.center,
            children: [
              MyWidget.imageWithPlaceholder(
                width: 88.w,
                height: 88.w,
                fit: BoxFit.cover,
                url: imageUrl!,
                radius: BorderRadius.circular(6.r),
              ),
              SizedBox(width: 12.w),
              Expanded(
                child: Column(
                  mainAxisSize: MainAxisSize.min,
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      name!,
                      style: TextStyle(
                        fontSize: 12.sp,
                        color: MyTheme.dark_font_grey,
                        fontWeight: FontWeight.w600,
                      ),
                      maxLines: 1,
                      overflow: TextOverflow.ellipsis,
                    ),
                    SizedBox(height: 5.h),
                    _infoRow(
                      title: AppLocalizations.of(context)!.auction_my_bid_ucf,
                      value: convertPrice(myBid!),
                    ),
                    SizedBox(height: 4.h),
                    _infoRow(
                      title:
                      AppLocalizations.of(context)!.auction_highest_bid_ucf,
                      value: convertPrice(highestBid!),
                    ),
                    SizedBox(height: 4.h),
                    _infoRow(
                      title: AppLocalizations.of(context)!.auction_end_date_ucf,
                      value: endDate!,
                    ),
                    SizedBox(height: 2.h),
                    Align(
                      alignment: AlignmentDirectional.centerEnd,
                      child: TextButton(
                        style: TextButton.styleFrom(
                          foregroundColor: MyTheme.noColor,
                          backgroundColor:
                          isBuyable! ? MyTheme.accent_color : MyTheme.noColor,
                          shape: RoundedRectangleBorder(
                            borderRadius: BorderRadius.circular(6.r),
                          ),
                          disabledForegroundColor: MyTheme.accent_color,
                          padding: EdgeInsets.symmetric(
                            horizontal: 11.w,
                            vertical: 4.h,
                          ),
                          minimumSize: Size(0, 24.h),
                          tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                        ),
                        child: Text(
                          action!,
                          style: TextStyle(
                            fontSize: 11.sp,
                            color: isBuyable
                                ? MyTheme.white
                                : MyTheme.accent_color,
                          ),
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                        ),
                        onPressed: () {
                          if (isBuyable) {
                            addToCart(productId);
                          }
                        },
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
        ),
        if (index != _biddedList.length - 1)
          Divider(
            height: 1.h,
            thickness: 1.h,
            color: MyTheme.mainColor,
          ),
      ],
    );
  }

  Widget _infoRow({
    required String title,
    required String value,
  }) {
    return Row(
      children: [
        Expanded(
          child: Text(
            title,
            style: TextStyle(
              fontSize: 11.sp,
              color: MyTheme.font_grey,
              fontWeight: FontWeight.w400,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        SizedBox(width: 8.w),
        Flexible(
          child: Text(
            value,
            textAlign: TextAlign.end,
            style: TextStyle(
              fontSize: 11.sp,
              color: MyTheme.grey_153,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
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

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: Colors.white,
      centerTitle: false,
      leading: UsefulElements.backButton(context),
      title: Text(
        AppLocalizations.of(context)!.all_bidded_products,
        style: TextStyle(
          fontSize: 14.sp,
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
}