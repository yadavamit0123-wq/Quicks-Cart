import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:flutter_svg/flutter_svg.dart';
import 'package:url_launcher/url_launcher.dart';
import '../provider/product_details_provider.dart';

class ProductPoliciesSection extends StatelessWidget {
  final ProductDetailsProvider provider;
  const ProductPoliciesSection({super.key, required this.provider});

  void _showInfoDialog(BuildContext context, String title, String note) {
    showDialog(
      context: context,
      builder: (BuildContext context) {
        return AlertDialog(
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(8.r),
          ),
          title: Text(
            title,
            style: TextStyle(
              fontSize: 14.sp,
              fontWeight: FontWeight.bold,
              color: const Color(0xff0F172A),
            ),
          ),
          content: Text(
            note,
            style: TextStyle(
              fontSize: 12.sp,
              color: const Color(0xff334155),
              height: 1.4,
            ),
          ),
          actions: [
            TextButton(
              onPressed: () => Navigator.pop(context),
              child: Text(
                "Close",
                style: TextStyle(color: MyTheme.accent_color),
              ),
            ),
          ],
        );
      },
    );
  }

  @override
  Widget build(BuildContext context) {
    if (provider.productDetails == null) {
      return const SizedBox.shrink();
    }

    final product = provider.productDetails!;
    bool isCodAvailable = product.cod == 1;
    bool isFreeShipping = product.freeShipping ?? false;
    bool isRefundable = product.refund?.isRefundable ?? false;

    bool hasWarranty =
        product.warranty != null &&
        product.warranty!.title != null &&
        product.warranty!.title!.isNotEmpty;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 0.w, vertical: 8.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          if (hasWarranty) ...[
            Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              crossAxisAlignment: CrossAxisAlignment.center,
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [

                      Text(
                        'Warranty',
                        style: MyTheme.mediumTextGrey(),
                      ),


                      SizedBox(height: 4.h),


                      RichText(
                        text: TextSpan(
                          style: TextStyle(
                            fontSize: 12.sp,
                            color: const Color(0xff0F172A),
                          ),
                          children: [
                            TextSpan(
                              text: "This Product has ",
                              style: MyTheme.mediumTextGrey(),
                            ),
                            TextSpan(
                              text: "${product.warranty!.title} Warranty",
                              style: MyTheme.mediumTextGrey().copyWith(
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                            if (product.warranty!.note != null &&
                                product.warranty!.note!.isNotEmpty)
                              WidgetSpan(
                                alignment: PlaceholderAlignment.middle,
                                child: Padding(
                                  padding: EdgeInsets.only(left: 6.w),
                                  child: InkWell(
                                    onTap: () {
                                      _showInfoDialog(
                                        context,
                                        "Warranty Note",
                                        product.warranty!.note!,
                                      );
                                    },
                                    child: Icon(
                                      Icons.info_outline,
                                      size: 16.sp,
                                      color: MyTheme.accent_color,
                                    ),
                                  ),
                                ),
                              ),
                          ],
                        ),
                      ),
                    ],
                  ),
                ),


                if (product.warranty!.warrantyLogo != null &&
                    product.warranty!.warrantyLogo!.isNotEmpty) ...[
                  SizedBox(width: 12.w),
                  SizedBox(
                    width: 42.w,
                    height: 42.w,
                    child: CachedNetworkImage(
                      imageUrl: product.warranty!.warrantyLogo!,
                      fit: BoxFit.cover,
                      placeholder: (context, url) =>
                      const CupertinoActivityIndicator(),
                      errorWidget: (context, url, error) =>
                      const Icon(Icons.error, size: 28),
                    ),
                  ),
                ],
              ],
            ),
            const Divider(color: Color(0xFFE2E8F0), thickness: 0.5),
            SizedBox(height: 6.h),
          ],

          // 2. Policy Checkmark Rows
          if (isCodAvailable)
            _buildPolicyRow(
              context,
              "Cash on delivery available",
              note: product.deliveryNote?.note,
            ),

          if (isFreeShipping)
            _buildPolicyRow(
              context,
              "Free Shipping",
              note: product.shippingNote?.note,
            ),

          // Estimate Shipping Time
          if (product.estShippingTime != null && product.estShippingTime! > 0)
            _buildPolicyRow(
              context,
              "Estimate Shipping Time ",
              boldText: "${product.estShippingTime} Days",
              note: product.shippingNote?.note,
            )
          else if (!isFreeShipping &&
              product.shippingNote?.note != null &&
              product.shippingNote!.note!.isNotEmpty)
            _buildPolicyRow(
              context,
              "Shipping Information",
              note: product.shippingNote!.note,
            ),

          if (isRefundable)
            _buildPolicyRow(context, "Refund Available for this product"),

          SizedBox(height: 16.h),

          // 3. Independent Dynamic SVG Banner Card
          if (isRefundable &&
              product.refund?.sticker != null &&
              product.refund!.sticker!.isNotEmpty) ...[
            Container(
              width: double.infinity,
              decoration: BoxDecoration(
                color: const Color(0xffF8FAFC),
                borderRadius: BorderRadius.circular(10.r),
                border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
              ),
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Align(
                    alignment: Alignment.centerLeft,
                    child: Padding(
                      padding: EdgeInsets.only(
                        top: 8.h,
                        bottom: 0.h,
                        left: 8.w,
                      ),
                      child: SizedBox(
                        width: 240.w,
                        height: 42.h,
                        child: SvgPicture.network(
                          product.refund!.sticker!,
                          fit: BoxFit.contain,
                          alignment: Alignment.centerLeft,
                          placeholderBuilder: (context) =>
                              const CupertinoActivityIndicator(),
                        ),
                      ),
                    ),
                  ),

                  // Action Links Section
                  if ((product.refund?.showNotes == true &&
                          product.refund?.note != null) ||
                      (product.refund?.policyUrl != null &&
                          product.refund!.policyUrl!.isNotEmpty)) ...[
                    Padding(
                      padding: EdgeInsets.fromLTRB(65, 0, 10, 10),
                      child: Row(
                        mainAxisAlignment: MainAxisAlignment.start,
                        children: [
                          if (product.refund?.showNotes == true &&
                              product.refund?.note != null &&
                              product.refund!.note!.isNotEmpty) ...[
                            InkWell(
                              onTap: () {
                                _showInfoDialog(
                                  context,
                                  "Refund Note",
                                  product.refund!.note!,
                                );
                              },
                              child: Text(
                                "View Notes",
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: const Color(0xff3B82F6),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                            Text(
                              "  |  ",
                              style: TextStyle(
                                fontSize: 11.sp,
                                color: const Color(0xffCBD5E1),
                              ),
                            ),
                          ],

                          if (product.refund?.policyUrl != null &&
                              product.refund!.policyUrl!.isNotEmpty) ...[
                            InkWell(
                              onTap: () async {
                                final Uri url = Uri.parse(
                                  product.refund!.policyUrl!,
                                );
                                await launchUrl(
                                  url,
                                  mode: LaunchMode.externalApplication,
                                );
                              },
                              child: Text(
                                "View Policy",
                                style: TextStyle(
                                  fontSize: 11.sp,
                                  color: const Color(0xff3B82F6),
                                  fontWeight: FontWeight.w600,
                                ),
                              ),
                            ),
                          ],
                        ],
                      ),
                    ),
                  ],
                ],
              ),
            ),
            SizedBox(height: 4.h),
          ],
        ],
      ),
    );
  }

  Widget _buildPolicyRow(
    BuildContext context,
    String text, {
    String? boldText,
    String? note,
  }) {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: Row(
        children: [
          Container(
            width: 14.w,
            height: 14.w,
            decoration: const BoxDecoration(
              color: Color(0xff0F172A),
              shape: BoxShape.circle,
            ),
            child: Icon(Icons.check, color: Colors.white, size: 11.sp),
          ),
          SizedBox(width: 10.w),

          boldText != null
              ? RichText(
                  text: TextSpan(
                    style: MyTheme.smallTextGrey().copyWith(fontSize: 12.sp),
                    children: [
                      TextSpan(text: text),
                      TextSpan(
                        text: boldText,
                        style: const TextStyle(
                          fontWeight: FontWeight.bold,
                          color: Color(0xff0F172A),
                        ),
                      ),
                    ],
                  ),
                )
              : Text(text, style: MyTheme.smallTextGrey()),

          if (note != null && note.isNotEmpty) ...[
            SizedBox(width: 8.w),
            InkWell(
              onTap: () {
                _showInfoDialog(
                  context,
                  boldText != null ? "$text$boldText" : text,
                  note,
                );
              },
              child: Icon(
                Icons.info_outline,
                size: 16.sp,
                color: MyTheme.accent_color,
              ),
            ),
          ],
        ],
      ),
    );
  }
}
