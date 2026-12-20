import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';

import '../../../../../helpers/whatsapp_massage_helper.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../my_theme.dart';
import '../../../../../providers/whatsapp_provider.dart';
import '../../../../checkout/cart.dart';
import '../provider/product_details_provider.dart';

class ProductBottomAppBar extends StatelessWidget {
  final ProductDetailsProvider provider;
  const ProductBottomAppBar({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    SnackBar addedToCartSnackbar = SnackBar(
      backgroundColor: MyTheme.soft_accent_color,
      behavior: SnackBarBehavior.fixed,
      duration: const Duration(milliseconds: 1200),
      padding: EdgeInsets.zero,
      content: Container(
        height: 80.h,
        padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 12),
        child: Row(
          crossAxisAlignment: CrossAxisAlignment.end,
          children: [
            Expanded(
              child: Column(
                mainAxisAlignment: MainAxisAlignment.start,
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    AppLocalizations.of(context)!.added_to_cart,
                    style: TextStyle(color: MyTheme.font_grey, fontSize: 13.sp),
                  ),
                ],
              ),
            ),
            GestureDetector(
              onTap: () {
                ScaffoldMessenger.of(context).hideCurrentSnackBar();
                Navigator.push(
                  context,
                  MaterialPageRoute(builder: (_) => Cart(hasBottomnav: true)),
                );
              },
              child: Text(
                AppLocalizations.of(context)!.show_cart_all_capital,
                style: TextStyle(
                  color: MyTheme.accent_color,
                  fontWeight: FontWeight.bold,
                  fontSize: 13.sp,
                ),
              ),
            ),
          ],
        ),
      ),
    );

    if (provider.productDetails != null && provider.stock <= 0) {
      return BottomAppBar(
        color: MyTheme.white.withValues(alpha: 0.9),
        child: Container(
          margin: EdgeInsets.symmetric(horizontal: 23.w, vertical: 10.h),
          height: 50.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6.0.r),
            color: Colors.grey,
          ),
          child: Center(
            child: Text(
              "Out of Stock",
              style: TextStyle(
                color: Colors.white,
                fontSize: 16.sp,
                fontWeight: FontWeight.w600,
              ),
            ),
          ),
        ),
      );
    }
    return Container(
      color: MyTheme.white.withValues(alpha: 0.9),
      padding: EdgeInsets.fromLTRB(23.w, 8.h, 23.w, 15.h),
      child: SafeArea(
        top: false,
        child: Row(
          children: [
            Expanded(
              child: InkWell(
                onTap: () => provider.addToCart(
                  mode: "add_to_cart",
                  context: context,
                  snackbar: addedToCartSnackbar,
                ),
                child: Container(
                  height: 50.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6.0.r),
                    color: MyTheme.accent_color,
                  ),
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context)!.add_to_cart_ucf,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
            SizedBox(width: 7.w),
            Expanded(
              child: InkWell(
                onTap: () =>
                    provider.addToCart(mode: "buy_now", context: context),
                child: Container(
                  height: 50.h,
                  decoration: BoxDecoration(
                    borderRadius: BorderRadius.circular(6.0.r),
                    color: const Color(0xff23272B),
                  ),
                  child: Center(
                    child: Text(
                      AppLocalizations.of(context)!.buy_now_ucf,
                      style: TextStyle(
                        color: Colors.white,
                        fontSize: 13.sp,
                        fontWeight: FontWeight.w600,
                      ),
                    ),
                  ),
                ),
              ),
            ),
          ],
        ),
      ),
    );
  }
}
class ProductFloatingActionButton extends StatelessWidget {
  final ProductDetailsProvider provider;
  const ProductFloatingActionButton({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Consumer<WhatsAppProvider>(
      builder: (context, wpProvider, _) {
        final settings = wpProvider.settings;
        if (settings == null || !settings.chatEnabled) return const SizedBox();
        return FloatingActionButton(
          onPressed: () => openWhatsAppSimple(number: settings.number),
          backgroundColor: const Color(0xff4DC247),
          elevation: 2,
          shape: const CircleBorder(),
          child: Padding(
            padding: const EdgeInsets.all(6),
            child: Image.asset(
              'assets/whatsapp_white.png',
              fit: BoxFit.contain,
            ),
          ),
        );
      },
    );
  }
}