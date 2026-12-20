import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:provider/provider.dart';
import '../../../../../app_config.dart';
import '../../../../../custom/quantity_input.dart';
import '../../../../../data_model/product_details_response.dart';
import '../../../../../helpers/color_helper.dart';
import '../../../../../helpers/main_helpers.dart';
import '../../../../../helpers/shared_value_helper.dart';
import '../../../../../helpers/shimmer_helper.dart';
import '../../../../../helpers/system_config.dart';
import '../../../../../helpers/whatsapp_massage_helper.dart';
import '../../../../../l10n/app_localizations.dart';
import '../../../../../my_theme.dart';
import '../../../../../providers/whatsapp_provider.dart';
import '../../widget_for_product_details/size_chart_dialog.dart';
import '../provider/product_details_provider.dart';

class ProductVariantSection extends StatelessWidget {
  final ProductDetailsProvider provider;
  const ProductVariantSection({super.key, required this.provider});

  @override
  Widget build(BuildContext context) {
    bool hasOptions =
        provider.productDetails?.choiceOptions != null &&
        provider.productDetails!.choiceOptions!.isNotEmpty;
    bool hasColors = provider.colorList.isNotEmpty;

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        SizedBox(height: 10.h),

        // --- Variation Box ---
        if (hasOptions || hasColors) ...[
          Row(
            children: [
              Text("Variation", style: MyTheme.headingTextGrey()),
              SizedBox(width: 4.w),
              Icon(
                Icons.info_outline,
                size: 14.sp,
                color: const Color(0xFF94A3B8),
              ),
            ],
          ),
          SizedBox(height: 6.h),
          Container(
            width: double.infinity,
            padding: EdgeInsets.symmetric(horizontal: 14.w, vertical: 4.h),
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(8.r),
              border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
            ),
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                if (hasOptions)
                  ListView.separated(
                    shrinkWrap: true,
                    physics: const NeverScrollableScrollPhysics(),
                    padding: EdgeInsets.zero,
                    itemCount: provider.productDetails!.choiceOptions!.length,
                    separatorBuilder: (context, index) => _buildDashedDivider(),
                    itemBuilder: (context, index) {
                      return _buildChoiceRow(
                        provider.productDetails!.choiceOptions![index],
                        index,
                        context,
                      );
                    },
                  ),
                if (hasOptions && hasColors) _buildDashedDivider(),
                if (hasColors) _buildColorRow(),
              ],
            ),
          ),
          SizedBox(height: 12.h),
        ] else ...[
          provider.productDetails == null
              ? ShimmerHelper().buildBasicShimmer(height: 80.0.h)
              : const SizedBox.shrink(),
        ],

        // --- Variation Box End ---
        Visibility(
          visible: whole_sale_addon_installed.$,
          child: provider.productDetails != null
              ? provider.productDetails!.wholesale!.isNotEmpty
                    ? _buildWholeSaleQuantityPrice(context)
                    : const SizedBox.shrink()
              : ShimmerHelper().buildBasicShimmer(height: 30.0.h),
        ),

        SizedBox(height: 6.h),

        provider.productDetails != null
            ? _buildQuantityRow(context)
            : ShimmerHelper().buildBasicShimmer(height: 30.0.h),

        SizedBox(height: 12.h),

        Padding(
          padding: EdgeInsets.symmetric(horizontal: 2.w),
          child: provider.productDetails != null
              ? _buildTotalPriceRow(context)
              : ShimmerHelper().buildBasicShimmer(height: 30.0.h),
        ),
        SizedBox(height: 8.h),

        provider.productDetails != null
            ? _buildWhatsAppOrderButton(context, provider.productDetails!)
            : const SizedBox(),
      ],
    );
  }

  Widget _buildDashedDivider() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 4.h),
      child: CustomPaint(
        size: Size(double.infinity, 1.h),
        painter: DashedLinePainter(),
      ),
    );
  }

  Widget _buildChoiceRow(choiceOption, int choiceIndex, BuildContext context) {
    bool isSizeOption = choiceOption.title.toString().toLowerCase() == "size";
    bool hasSizeChart = provider.productDetails?.sizeChart != null;

    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Text(
                choiceOption.title,
                style: TextStyle(
                  fontSize: 11.sp,
                  fontWeight: FontWeight.bold,
                  color: Colors.grey.shade600, // Dark slate
                ),
              ),
              if (isSizeOption && hasSizeChart)
                InkWell(
                  onTap: () {
                    showDialog(
                      context: context,
                      builder: (_) => SizeChartDialog(
                        sizeChart: provider.productDetails!.sizeChart!,
                      ),
                    );
                  },
                  child: Row(
                    children: [
                      Icon(
                        Icons.info_outline,
                        size: 14.sp,
                        color: MyTheme.accent_color,
                      ),
                      SizedBox(width: 3.w),
                      Text(
                        "Size Guide",
                        style: TextStyle(
                          color: MyTheme.accent_color,
                          fontSize: 11.sp,
                          fontWeight: FontWeight.w600,
                        ),
                      ),
                    ],
                  ),
                ),
            ],
          ),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: List.generate(choiceOption.options.length, (index) {
              String option = choiceOption.options[index];
              bool isSelected = provider.selectedChoices[choiceIndex] == option;

              return InkWell(
                onTap: () => provider.onVariantChange(choiceIndex, option),
                borderRadius: BorderRadius.circular(6.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 5.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xffEEF2FF) : Colors.white,
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(
                      color: isSelected
                          ? MyTheme.accent_color
                          : const Color(0xFFCBD5E1),
                      width: isSelected ? 1.2 : 1.0,
                    ),
                  ),
                  child: Text(
                    option,
                    style: TextStyle(
                      fontSize: 11.sp,
                      color: isSelected
                          ? MyTheme.accent_color
                          : const Color(0xFF334155),
                      fontWeight: isSelected
                          ? FontWeight.w600
                          : FontWeight.normal,
                    ),
                  ),
                ),
              );
            }),
          ),
        ],
      ),
    );
  }

  Widget _buildColorRow() {
    return Padding(
      padding: EdgeInsets.symmetric(vertical: 6.h),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            "Color",
            style: TextStyle(
              fontSize: 11.sp,
              fontWeight: FontWeight.bold,
              color: Colors.grey.shade600,
            ),
          ),
          SizedBox(height: 6.h),
          Wrap(
            spacing: 8.w,
            runSpacing: 8.h,
            children: List.generate(provider.colorList.length, (index) {
              bool isSelected = provider.selectedColorIndex == index;

              final colorItem = provider.colorList[index];
              String colorCode = colorItem.code ?? "#FFFFFF";
              String colorName = colorItem.name ?? colorCode;

              Color dotColor = ColorHelper.getColorFromColorCode(colorCode);

              return InkWell(
                onTap: () => provider.onColorChange(index),
                borderRadius: BorderRadius.circular(6.r),
                child: Container(
                  padding: EdgeInsets.symmetric(
                    horizontal: 12.w,
                    vertical: 6.h,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xffEEF2FF) : Colors.white,
                    borderRadius: BorderRadius.circular(6.r),
                    border: Border.all(
                      color: isSelected
                          ? MyTheme.accent_color
                          : const Color(0xFFCBD5E1),
                      width: isSelected ? 1.2 : 1.0,
                    ),
                  ),
                  child: Row(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Container(
                        width: 16.w,
                        height: 16.w,
                        decoration: BoxDecoration(
                          color: dotColor,
                          shape: BoxShape.circle,
                          border: Border.all(
                            color: Colors.grey.shade300,
                            width: 0.5,
                          ),
                        ),
                      ),
                      SizedBox(width: 6.w),
                      Text(
                        colorName,
                        style: TextStyle(
                          fontSize: 11.sp,
                          color: isSelected
                              ? MyTheme.accent_color
                              : const Color(0xFF334155),
                          fontWeight: isSelected
                              ? FontWeight.w600
                              : FontWeight.normal,
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }),
          ),
          SizedBox(height: 2.h),
        ],
      ),
    );
  }

  Widget _buildWholeSaleQuantityPrice(BuildContext context) {
    return Container(
      width: double.infinity,
      margin: EdgeInsets.symmetric(vertical: 8.h),
      padding: EdgeInsets.all(16.r),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(12.r),
        border: Border.all(color: const Color(0xFFE2E8F0), width: 1),
      ),
      child: Column(
        children: [
          Row(
            children: [
              Expanded(
                child: Text(
                  "Min QTY",
                  textAlign: TextAlign.center,
                  style: MyTheme.mediumTextGrey(),
                ),
              ),
              Expanded(
                child: Text(
                  "Max QTY",
                  textAlign: TextAlign.center,
                  style: MyTheme.mediumTextGrey(),
                ),
              ),
              Expanded(
                child: Text(
                  "Unit price",
                  textAlign: TextAlign.center,
                  style: MyTheme.mediumTextGrey(),
                ),
              ),
            ],
          ),

          Padding(
            padding: EdgeInsets.symmetric(vertical: 10.h),
            child: const Divider(color: Color(0xFFE2E8F0), height: 1),
          ),

          ListView.separated(
            shrinkWrap: true,
            physics: const NeverScrollableScrollPhysics(),
            padding: EdgeInsets.zero,
            itemCount: provider.productDetails!.wholesale!.length,
            separatorBuilder: (context, index) => Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: const Divider(color: Color(0xFFE2E8F0), height: 1),
            ),
            itemBuilder: (context, index) {
              final wholesaleItem = provider.productDetails!.wholesale![index];
              return Row(
                children: [
                  Expanded(
                    child: Text(
                      wholesaleItem.minQty.toString(),
                      textAlign: TextAlign.center,
                      style: MyTheme.smallTextGrey(),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      wholesaleItem.maxQty.toString(),
                      textAlign: TextAlign.center,
                      style: MyTheme.smallTextGrey(),
                    ),
                  ),
                  Expanded(
                    child: Text(
                      convertPrice(wholesaleItem.price.toString()),
                      textAlign: TextAlign.center,
                      style: MyTheme.smallTextGrey(),
                    ),
                  ),
                ],
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildQuantityRow(BuildContext context) {
    bool isNumericStock = false;
    if (provider.stockTxt != null) {
      final text = provider.stockTxt.toString().trim();
      if (int.tryParse(text) != null) {
        isNumericStock = true;
      }
    }

    String displayStockText = provider.stockTxt.toString();
    if (isNumericStock) {
      displayStockText = "Only ${provider.stockTxt} Available";
    }

    return Row(
      children: [
        SizedBox(
          width: 75.w,
          child: Text(
            AppLocalizations.of(context)!.quantity_ucf,
            style: TextStyle(color: const Color(0xff6B7377), fontSize: 12.sp),
          ),
        ),
        SizedBox(
          height: 28.h,
          width: 110.w,
          child: Row(
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: MyTheme.mainColor),
                ),
                width: 28.w,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.remove, size: 14),
                  onPressed: () {
                    if (provider.quantity > 1) {
                      provider.quantity--;
                      provider.fetchAndSetVariantWiseInfo();
                    }
                  },
                ),
              ),
              SizedBox(
                width: 26.w,
                child: QuantityInputField.show(
                  provider.quantityText,
                  isDisable: provider.quantity == 0,
                  onSubmitted: () {
                    provider.quantity = int.parse(provider.quantityText.text);
                    provider.fetchAndSetVariantWiseInfo();
                  },
                ),
              ),
              Container(
                decoration: BoxDecoration(
                  shape: BoxShape.circle,
                  border: Border.all(color: MyTheme.mainColor),
                ),
                width: 28.w,
                child: IconButton(
                  padding: EdgeInsets.zero,
                  icon: const Icon(Icons.add, size: 14),
                  onPressed: () {
                    if (provider.quantity < provider.stock) {
                      provider.quantity++;
                      provider.fetchAndSetVariantWiseInfo();
                    }
                  },
                ),
              ),
            ],
          ),
        ),
        Padding(
          padding: EdgeInsets.symmetric(horizontal: 10.0.w),
          child: Text(
            displayStockText,
            style: TextStyle(
              color: isNumericStock
                  ? MyTheme.pencilBlack
                  : const Color(0xff6B7377),
              fontSize: 12.sp,
              fontWeight: isNumericStock ? FontWeight.w600 : FontWeight.normal,
            ),
          ),
        ),
      ],
    );
  }

  Widget _buildTotalPriceRow(BuildContext context) {
    return Container(
      height: 38.h,
      decoration: BoxDecoration(
        color: const Color(0xffFEF0D7),
        borderRadius: BorderRadius.circular(6.r),
      ),
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      child: Row(
        children: [
          SizedBox(
            width: 85.w,
            child: Text(
              AppLocalizations.of(context)!.total_price_ucf,
              style: TextStyle(color: const Color(0xff6B7377), fontSize: 12.sp),
            ),
          ),
          Text(
            SystemConfig.systemCurrency != null
                ? provider.totalPrice.toString().replaceAll(
                    SystemConfig.systemCurrency!.code!,
                    SystemConfig.systemCurrency!.symbol!,
                  )
                : SystemConfig.systemCurrency!.symbol! +
                      provider.totalPrice.toString(),
            style: TextStyle(
              color: MyTheme.accent_color,
              fontSize: 15.0.sp,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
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
            color: const Color(0xff4DC247).withValues(alpha: 0.10),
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

class DashedLinePainter extends CustomPainter {
  @override
  void paint(Canvas canvas, Size size) {
    double dashWidth = 4, dashSpace = 4, startX = 0;
    final paint = Paint()
      ..color =
          const Color(0xFFCBD5E1) // Slate 300
      ..strokeWidth = 1;
    while (startX < size.width) {
      canvas.drawLine(Offset(startX, 0), Offset(startX + dashWidth, 0), paint);
      startX += dashWidth + dashSpace;
    }
  }

  @override
  bool shouldRepaint(CustomPainter oldDelegate) => false;
}
