import 'package:active_ecommerce_cms_demo_app/custom/aiz_image.dart';
import 'package:active_ecommerce_cms_demo_app/custom/box_decorations.dart';
import 'package:active_ecommerce_cms_demo_app/custom/device_info.dart';
import 'package:active_ecommerce_cms_demo_app/custom/lang_text.dart';
import 'package:active_ecommerce_cms_demo_app/custom/toast_component.dart';
import 'package:active_ecommerce_cms_demo_app/custom/useful_elements.dart';
import 'package:active_ecommerce_cms_demo_app/data_model/flash_deal_response.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/main_helpers.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shimmer_helper.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/flash_deal_repository.dart';
import 'package:active_ecommerce_cms_demo_app/screens/flash_deal/flash_deal_products.dart';
import 'package:flutter/material.dart';
import 'package:flutter_countdown_timer/index.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class FlashDealList extends StatefulWidget {
  const FlashDealList({super.key});

  @override
  State<FlashDealList> createState() => _FlashDealListState();
}

class _FlashDealListState extends State<FlashDealList> {
  final List<CountdownTimerController> _timerControllerList = [];

  DateTime convertTimeStampToDateTime(int timeStamp) {
    var dateToTimeStamp = DateTime.fromMillisecondsSinceEpoch(timeStamp * 1000);
    return dateToTimeStamp;
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: app_language_rtl.$!
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Scaffold(
        appBar: buildAppBar(context),
        backgroundColor: MyTheme.bgColour,
        body: buildFlashDealList(context),
      ),
    );
  }

  Widget buildFlashDealList(context) {
    return FutureBuilder<FlashDealResponse>(
      future: FlashDealRepository().getFlashDeals(),
      builder: (context, AsyncSnapshot<FlashDealResponse> snapshot) {
        if (snapshot.connectionState == ConnectionState.done) {
          if (snapshot.hasError) {
            return Center(
              child: Text(AppLocalizations.of(context)!.network_error),
            );
          } else if (snapshot.data == null) {
            return Center(
              child: Text(AppLocalizations.of(context)!.no_data_is_available),
            );
          } else if (snapshot.hasData) {
            FlashDealResponse flashDealResponse = snapshot.data!;
            return SingleChildScrollView(
              child: ListView.separated(
                separatorBuilder: (context, index) {
                  return SizedBox(height: 20.h);
                },
                itemCount: flashDealResponse.flashDeals!.length,
                scrollDirection: Axis.vertical,
                physics: NeverScrollableScrollPhysics(),
                shrinkWrap: true,
                itemBuilder: (context, index) {
                  return buildFlashDealListItem(flashDealResponse, index);
                },
              ),
            );
          }
        }
        return buildShimmer();
      },
    );
  }

  CustomScrollView buildShimmer() {
    return CustomScrollView(
      slivers: [
        SliverToBoxAdapter(
          child: ListView.separated(
            separatorBuilder: (context, index) {
              return SizedBox(height: 20.h);
            },
            itemCount: 20,
            scrollDirection: Axis.vertical,
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemBuilder: (context, index) {
              return buildFlashDealListItemShimmer();
            },
          ),
        ),
      ],
    );
  }

  String timeText(String txt, {defaultLength = 3}) {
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

  buildFlashDealListItem(FlashDealResponse flashDealResponse, index) {
    DateTime end = convertTimeStampToDateTime(
      flashDealResponse.flashDeals![index].date!,
    );
    DateTime now = DateTime.now();
    int diff = end.difference(now).inMilliseconds;
    int endTime = diff + now.millisecondsSinceEpoch;

    void onEnd() {}

    CountdownTimerController timeController = CountdownTimerController(
      endTime: endTime,
      onEnd: onEnd,
    );
    _timerControllerList.add(timeController);

    return SizedBox(
      height: 340.h,
      child: CountdownTimer(
        controller: _timerControllerList[index],
        widgetBuilder: (_, CurrentRemainingTime? time) {
          return GestureDetector(
            onTap: () {
              if (time == null) {
                ToastComponent.showDialog(
                  AppLocalizations.of(context)!.flash_deal_has_ended,
                );
              } else {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) {
                      return FlashDealProducts(
                        slug: flashDealResponse.flashDeals![index].slug,
                      );
                    },
                  ),
                );
              }
            },
            child: Stack(
              children: [
                buildFlashDealBanner(flashDealResponse, index),
                Positioned(
                  bottom: 0,
                  left: 0,
                  right: 0,
                  child: Container(
                    width: DeviceInfo(context).width,
                    height: 200.h,
                    margin: EdgeInsets.symmetric(horizontal: 20.w),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(6.r),
                      boxShadow: [
                        BoxShadow(
                          color: Colors.black.withValues(alpha: 0.16),
                          blurRadius: 20.r,
                          offset: Offset(0, 10),
                        ),
                      ],
                    ),
                    child: Column(
                      children: [
                        Center(
                          child: time == null
                              ? Text(
                                  AppLocalizations.of(context)!.ended_ucf,
                                  style: TextStyle(
                                    color: MyTheme.accent_color,
                                    fontSize: 16.sp,
                                    fontWeight: FontWeight.w600,
                                  ),
                                )
                              : buildTimerRow(time),
                        ),
                        Expanded(
                          child: SingleChildScrollView(
                            scrollDirection: Axis.horizontal,
                            physics: const BouncingScrollPhysics(),
                            child: Container(
                              padding: EdgeInsets.only(
                                top: 0,
                                left: 2.w,
                                bottom: 12.h,
                              ),
                              width: 460.w,
                              child: Wrap(
                                runSpacing: 10.h,
                                crossAxisAlignment: WrapCrossAlignment.center,
                                runAlignment: WrapAlignment.spaceBetween,
                                alignment: WrapAlignment.start,
                                children: List.generate(
                                  flashDealResponse.flashDeals![index].products!.products!.length,
                                      (productIndex) {
                                    return buildFlashDealsProductItem(
                                      flashDealResponse,
                                      index,
                                      productIndex,
                                    );
                                  },
                                ),
                              ),
                            ),
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ],
            ),
          );
        },
      ),
    );
  }

  buildFlashDealListItemShimmer() {
    return SizedBox(
      height: 340.h,
      child: Stack(
        children: [
          buildFlashDealBannerShimmer(),
          Positioned(
            bottom: 0,
            left: 0,
            right: 0,
            child: Container(
              width: DeviceInfo(context).width,
              height: 196.h,
              margin: EdgeInsets.symmetric(horizontal: 18.w),
              decoration: BoxDecorations.buildBoxDecoration_1(),
              child: Column(
                children: [
                  Container(child: buildTimerRowRowShimmer()),
                  SingleChildScrollView(
                    scrollDirection: Axis.horizontal,
                    physics: BouncingScrollPhysics(),
                    child: Container(
                      padding: EdgeInsets.only(top: 0, left: 2.w, bottom: 16.h),
                      width: 460.w,
                      child: Wrap(
                        runSpacing: 10,
                        crossAxisAlignment: WrapCrossAlignment.center,
                        runAlignment: WrapAlignment.spaceBetween,
                        alignment: WrapAlignment.start,

                        children: List.generate(6, (productIndex) {
                          return buildFlashDealsProductItemShimmer();
                        }),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFlashDealsProductItem(
    flashDealResponse,
    flashDealIndex,
    productIndex,
  ) {
    return Container(
      margin: EdgeInsets.only(left: 10.w),
      height: 50.h,
      width: 136.w,
      decoration: BoxDecoration(
        color: Color(0xffF6F7F8),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          SizedBox(width: 2.w),
          ClipRRect(
            borderRadius: BorderRadius.circular(4.r),
            child: SizedBox(
              height: 46.h,
              width: 44.w,
              child: AIZImage.radiusImage(
                flashDealResponse
                    .flashDeals[flashDealIndex]
                    .products
                    .products[productIndex]
                    .image,
                5.r,
              ),
            ),
          ),
          Padding(
            padding:  EdgeInsets.only(left: 10.w),
            child: Text(
              convertPrice(
                flashDealResponse
                    .flashDeals[flashDealIndex]
                    .products
                    .products[productIndex]
                    .price,
              ),
              style: TextStyle(
                fontSize: 13,
                color: MyTheme.accent_color,
                fontWeight: FontWeight.bold,
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildFlashDealsProductItemShimmer() {
    return Container(
      margin: EdgeInsets.only(left: 10.w),
      height: 50.h,
      width: 136.w,
      decoration: BoxDecoration(
        color: Color(0xffF6F7F8),
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        mainAxisAlignment: MainAxisAlignment.start,
        children: [
          Container(
            decoration: BoxDecoration(
              borderRadius: BorderRadius.only(
                topLeft: Radius.circular(6.r),
                bottomLeft: Radius.circular(6.r),
              ),
            ),
            child: ShimmerHelper().buildBasicShimmerCustomRadius(
              height: 46.h,
              width: 44.w,
              radius: BorderRadius.only(
                topLeft: Radius.circular(6.r),
                bottomLeft: Radius.circular(6.r),
              ),
            ),
          ),
          Padding(
            padding:  EdgeInsets.only(left: 10.w),
            child: ShimmerHelper().buildBasicShimmer(height: 15.h, width: 60.w),
          ),
        ],
      ),
    );
  }

  SizedBox buildFlashDealBanner(flashDealResponse, index) {
    return SizedBox(
      height: 180.h,
      width: double.infinity,
      child: AIZImage.radiusImage(
        flashDealResponse.flashDeals[index].banner,
        0,
        placeholderSize: 180.w,
      ),
    );
  }

  Widget buildFlashDealBannerShimmer() {
    return ShimmerHelper().buildBasicShimmerCustomRadius(
      width: DeviceInfo(context).width,
      height: 180.h,
      color: MyTheme.medium_grey_50,
    );
  }

  Widget buildTimerRow(CurrentRemainingTime time) {
    return Padding(
      padding:  EdgeInsets.symmetric(horizontal: 10.w, vertical: 10.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.start,
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Column(
            children: [
              timerCircularContainer(
                time.days ?? 0,
                365,
                timeText((time.days ?? 0).toString(), defaultLength: 3),
              ),
              SizedBox(height: 5.h),
              Text('Days', style: TextStyle(color: Colors.grey, fontSize: 10.sp)),
            ],
          ),
          SizedBox(width: 12.h),

          Column(
            children: [
              timerCircularContainer(
                time.hours ?? 0,
                24,
                timeText((time.hours ?? 0).toString(), defaultLength: 2),
              ),
              SizedBox(height: 5.h),
              Text('Hours', style: TextStyle(color: Colors.grey, fontSize: 10.sp)),
            ],
          ),
          SizedBox(width: 10),

          Column(
            children: [
              timerCircularContainer(
                time.min ?? 0,
                60,
                timeText((time.min ?? 0).toString(), defaultLength: 2),
              ),
              SizedBox(height: 5.h),
              Text(
                'Minutes',
                style: TextStyle(color: Colors.grey, fontSize: 10.sp),
              ),
            ],
          ),
          SizedBox(width: 5.w),

          Column(
            children: [
              timerCircularContainer(
                time.sec ?? 0,
                60,
                timeText((time.sec ?? 0).toString(), defaultLength: 2),
              ),
              SizedBox(height: 5.h),
              Text(
                'Seconds',
                style: TextStyle(color: Colors.grey, fontSize: 10.sp),
              ),
            ],
          ),

          SizedBox(width: 10.w),
          Column(
            children: [
              Image.asset(
                "assets/flash_deal.png",
                height: 20,
                color: MyTheme.golden,
              ),
              SizedBox(height: 12),
            ],
          ),
          Spacer(),
          InkWell(
            onTap: () {},
            child: Row(
              children: [
                Text(
                  LangText(context).local.shop_more_ucf,
                  style: TextStyle(fontSize: 10.sp, color: Color(0xffA8AFB3)),
                ),
                SizedBox(width: 3.w),
                Icon(
                  Icons.arrow_forward_outlined,
                  size: 10.sp,
                  color: MyTheme.grey_153,
                ),
                SizedBox(width: 10.w),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTimerRowRowShimmer() {
    return Padding(
      padding:  EdgeInsets.fromLTRB(10.w, 20.h, 0, 20.h),
      child: Row(
        mainAxisAlignment: MainAxisAlignment.spaceAround,
        children: [
          SizedBox(width: 10.w),
          ShimmerHelper().buildCircleShimmer(height: 30.h, width: 30.w),
          SizedBox(width: 12.w),
          ShimmerHelper().buildCircleShimmer(height: 30.h, width: 30.w),
          SizedBox(width: 10.h),
          ShimmerHelper().buildCircleShimmer(height: 30.h, width: 30.w),
          SizedBox(width: 10.w),
          ShimmerHelper().buildCircleShimmer(height: 30.h, width: 30.w),
          SizedBox(width: 10.w),
          Image.asset(
            "assets/flash_deal.png",
            height: 2.h,
            color: MyTheme.golden,
          ),
          Spacer(),
          InkWell(
            onTap: () {},
            child: Row(
              children: [
                Text(
                  LangText(context).local.shop_more_ucf,
                  style: TextStyle(fontSize: 10.sp, color: Color(0xffA8AFB3)),
                ),
                SizedBox(width: 3.w),
                Icon(
                  Icons.arrow_forward_outlined,
                  size: 10.sp,
                  color: MyTheme.grey_153,
                ),
                SizedBox(width: 10.w),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget timerCircularContainer(
    int currentValue,
    int totalValue,
    String timeText,
  ) {
    return Stack(
      alignment: Alignment.center,
      children: [
        SizedBox(
          width: 30.w,
          height: 30.h,
          child: CircularProgressIndicator(
            value: currentValue / totalValue,
            backgroundColor: MyTheme.accent_color.withValues(alpha: 0.2),
            valueColor: AlwaysStoppedAnimation<Color>(MyTheme.accent_color),
            strokeWidth: 4.0,
            strokeCap: StrokeCap.round,
          ),
        ),
        Text(
          timeText,
          style: TextStyle(
            color: MyTheme.accent_color,
            fontSize: 10.sp,
            fontWeight: FontWeight.w600,
          ),
        ),
      ],
    );
  }

  Widget timerContainer(Widget child) {
    return Container(
      constraints: BoxConstraints(minWidth: 30.w, minHeight: 24.h),
      alignment: Alignment.center,
      padding: EdgeInsets.all(6.w),
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(6.r),
        color: MyTheme.accent_color,
      ),
      child: child,
    );
  }

  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: MyTheme.bgColour,
      scrolledUnderElevation: 0.0,
      centerTitle: false,
      leading: Builder(
        builder: (context) => IconButton(
          icon: UsefulElements.backButton(context),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      title: Text(
        AppLocalizations.of(context)!.flash_deals_ucf,
        style: TextStyle(
          fontSize: 16.sp,
          color: MyTheme.dark_font_grey,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevation: 0.0,
      titleSpacing: 0,
    );
  }
}
