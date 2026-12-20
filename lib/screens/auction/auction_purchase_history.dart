import 'package:flutter/material.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';
import 'package:one_context/one_context.dart';
import 'package:shimmer/shimmer.dart';

import '../../custom/lang_text.dart';
import '../../custom/toast_component.dart';
import '../../custom/useful_elements.dart';
import '../../helpers/main_helpers.dart';
import '../../helpers/shared_value_helper.dart';
import '../../my_theme.dart';
import '../../repositories/auction_products_repository.dart';
import '../orders/order_details.dart';

class PaymentStatus {
  String optionKey;
  String name;

  PaymentStatus(this.optionKey, this.name);

  static List<PaymentStatus> getPaymentStatusList() {
    return <PaymentStatus>[
      PaymentStatus('', AppLocalizations.of(OneContext().context!)!.all_ucf),
      PaymentStatus(
        'paid',
        AppLocalizations.of(OneContext().context!)!.paid_ucf,
      ),
      PaymentStatus(
        'unpaid',
        AppLocalizations.of(OneContext().context!)!.unpaid_ucf,
      ),
    ];
  }
}

class DeliveryStatus {
  String optionKey;
  String name;

  DeliveryStatus(this.optionKey, this.name);

  static List<DeliveryStatus> getDeliveryStatusList() {
    return <DeliveryStatus>[
      DeliveryStatus('', AppLocalizations.of(OneContext().context!)!.all_ucf),
      DeliveryStatus(
        'confirmed',
        AppLocalizations.of(OneContext().context!)!.confirmed_ucf,
      ),
      DeliveryStatus(
        'on_the_way',
        AppLocalizations.of(OneContext().context!)!.on_the_way_ucf,
      ),
      DeliveryStatus(
        'delivered',
        AppLocalizations.of(OneContext().context!)!.delivered_ucf,
      ),
    ];
  }
}

class AuctionPurchaseHistory extends StatefulWidget {
  const AuctionPurchaseHistory({super.key});

  @override
  State<AuctionPurchaseHistory> createState() => _AuctionPurchaseHistoryState();
}

class _AuctionPurchaseHistoryState extends State<AuctionPurchaseHistory> {
  final ScrollController _scrollController = ScrollController(
    initialScrollOffset: 0,
  );

  int _page = 1;
  bool _isDataFetch = false;
  bool _showMoreProductLoadingContainer = false;
  List _purchaseList = [];
  String _defaultPaymentStatusKey = '';
  String _defaultDeliveryStatusKey = '';

  final List<PaymentStatus> _paymentStatusList =
      PaymentStatus.getPaymentStatusList();
  final List<DeliveryStatus> _deliveryStatusList =
      DeliveryStatus.getDeliveryStatusList();

  PaymentStatus? _selectedPaymentStatus;
  DeliveryStatus? _selectedDeliveryStatus;

  List<DropdownMenuItem<PaymentStatus>>? _dropdownPaymentStatusItems;
  List<DropdownMenuItem<DeliveryStatus>>? _dropdownDeliveryStatusItems;

  init() {
    _dropdownPaymentStatusItems = buildDropdownPaymentStatusItems(
      _paymentStatusList,
    );

    _dropdownDeliveryStatusItems = buildDropdownDeliveryStatusItems(
      _deliveryStatusList,
    );

    for (int x = 0; x < _dropdownPaymentStatusItems!.length; x++) {
      if (_dropdownPaymentStatusItems![x].value!.optionKey ==
          _defaultPaymentStatusKey) {
        _selectedPaymentStatus = _dropdownPaymentStatusItems![x].value;
      }
    }

    for (int x = 0; x < _dropdownDeliveryStatusItems!.length; x++) {
      if (_dropdownDeliveryStatusItems![x].value!.optionKey ==
          _defaultDeliveryStatusKey) {
        _selectedDeliveryStatus = _dropdownDeliveryStatusItems![x].value;
      }
    }
  }

  resetFilterKeys() {
    _defaultPaymentStatusKey = '';
    _defaultDeliveryStatusKey = '';
    setState(() {});
  }

  Future<void> _onRefresh() async {
    cleanAll();
    resetFilterKeys();

    for (int x = 0; x < _dropdownPaymentStatusItems!.length; x++) {
      if (_dropdownPaymentStatusItems![x].value!.optionKey ==
          _defaultPaymentStatusKey) {
        _selectedPaymentStatus = _dropdownPaymentStatusItems![x].value;
      }
    }

    for (int x = 0; x < _dropdownDeliveryStatusItems!.length; x++) {
      if (_dropdownDeliveryStatusItems![x].value!.optionKey ==
          _defaultDeliveryStatusKey) {
        _selectedDeliveryStatus = _dropdownDeliveryStatusItems![x].value;
      }
    }

    setState(() {});
    fetchAll();
  }

  List<DropdownMenuItem<PaymentStatus>> buildDropdownPaymentStatusItems(
    List paymentStatusList,
  ) {
    List<DropdownMenuItem<PaymentStatus>> items = [];

    for (PaymentStatus item in paymentStatusList as Iterable<PaymentStatus>) {
      items.add(
        DropdownMenuItem(
          value: item,
          child: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      );
    }

    return items;
  }

  List<DropdownMenuItem<DeliveryStatus>> buildDropdownDeliveryStatusItems(
    List deliveryStatusList,
  ) {
    List<DropdownMenuItem<DeliveryStatus>> items = [];

    for (DeliveryStatus item
        in deliveryStatusList as Iterable<DeliveryStatus>) {
      items.add(
        DropdownMenuItem(
          value: item,
          child: Text(item.name, maxLines: 1, overflow: TextOverflow.ellipsis),
        ),
      );
    }

    return items;
  }

  cleanAll() {
    _isDataFetch = false;
    _showMoreProductLoadingContainer = false;
    _purchaseList = [];
    _page = 1;

    setState(() {});
  }

  getPurchaseList() async {
    var purchaseListResponse = await AuctionProductsRepository()
        .getAuctionPurchaseHistory(
          page: _page,
          paymentStatus: _selectedPaymentStatus!.optionKey,
          deliveryStatus: _selectedDeliveryStatus!.optionKey,
        );

    if (!mounted) return;

    if (purchaseListResponse.data!.isEmpty) {
      ToastComponent.showDialog(
        AppLocalizations.of(context)!.no_data_is_available,
      );
    }

    _purchaseList.addAll(purchaseListResponse.data!);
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
        getPurchaseList();
      }
    });
  }

  fetchAll() {
    getPurchaseList();
    setState(() {});
  }

  @override
  void initState() {
    init();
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
        backgroundColor: MyTheme.bgColour,
        appBar: buildAppBar(context),
        body: buildAuctionPurchaseList(),
      ),
    );
  }

  Widget buildAuctionPurchaseList() {
    return RefreshIndicator(
      color: MyTheme.accent_color,
      backgroundColor: MyTheme.bgColour,
      displacement: 0,
      onRefresh: _onRefresh,
      child: !_isDataFetch
          ? buildOrderShimmer()
          : _purchaseList.isNotEmpty
          ? ListView.separated(
              controller: _scrollController,
              physics: const BouncingScrollPhysics(
                parent: AlwaysScrollableScrollPhysics(),
              ),
              padding: EdgeInsets.fromLTRB(20.w, 8.h, 20.w, 15.h),
              itemCount: _purchaseList.length + 1,
              separatorBuilder: (context, index) {
                return SizedBox(height: 14.h);
              },
              itemBuilder: (context, index) {
                if (index == _purchaseList.length) {
                  return moreProductLoading();
                }

                return GestureDetector(
                  onTap: () {
                    Navigator.push(
                      context,
                      MaterialPageRoute(
                        builder: (context) {
                          return OrderDetails(id: _purchaseList[index].id);
                        },
                      ),
                    );
                  },
                  child: buildOrderListItemCard(index),
                );
              },
            )
          : LayoutBuilder(
              builder: (context, constraints) {
                return SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  child: SizedBox(
                    height: constraints.maxHeight,
                    child: Center(
                      child: Text(
                        LangText(context).local.no_data_is_available,
                        style: TextStyle(
                          fontSize: 13.sp,
                          color: MyTheme.font_grey,
                        ),
                      ),
                    ),
                  ),
                );
              },
            ),
    );
  }

  Widget buildOrderListItemCard(int index) {
    final String paymentStatus = _purchaseList[index].paymentStatus.toString();

    return Container(
      padding: EdgeInsetsDirectional.fromSTEB(12.w, 14.h, 14.w, 12.h),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(6.r),
      ),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.center,
        children: [
          Expanded(
            child: Column(
              mainAxisSize: MainAxisSize.min,
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  _purchaseList[index].code!,
                  style: TextStyle(
                    color: MyTheme.accent_color,
                    fontSize: 13.sp,
                    fontWeight: FontWeight.bold,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 6.h),
                Text(
                  _purchaseList[index].date!,
                  style: TextStyle(
                    color: MyTheme.font_grey,
                    fontSize: 12.sp,
                    fontWeight: FontWeight.w400,
                  ),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                SizedBox(height: 5.h),
                _statusRow(
                  title:
                      "${AppLocalizations.of(context)!.payment_status_ucf} - ",
                  value: _capitalize(paymentStatus),
                  valueColor: paymentStatus.toLowerCase() == "paid"
                      ? Colors.green
                      : Colors.red,
                  valueFontWeight: FontWeight.w600,
                ),
                SizedBox(height: 5.h),
                _statusRow(
                  title:
                      "${AppLocalizations.of(context)!.delivery_status_ucf} - ",
                  value: _purchaseList[index].deliveryStatus!,
                  valueColor: MyTheme.font_grey,
                  valueFontWeight: FontWeight.w400,
                ),
              ],
            ),
          ),
          SizedBox(width: 12.w),
          Flexible(
            child: Text(
              convertPrice(_purchaseList[index].amount!),
              textAlign: TextAlign.end,
              style: TextStyle(
                color: MyTheme.accent_color,
                fontSize: 16.sp,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
        ],
      ),
    );
  }

  Widget _statusRow({
    required String title,
    required String value,
    required Color valueColor,
    required FontWeight valueFontWeight,
  }) {
    return Row(
      children: [
        Flexible(
          child: Text(
            title,
            style: TextStyle(
              color: MyTheme.font_grey,
              fontSize: 12.sp,
              fontWeight: FontWeight.w400,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
        Flexible(
          child: Text(
            value,
            style: TextStyle(
              color: valueColor,
              fontSize: 12.sp,
              fontWeight: valueFontWeight,
            ),
            maxLines: 1,
            overflow: TextOverflow.ellipsis,
          ),
        ),
      ],
    );
  }

  String _capitalize(String value) {
    if (value.isEmpty) {
      return value;
    }

    return value.replaceRange(
      0,
      1,
      value.characters.first.toString().toUpperCase(),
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

  Widget buildOrderShimmer() {
    return ListView.builder(
      controller: _scrollController,
      itemCount: 10,
      physics: const AlwaysScrollableScrollPhysics(),
      padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
      itemBuilder: (context, index) {
        return Padding(
          padding: EdgeInsets.symmetric(vertical: 8.h),
          child: Shimmer.fromColors(
            baseColor: MyTheme.shimmer_base,
            highlightColor: MyTheme.shimmer_highlighted,
            child: Container(
              height: 78.h,
              width: double.infinity,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(6.r),
              ),
            ),
          ),
        );
      },
    );
  }

  PreferredSizeWidget buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: Size.fromHeight(104.h),
      child: Container(
        color: MyTheme.mainColor,
        child: SafeArea(
          bottom: false,
          child: Padding(
            padding: EdgeInsets.only(top: 6.h),
            child: Column(
              mainAxisSize: MainAxisSize.min,
              children: [
                buildTopAppBarContainer(),
                SizedBox(height: 6.h),
                buildBottomAppBar(context),
                SizedBox(height: 8.h),
              ],
            ),
          ),
        ),
      ),
    );
  }

  Widget buildBottomAppBar(BuildContext context) {
    return Padding(
      padding: EdgeInsets.symmetric(horizontal: 18.w),
      child: Row(
        children: [
          Expanded(
            child: Container(
              height: 36.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(3.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: DropdownButton<PaymentStatus>(
                isExpanded: true,
                icon: Icon(
                  Icons.expand_more,
                  color: Colors.black54,
                  size: 16.r,
                ),
                hint: Text(
                  AppLocalizations.of(context)!.all_payments_ucf,
                  style: TextStyle(color: MyTheme.font_grey, fontSize: 12.sp),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                iconSize: 14.r,
                underline: const SizedBox(),
                value: _selectedPaymentStatus,
                items: _dropdownPaymentStatusItems,
                onChanged: (PaymentStatus? selectedFilter) {
                  setState(() {
                    _selectedPaymentStatus = selectedFilter;
                  });
                  cleanAll();
                  fetchAll();
                },
              ),
            ),
          ),
          SizedBox(width: 12.w),
          Expanded(
            child: Container(
              height: 36.h,
              decoration: BoxDecoration(
                color: Colors.white,
                borderRadius: BorderRadius.circular(3.r),
              ),
              padding: EdgeInsets.symmetric(horizontal: 12.w),
              child: DropdownButton<DeliveryStatus>(
                isExpanded: true,
                icon: Icon(
                  Icons.expand_more,
                  color: Colors.black54,
                  size: 16.r,
                ),
                hint: Text(
                  AppLocalizations.of(context)!.all_deliveries_ucf,
                  style: TextStyle(color: MyTheme.font_grey, fontSize: 12.sp),
                  maxLines: 1,
                  overflow: TextOverflow.ellipsis,
                ),
                iconSize: 14.r,
                underline: const SizedBox(),
                value: _selectedDeliveryStatus,
                items: _dropdownDeliveryStatusItems,
                onChanged: (DeliveryStatus? selectedFilter) {
                  setState(() {
                    _selectedDeliveryStatus = selectedFilter;
                  });
                  cleanAll();
                  fetchAll();
                },
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget buildTopAppBarContainer() {
    return SizedBox(
      height: 40.h,
      child: Row(
        children: [
          SizedBox(
            width: 46.w,
            child: IconButton(
              padding: EdgeInsets.zero,
              icon: UsefulElements.backIcon(context),
              onPressed: () {
                return Navigator.of(context).pop();
              },
            ),
          ),
          Expanded(
            child: Text(
              AppLocalizations.of(context)!.auction_purchase_history_ucf,
              style: TextStyle(
                fontSize: 16.sp,
                color: MyTheme.dark_font_grey,
                fontWeight: FontWeight.bold,
              ),
              maxLines: 1,
              overflow: TextOverflow.ellipsis,
            ),
          ),
          SizedBox(width: 12.w),
        ],
      ),
    );
  }
}
