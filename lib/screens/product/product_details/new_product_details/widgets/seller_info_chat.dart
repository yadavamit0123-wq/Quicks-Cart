
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/svg.dart';
import '../../../../../custom/btn.dart';
import '../../../../../custom/lang_text.dart';
import '../../../../../custom/toast_component.dart';
import '../../../../../helpers/shared_value_helper.dart';
import '../../../../../helpers/shimmer_helper.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../my_theme.dart';
import '../../../../seller_details.dart';
import '../provider/product_details_provider.dart';

class ProductSellerSection extends StatelessWidget {
  final ProductDetailsProvider provider;
  const ProductSellerSection({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    if (provider.productDetails == null) {
      return ShimmerHelper().buildBasicShimmer(height: 50.0.h);
    }
    final logo = provider.productDetails!.shopLogo!;
    return Container(
      color: Color(0xffF6F7F8),
      padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 10.h),
      child: Row(
        children: [
          InkWell(
            onTap: () {
              if (provider.productDetails!.addedBy != "admin") {
                Navigator.push(
                  context,
                  MaterialPageRoute(
                    builder: (context) => SellerDetails(
                      slug: provider.productDetails?.shopSlug ?? "",
                    ),
                  ),
                );
              }
            },
            child: Padding(
              padding: app_language_rtl.$!
                  ? EdgeInsets.only(left: 8.0.w)
                  : EdgeInsets.only(right: 8.0.w),
              child: Container(
                width: 40.w,
                height: 40.h,
                padding: EdgeInsets.all(3.w),
                decoration: BoxDecoration(
                  color: MyTheme.white,
                  borderRadius: BorderRadius.circular(6.0.r),
                  border: Border.all(
                    color: Color.fromRGBO(112, 112, 112, 0.298),
                    width: 1,
                  ),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(6.0.r),
                  child: logo.toLowerCase().endsWith('.svg')
                      ? SvgPicture.network(
                    logo,
                    fit: BoxFit.contain,
                    placeholderBuilder: (context) => Image.asset(
                      'assets/placeholder.png',
                      fit: BoxFit.cover,
                    ),
                  )
                      : FadeInImage.assetNetwork(
                    placeholder: 'assets/placeholder.png',
                    image: logo,
                    fit: BoxFit.cover,
                  ),
                ),
              ),
            ),
          ),
          SizedBox(
            width: MediaQuery.of(context).size.width * (.5),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  AppLocalizations.of(context)!.seller_ucf,
                  style: TextStyle(
                    color: Color(0xff6B7377),
                    fontFamily: 'Public Sans',
                    fontSize: 10.sp,
                  ),
                ),
                Text(
                  provider.productDetails!.shopName!,
                  style: TextStyle(
                    color: Color(0xff3E4447),
                    fontSize: 10.sp,
                    fontWeight: FontWeight.bold,
                  ),
                ),
              ],
            ),
          ),
          Spacer(),
          Visibility(
            visible: conversation_system_status.$,
            child: Container(
              padding: EdgeInsets.all(10.r),
              decoration: BoxDecoration(
                borderRadius: BorderRadius.circular(36.0.r),
                color: Colors.white,
                boxShadow: [
                  BoxShadow(
                    color: Colors.black.withValues(alpha: .08),
                    blurRadius: 20.r,
                    spreadRadius: 0.0,
                    offset: Offset(0.0, 10.0),
                  ),
                ],
              ),
              child: Row(
                children: [
                  InkWell(
                    onTap: () {
                      if (!is_logged_in.$) {
                        ToastComponent.showDialog(
                          LangText(context).local.you_need_to_log_in,
                        );
                        return;
                      }
                      _onTapSellerChat(context);
                    },
                    child: Image.asset(
                      'assets/chat.png',
                      height: 16.h,
                      width: 16.w,
                      color: Color(0xff6B7377),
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

  _onTapSellerChat(BuildContext context) {
    return showDialog(
      context: context,
      builder: (BuildContext dialogContext) => Directionality(
        textDirection: app_language_rtl.$! ? TextDirection.rtl : TextDirection.ltr,
        child: AlertDialog(
          backgroundColor: MyTheme.white,
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10.r),
          ),
          insetPadding: EdgeInsets.symmetric(horizontal: 24.w),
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
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.0.h),
                    child: Text(
                      AppLocalizations.of(context)!.title_ucf,
                      style: TextStyle(
                        color: MyTheme.font_grey,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 16.0.h),
                    child: SizedBox(
                      height: 40.h,
                      child: TextField(
                        controller: provider.sellerChatTitleController,
                        autofocus: false,
                        decoration: InputDecoration(
                          hintText: AppLocalizations.of(context)!.enter_title_ucf,
                          hintStyle: TextStyle(
                            fontSize: 12.0.sp,
                            color: MyTheme.textfield_grey,
                          ),
                          enabledBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: MyTheme.textfield_grey,
                              width: 0.5,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(8.0.r)),
                          ),
                          focusedBorder: OutlineInputBorder(
                            borderSide: BorderSide(
                              color: MyTheme.textfield_grey,
                              width: 1.0,
                            ),
                            borderRadius: BorderRadius.all(Radius.circular(8.0.r)),
                          ),
                          contentPadding: EdgeInsets.symmetric(horizontal: 8.0.w),
                        ),
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 8.0.h),
                    child: Text(
                      "${AppLocalizations.of(context)!.message_ucf} *",
                      style: TextStyle(
                        color: MyTheme.font_grey,
                        fontSize: 12.sp,
                      ),
                    ),
                  ),
                  Padding(
                    padding: EdgeInsets.only(bottom: 16.0.h),
                    child: TextField(
                      controller: provider.sellerChatMessageController,
                      autofocus: false,
                      minLines: 3,
                      maxLines: 7,
                      keyboardType: TextInputType.multiline,
                      decoration: InputDecoration(
                        hintText: AppLocalizations.of(context)!.enter_message_ucf,
                        hintStyle: TextStyle(
                          fontSize: 12.0.sp,
                          color: MyTheme.textfield_grey,
                        ),
                        enabledBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: MyTheme.textfield_grey,
                            width: 0.5,
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(8.0.r)),
                        ),
                        focusedBorder: OutlineInputBorder(
                          borderSide: BorderSide(
                            color: MyTheme.textfield_grey,
                            width: 1.0,
                          ),
                          borderRadius: BorderRadius.all(Radius.circular(8.0.r)),
                        ),
                        contentPadding: EdgeInsets.only(
                          right: 16.0.w,
                          left: 8.0.w,
                          top: 16.0.h,
                          bottom: 16.0.h,
                        ),
                      ),
                    ),
                  ),
                ],
              ),
            ),
          ),
          actions: [
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceAround,
              children: [
                Expanded(
                  child: Btn.minWidthFixHeight(
                    minWidth: 75.w,
                    height: 40.h,
                    color: Color.fromRGBO(253, 253, 253, 1),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0.r),
                      side: BorderSide(color: MyTheme.light_grey, width: 1.0),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.close_all_capital,
                      style: TextStyle(
                        color: MyTheme.font_grey,
                        fontSize: 13.sp,
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(dialogContext, rootNavigator: true).pop();
                    },
                  ),
                ),
                SizedBox(width: 10.w),
                Expanded(
                  child: Btn.minWidthFixHeight(
                    minWidth: 75.w,
                    height: 40.h,
                    color: MyTheme.accent_color,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.0.r),
                      side: BorderSide(color: MyTheme.light_grey, width: 1.0),
                    ),
                    child: Text(
                      AppLocalizations.of(context)!.send_all_capital,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                    onPressed: () {
                      Navigator.of(dialogContext, rootNavigator: true).pop();
                      provider.onPressSendMessage(context);
                    },
                  ),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}