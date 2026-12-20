import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../../../../app_config.dart';
import '../../../../../../data_model/product_details_response.dart';
import '../../../../../../helpers/whatsapp_massage_helper.dart';
import '../../../../../../providers/whatsapp_provider.dart';
import '../provider/digital_product_details_provider.dart';

class DigitalProductVariantSection extends StatelessWidget {
  final DigitalProductDetailsProvider provider;
  const DigitalProductVariantSection({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        provider.productDetails != null
            ? _buildWhatsAppOrderButton(context, provider.productDetails!)
            : const SizedBox(),
      ],
    );
  }

  Widget _buildWhatsAppOrderButton(
    BuildContext context,
    DetailedProduct product,
  ) {
    final wpProvider = context.watch<WhatsAppProvider>();
    final settings = wpProvider.settings;
    if (settings == null) return const SizedBox();

    final isSellerProduct = (product.addedBy ?? "").toLowerCase() == "seller";
    final show = shouldShowWhatsApp(
      settings: settings,
      isSellerProduct: isSellerProduct,
    );
    if (!show || settings.number.isEmpty) return const SizedBox();

    final storeName = isSellerProduct
        ? (product.shopName?.isNotEmpty == true ? product.shopName! : "Seller")
        : AppConfig.app_name;

    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 2.w, vertical: 4.h),
      child: InkWell(
        onTap: () async {
          final message = generateWhatsAppMessage(
            template: settings.template,
            storeName: storeName,
            productTitle: product.name ?? "",
            productUrl: product.link ?? "",
          );
          await openWhatsApp(number: settings.number, message: message);
        },
        borderRadius: BorderRadius.circular(6.r),
        child: Container(
          width: double.infinity,
          height: 42.h,
          decoration: BoxDecoration(
            borderRadius: BorderRadius.circular(6.r),
            color: const Color(0xff4DC247).withOpacity(0.10),
          ),
          child: Row(
            mainAxisAlignment: MainAxisAlignment.center,
            children: [
              Image.asset(
                "assets/whatsapp_white.png",
                color: const Color(0xff28A745),
                height: 18.h,
              ),
              SizedBox(width: 6.w),
              Text(
                "Order via WhatsApp",
                style: TextStyle(
                  color: const Color(0xff28A745),
                  fontWeight: FontWeight.w600,
                  fontSize: 12.sp,
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}
