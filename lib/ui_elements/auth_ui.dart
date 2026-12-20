import 'package:active_ecommerce_cms_demo_app/custom/box_decorations.dart';
import 'package:active_ecommerce_cms_demo_app/custom/device_info.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';

class AuthScreen {
  static Widget buildScreen(
    BuildContext context,
    String headerText,
    Widget child,
  ) {
    return Directionality(
      textDirection: app_language_rtl.$!
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: Colors.white,
        body: Stack(
          children: [
            Container(
              height: DeviceInfo(context).height! * 0.50,
              width: DeviceInfo(context).width,
              color: MyTheme.accent_color,
              alignment: Alignment.topRight,
              child: Image.asset("assets/background_1.png"),
            ),

            CustomScrollView(
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              slivers: [
                SliverList(
                  delegate: SliverChildListDelegate([
                    SizedBox(height: 100.h),

                    // ── Logo
                    Row(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Container(
                          padding: EdgeInsets.symmetric(horizontal: 5.w),
                          width: 80.w,
                          height: 80.w,
                          decoration: BoxDecoration(
                            color: MyTheme.white,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                          child: Image.asset('assets/app_logo.png'),
                        ),
                      ],
                    ),

                    // ── Header text
                    Padding(
                      padding: EdgeInsets.only(
                        top: 12.h,
                        bottom: 24.h,
                        left: 12.w,
                        right: 12.w,
                      ),
                      child: Text(
                        headerText,
                        style: TextStyle(
                          color: MyTheme.white,
                          fontSize: 16.sp,
                          fontWeight: FontWeight.w600,
                        ),
                        textAlign: TextAlign.center,
                      ),
                    ),

                    // ── White card
                    Padding(
                      padding: EdgeInsets.symmetric(horizontal: 18.w),
                      child: Container(
                        padding: EdgeInsets.symmetric(
                          vertical: 20.h,
                          horizontal: 4.w,
                        ),
                        decoration: BoxDecorations.buildBoxDecoration_1(
                          radius: 16,
                        ),
                        child: child,
                      ),
                    ),

                    SizedBox(height: 40.h),
                  ]),
                ),
              ],
            ),

            // ── Close button
            Positioned(
              top: MediaQuery.of(context).padding.top + 10.h,
              right: 10.w,
              child: GestureDetector(
                onTap: () {
                  Navigator.of(context).pop();
                },
                child: Container(
                  padding: EdgeInsets.all(8.w),
                  decoration: BoxDecoration(
                    color: Colors.grey.withValues(alpha: 0.7),
                    shape: BoxShape.circle,
                  ),
                  child: Icon(Icons.close, color: Colors.white, size: 22.sp),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
