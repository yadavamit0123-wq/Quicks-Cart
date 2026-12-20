
import 'package:active_ecommerce_cms_demo_app/custom/useful_elements.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/main_helpers.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/order_repository.dart';
import 'package:active_ecommerce_cms_demo_app/screens/main.dart';
import 'package:active_ecommerce_cms_demo_app/screens/orders/order_details.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/material.dart';
import 'package:active_ecommerce_cms_demo_app/l10n/app_localizations.dart';
import 'package:go_router/go_router.dart';
import 'package:one_context/one_context.dart';
import 'package:shimmer/shimmer.dart';

import '../../custom/loading.dart';
import '../../data_model/order_mini_response.dart';
import '../checkout/cart.dart';
import '../product/product_reviews.dart';

class PaymentStatus {
  final String optionKey;
  final String name;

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

class OrderList extends StatefulWidget {
  const OrderList({super.key, this.fromCheckout = false,  this.initialDeliveryStatus = '',
    this.initialPaymentStatus = '',});
  final bool fromCheckout;
  final String initialDeliveryStatus;
  final String initialPaymentStatus;

  @override
  State<OrderList> createState() => _OrderListState();
}

class _OrderListState extends State<OrderList> {
  final Map<int, bool> _expandedStates = {};
  final ScrollController _scrollController = ScrollController();
  final ScrollController _xcrollController = ScrollController();

  final List<PaymentStatus> _paymentStatusList =
  PaymentStatus.getPaymentStatusList();
  final List<DeliveryStatus> _deliveryStatusList =
  DeliveryStatus.getDeliveryStatusList();

  PaymentStatus? _selectedPaymentStatus;
  DeliveryStatus? _selectedDeliveryStatus;

  List<DropdownMenuItem<PaymentStatus>>? _dropdownPaymentStatusItems;
  List<DropdownMenuItem<DeliveryStatus>>? _dropdownDeliveryStatusItems;

  //------------------------------------
  final List<dynamic> _orderList = [];
  bool _isInitial = true;
  int _page = 1;
  int? _totalData = 0;
  bool _showLoadingContainer = false;
  String _defaultPaymentStatusKey = '';
  String _defaultDeliveryStatusKey = '';

  @override
  void initState() {
    init();
    super.initState();

    fetchData();

    _xcrollController.addListener(() {
      if (_xcrollController.position.pixels ==
          _xcrollController.position.maxScrollExtent) {
        setState(() {
          _page++;
        });
        _showLoadingContainer = true;
        fetchData();
      }
    });
  }

  @override
  void dispose() {
    _scrollController.dispose();
    _xcrollController.dispose();
    super.dispose();
  }

  init() {
    _defaultDeliveryStatusKey = widget.initialDeliveryStatus;
    _defaultPaymentStatusKey = widget.initialPaymentStatus;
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

  reset() {
    _orderList.clear();
    _isInitial = true;
    _page = 1;
    _totalData = 0;
    _showLoadingContainer = false;
  }

  resetFilterKeys() {
    _defaultPaymentStatusKey = '';
    _defaultDeliveryStatusKey = '';

    setState(() {});
  }

  Future<void> _onRefresh() async {
    reset();
    resetFilterKeys();

    for (int x = 0; x < _dropdownPaymentStatusItems!.length; x++) {
      if (_dropdownPaymentStatusItems![x].value!.optionKey ==
          _defaultPaymentStatusKey) {
        _selectedPaymentStatus = _dropdownPaymentStatusItems![x].value;
      }
    }

    if (_defaultDeliveryStatusKey == "to_review") {
      _selectedDeliveryStatus = _deliveryStatusList[0];
    } else {
      for (int x = 0; x < _dropdownDeliveryStatusItems!.length; x++) {
        if (_dropdownDeliveryStatusItems![x].value!.optionKey ==
            _defaultDeliveryStatusKey) {
          _selectedDeliveryStatus = _dropdownDeliveryStatusItems![x].value;
        }
      }
    }

    setState(() {});
    fetchData();
  }

  fetchData() async {
    int isToReviewed = _defaultDeliveryStatusKey == "to_review" ? 1 : 0;
    var orderResponse = await OrderRepository().getOrderList(
      page: _page,
      paymentStatus: _selectedPaymentStatus!.optionKey,
      deliveryStatus: _selectedDeliveryStatus!.optionKey,
      toReviewed: isToReviewed
    );
    _orderList.addAll(orderResponse.orders);
    _isInitial = false;
    _totalData = orderResponse.meta.total;
    _showLoadingContainer = false;
    setState(() {});
  }

  List<DropdownMenuItem<PaymentStatus>> buildDropdownPaymentStatusItems(
      List paymentStatusList,
      ) {
    List<DropdownMenuItem<PaymentStatus>> items = [];
    for (PaymentStatus item in paymentStatusList as Iterable<PaymentStatus>) {
      items.add(DropdownMenuItem(value: item, child: Text(item.name)));
    }
    return items;
  }

  List<DropdownMenuItem<DeliveryStatus>> buildDropdownDeliveryStatusItems(
      List deliveryStatusList,
      ) {
    List<DropdownMenuItem<DeliveryStatus>> items = [];
    for (DeliveryStatus item
    in deliveryStatusList as Iterable<DeliveryStatus>) {
      items.add(DropdownMenuItem(value: item, child: Text(item.name)));
    }
    return items;
  }

  @override
  Widget build(BuildContext context) {
    return PopScope(
      canPop: false,
      onPopInvokedWithResult: (didPop, result) {
        if (didPop) return;

        WidgetsBinding.instance.addPostFrameCallback((_) {
          if (mounted) {
            if (widget.fromCheckout) {
              Navigator.pushAndRemoveUntil(
                context,
                MaterialPageRoute(builder: (context) => Main()),
                (route) => false,
              );
            } else {
              if (Navigator.of(context).canPop()) {
                Navigator.of(context).pop();
              } else if (context.canPop()) {
                context.pop();
              } else {
                context.go("/");
              }
            }
          }
        });
      },
      child: Directionality(
        textDirection: app_language_rtl.$!
            ? TextDirection.rtl
            : TextDirection.ltr,
        child: Scaffold(
          backgroundColor:  MyTheme.bgColour,
          appBar: buildAppBar(context),
          body: Stack(
            children: [
              buildOrderListList(),
              Align(
                alignment: Alignment.bottomCenter,
                child: buildLoadingContainer(),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Container buildLoadingContainer() {
    return Container(
      height: _showLoadingContainer ? 36 : 0,
      width: double.infinity,
      color: Colors.white,
      child: Center(
        child: Text(
          _totalData == _orderList.length
              ? AppLocalizations.of(context)!.no_more_orders_ucf
              : AppLocalizations.of(context)!.loading_more_orders_ucf,
        ),
      ),
    );
  }


  buildBottomAppBar(BuildContext context) {
    return Container(
      height: 30,
      color:  MyTheme.bgColour,
      child: ListView(
        scrollDirection: Axis.horizontal,
        padding: const EdgeInsets.symmetric(horizontal: 12),
        children: [
          buildStatusTab(
            title: "All",
            isSelected: _defaultDeliveryStatusKey == "" &&
                _defaultPaymentStatusKey == "",
            onTap: () {
              _defaultDeliveryStatusKey = "";
              _defaultPaymentStatusKey = "";
              _selectedDeliveryStatus = _deliveryStatusList[0];
              _selectedPaymentStatus = _paymentStatusList[0];
              reset();
              fetchData();
              setState(() {});
            },
          ),
          buildStatusTab(
            title: "Un-Paid",
            isSelected: _defaultPaymentStatusKey == "unpaid",
            onTap: () {
              _defaultPaymentStatusKey = "unpaid";
              _defaultDeliveryStatusKey = "";
              _selectedPaymentStatus = _paymentStatusList[2];
              _selectedDeliveryStatus = _deliveryStatusList[0];
              reset();
              fetchData();
              setState(() {});
            },
          ),
          buildStatusTab(
            title: "Confirmed",
            isSelected: _defaultDeliveryStatusKey == "confirmed",
            onTap: () {
              _defaultDeliveryStatusKey = "confirmed";
              _defaultPaymentStatusKey = "";
              _selectedDeliveryStatus = _deliveryStatusList[1];
              _selectedPaymentStatus = _paymentStatusList[0];
              reset();
              fetchData();
              setState(() {});
            },
          ),
          buildStatusTab(
            title: "Picked Up",
            isSelected: _defaultDeliveryStatusKey == "picked_up",
            onTap: () {
              _defaultDeliveryStatusKey = "picked_up";
              _defaultPaymentStatusKey = "";
              _selectedDeliveryStatus =
                  DeliveryStatus("picked_up", "Picked Up");
              _selectedPaymentStatus = _paymentStatusList[0];
              reset();
              fetchData();
              setState(() {});
            },
          ),
          buildStatusTab(
            title: "Delivered",
            isSelected: _defaultDeliveryStatusKey == "delivered",
            onTap: () {
              _defaultDeliveryStatusKey = "delivered";
              _defaultPaymentStatusKey = "";
              _selectedDeliveryStatus = _deliveryStatusList[3];
              _selectedPaymentStatus = _paymentStatusList[0];
              reset();
              fetchData();
              setState(() {});
            },
          ),
          buildStatusTab(
            title: "To Review",
            isSelected: _defaultDeliveryStatusKey == "to_review",
            onTap: () {
              _defaultDeliveryStatusKey = "to_review";
              _defaultPaymentStatusKey = "";
              _selectedDeliveryStatus = _deliveryStatusList[0];
              _selectedPaymentStatus = _paymentStatusList[0];
              reset();
              fetchData();
              setState(() {});
            },
          ),
        ],
      ),
    );
  }
  Widget buildStatusTab({
    required String title,
    required bool isSelected,
    required VoidCallback onTap,
  }) {
    return GestureDetector(
      onTap: onTap,
      child: Container(
        margin: const EdgeInsets.only(right: 20),
        padding: const EdgeInsets.only(bottom: 0),
        decoration: BoxDecoration(
          border: Border(
            bottom: BorderSide(
              color: isSelected
                  ? MyTheme.accent_color
                  : Colors.transparent,
              width: 2,
            ),
          ),
        ),
        child: Text(
          title,
          style: TextStyle(
            color: isSelected
                ? MyTheme.accent_color
                : Colors.black87,
            fontSize: 13,
            fontWeight: isSelected
                ? FontWeight.w600
                : FontWeight.w400,
          ),
        ),
      ),
    );
  }

  buildAppBar(BuildContext context) {
    return PreferredSize(
      preferredSize: Size.fromHeight(115.0),
      child: AppBar(
        centerTitle: false,
        backgroundColor:  MyTheme.bgColour,
        scrolledUnderElevation: 0.0,
        automaticallyImplyLeading: false,
        actions: [Container()],
        elevation: 0.0,
        titleSpacing: 0,
        flexibleSpace: Padding(
          padding: const EdgeInsets.fromLTRB(0.0, 16.0, 0.0, 0.0),
          child: Column(
            children: [
              Padding(
                padding: MediaQuery.of(context).viewPadding.top > 30
                    ? const EdgeInsets.only(top: 36.0)
                    : const EdgeInsets.only(top: 14.0),
                child: buildTopAppBarContainer(),
              ),
              buildBottomAppBar(context),
            ],
          ),
        ),
      ),
    );
  }

  SizedBox buildTopAppBarContainer() {
    return SizedBox(
      child: Row(
        children: [
          Builder(
            builder: (context) => IconButton(
              padding: EdgeInsets.zero,
              icon: UsefulElements.backIcon(context),
              onPressed: () {
                if (widget.fromCheckout) {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return Main();
                      },
                    ),
                  );
                } else {
                  return Navigator.of(context).pop();
                }
              },
            ),
          ),
          Text(
            AppLocalizations.of(context)!.purchase_history_ucf,
            style: TextStyle(
              fontSize: 16,
              color: MyTheme.dark_font_grey,
              fontWeight: FontWeight.bold,
            ),
          ),
        ],
      ),
    );
  }

  buildOrderListList() {
    if (_isInitial && _orderList.isEmpty) {
      return SingleChildScrollView(
        child: ListView.builder(
          controller: _scrollController,
          itemCount: 10,
          scrollDirection: Axis.vertical,
          physics: NeverScrollableScrollPhysics(),
          shrinkWrap: true,
          itemBuilder: (context, index) {
            return Padding(
              padding: const EdgeInsets.symmetric(
                horizontal: 18.0,
                vertical: 14.0,
              ),
              child: Shimmer.fromColors(
                baseColor: MyTheme.shimmer_base,
                highlightColor: MyTheme.shimmer_highlighted,
                child: Container(
                  height: 75,
                  width: double.infinity,
                  color: Colors.white,
                ),
              ),
            );
          },
        ),
      );
    } else if (_orderList.isNotEmpty) {
      return RefreshIndicator(
        color: MyTheme.accent_color,
        backgroundColor: Colors.white,
        displacement: 0,
        onRefresh: _onRefresh,
        child: SingleChildScrollView(
          controller: _xcrollController,
          physics: const BouncingScrollPhysics(
            parent: AlwaysScrollableScrollPhysics(),
          ),
          child: ListView.separated(
            separatorBuilder: (context, index) => SizedBox(height: 14),
            padding: const EdgeInsets.only(
              left: 14,
              right: 14,
              top: 10,
              bottom: 0,
            ),
            itemCount: _orderList.length,
            scrollDirection: Axis.vertical,
            physics: NeverScrollableScrollPhysics(),
            shrinkWrap: true,
            itemBuilder: (context, index) {
              return GestureDetector(
                onTap: () {
                  Navigator.push(
                    context,
                    MaterialPageRoute(
                      builder: (context) {
                        return OrderDetails(id: _orderList[index].id);
                      },
                    ),
                  );
                },
                child: buildOrderListItemCard(index),
              );
            },
          ),
        ),
      );
    } else if (_totalData == 0) {
      return Center(
        child: Text(AppLocalizations.of(context)!.no_data_is_available),
      );
    } else {
      return Container();
    }
  }


  buildOrderListItemCard(int index) {
    Order order = _orderList[index];
    bool isExpandable = order.items != null && order.items!.length > 1;
    bool isExpanded = _expandedStates[index] ?? true;
    return Container(
      // decoration: BoxDecorations.buildBoxDecoration_1(),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [

          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: () {
              if (isExpandable) {
                setState(() {
                  _expandedStates[index] = !isExpanded;
                });
              }
            },
            child: Padding(
              padding: const EdgeInsets.all(8.0),
              child: Row(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [

                  // Shop Logo
                  Container(
                    width: 42,
                    height: 42,
                    decoration: BoxDecoration(
                      shape: BoxShape.circle,
                      color: Colors.grey[200],
                      border: Border.all(
                        color: Colors.grey[300]!,
                        width: 1,
                      ),
                    ),
                    child: ClipOval(
                      child: CachedNetworkImage(
                        imageUrl: order.shopLogo ?? "",
                        fit: BoxFit.cover,
                        errorWidget: (context, url, error) => Icon(
                          Icons.storefront,
                          size: 18,
                          color: MyTheme.font_grey,
                        ),
                      ),
                    ),
                  ),

                  const SizedBox(width: 10),

                  // Middle Content
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [

                        // Shop Name + Arrow
                        Row(
                          children: [
                            Expanded(
                              child: Text(
                                order.shopName ?? "Unknown Shop",
                                style: TextStyle(
                                  color: MyTheme.dark_font_grey,
                                  fontSize: 13,
                                  fontWeight: FontWeight.w600,
                                ),
                                maxLines: 1,
                                overflow: TextOverflow.ellipsis,
                              ),
                            ),

                            if (isExpandable)
                              Icon(
                                isExpanded
                                    ? Icons.keyboard_arrow_up
                                    : Icons.keyboard_arrow_down,
                                color: MyTheme.font_grey,
                                size: 18,
                              ),
                          ],
                        ),

                        const SizedBox(height: 6),

                        // Status + Date
                        Row(
                          children: [

                            // Delivery Status
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: order.deliveryStatus == "delivered"
                                    ? Colors.green[100]
                                    : Colors.grey[200],
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                order.deliveryStatusString ?? "",
                                style: TextStyle(
                                  color: order.deliveryStatus == "delivered"
                                      ? Colors.green[800]
                                      : MyTheme.dark_font_grey,
                                  fontSize: 10,
                                ),
                              ),
                            ),

                            const SizedBox(width: 4),

                            // Payment Status
                            Container(
                              padding: const EdgeInsets.symmetric(
                                horizontal: 6,
                                vertical: 2,
                              ),
                              decoration: BoxDecoration(
                                color: order.paymentStatus == "paid"
                                    ? Colors.green
                                    : Colors.red,
                                borderRadius: BorderRadius.circular(16),
                              ),
                              child: Text(
                                order.paymentStatusString ?? "",
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 10,
                                ),
                              ),
                            ),

                            const Spacer(),

                            // Date
                            Text(
                              order.date ?? "",
                              style: TextStyle(
                                color: MyTheme.font_grey,
                                fontSize: 11,
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
          ),

          //  Divider(height: 1, thickness: 1, color: MyTheme.light_grey),
          const SizedBox(height: 10),

          // Product Items List

          if (order.items != null && order.items!.isNotEmpty)
            ...((isExpanded || !isExpandable) ? order.items! : [order.items!.first]).map((item) {
              return Padding(
                  padding: EdgeInsets.only(
                      bottom: item == order.items!.last ? 0 : 25,
                      top: 10
                  ), // only item gap
                  child: GestureDetector(
                      behavior: HitTestBehavior.opaque,
                      onTap: () {
                        Navigator.push(
                          context,
                          MaterialPageRoute(
                            builder: (context) {
                              return OrderDetails(id: order.id);
                            },
                          ),
                        );
                      },

                      child: IntrinsicHeight(
                        child: Row(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [

                            // IMAGE
                            ClipRRect(
                              borderRadius: BorderRadius.circular(6),
                              child: CachedNetworkImage(
                                imageUrl: item.productThumbnailImage ?? "",
                                width: 80,
                                height: 80,
                                fit: BoxFit.cover,
                                placeholder: (context, url) => Container(
                                  width: 72,
                                  height: 72,
                                  color: Colors.grey[200],
                                ),
                                errorWidget: (context, url, error) => Container(
                                  width: 72,
                                  height: 72,
                                  color: Colors.grey[200],
                                  child: const Icon(
                                    Icons.image_not_supported,
                                    size: 18,
                                    color: Colors.grey,
                                  ),
                                ),
                              ),
                            ),

                            const SizedBox(width: 10),

                            // MIDDLE CONTENT
                            Expanded(
                              child: Column(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [

                                  // NAME
                                  Text(
                                    item.productName ?? "",
                                    maxLines: 2,
                                    overflow: TextOverflow.ellipsis,
                                    style: TextStyle(
                                      fontSize: 13,
                                      height: 1.2,
                                      color: MyTheme.dark_font_grey,
                                    ),
                                  ),

                                  const SizedBox(height: 6),

                                  // ATTRIBUTE
                                  Row(

                                      children: [

                                        if (item.attributes != null &&
                                            item.attributes!.isNotEmpty)
                                          Container(
                                            padding: const EdgeInsets.symmetric(
                                              horizontal: 6,
                                              vertical: 3,
                                            ),
                                            decoration: BoxDecoration(
                                              color: Colors.grey[200],
                                              borderRadius: BorderRadius.circular(4),
                                            ),
                                            child: Text(
                                              item.attributes!.join(" | "),
                                              style: TextStyle(
                                                fontSize: 10,
                                                color: Colors.grey[700],
                                              ),
                                            ),
                                          ),
                                        Expanded(child: SizedBox(),),
                                        Text(
                                          "Qty: ${item.qty ?? 0}",
                                          style: TextStyle(
                                            fontSize: 11,
                                            color: MyTheme.dark_font_grey,
                                          ),
                                        ),
                                      ]

                                  ),

                                  //  Spacer(),
                                  SizedBox(height: 5,),

                                  // PRICE

                                  Row(
                                    crossAxisAlignment: CrossAxisAlignment.end,
                                    children: [

                                      // PRICE
                                      Expanded(
                                        child: Text(
                                          //   item.price ?? "",
                                          convertPrice(item.price ?? ''),
                                          style: const TextStyle(
                                            color: Color(0xff1565C0),
                                            fontSize: 14,
                                            fontWeight: FontWeight.w700,
                                          ),
                                        ),
                                      ),

                                      // RIGHT BUTTONS
                                      Row(
                                        children: [


                                          GestureDetector(
                                            onTap: () async {
                                              Loading.show(context);

                                              var response = await OrderRepository().reOrder(id: order.id);

                                              Loading.close();

                                              Widget successWidget = SizedBox.shrink();

                                              if (response.successMsgs != null &&
                                                  response.successMsgs!.isNotEmpty) {
                                                successWidget = Container(
                                                  width: double.infinity,
                                                  padding: EdgeInsets.all(12),
                                                  margin: EdgeInsets.only(bottom: 12),
                                                  decoration: BoxDecoration(
                                                    color: Colors.green.withValues(alpha: 0.2),
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(
                                                      color: Colors.green.withValues(alpha: .3),
                                                    ),
                                                  ),
                                                  child: Row(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Icon(Icons.check_circle,
                                                          color: Colors.green, size: 20),
                                                      SizedBox(width: 10),
                                                      Expanded(
                                                        child: Text(
                                                          response.successMsgs!.join("\n"),
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            color: Colors.green[900],
                                                            height: 1.4,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              }

                                              Widget failedWidget = SizedBox.shrink();

                                              if (response.failedMsgs != null &&
                                                  response.failedMsgs!.isNotEmpty) {
                                                failedWidget = Container(
                                                  width: double.infinity,
                                                  padding: EdgeInsets.all(12),
                                                  decoration: BoxDecoration(
                                                    color: Colors.red.withValues(alpha: 0.08),
                                                    borderRadius: BorderRadius.circular(8),
                                                    border: Border.all(
                                                      color: Colors.red.withValues(alpha: 0.3),
                                                    ),
                                                  ),
                                                  child: Row(
                                                    crossAxisAlignment: CrossAxisAlignment.start,
                                                    children: [
                                                      Icon(Icons.error_outline,
                                                          color: Colors.red, size: 20),
                                                      SizedBox(width: 10),
                                                      Expanded(
                                                        child: Text(
                                                          response.failedMsgs!.join("\n"),
                                                          style: TextStyle(
                                                            fontSize: 13,
                                                            color: Colors.red[900],
                                                            height: 1.4,
                                                          ),
                                                        ),
                                                      ),
                                                    ],
                                                  ),
                                                );
                                              }

                                              if (!context.mounted) return;

                                              showDialog(
                                                context: context,
                                                builder: (_) {
                                                  return AlertDialog(
                                                    shape: RoundedRectangleBorder(
                                                      borderRadius: BorderRadius.circular(16),
                                                    ),
                                                    backgroundColor: Colors.white,
                                                    title: Row(
                                                      children: [
                                                        Icon(
                                                          Icons.info_outline,
                                                          color: MyTheme.accent_color,
                                                        ),
                                                        SizedBox(width: 10),
                                                        Text(
                                                          "Reorder Status",
                                                          style: TextStyle(
                                                            fontSize: 18,
                                                            fontWeight: FontWeight.bold,
                                                            color: MyTheme.dark_font_grey,
                                                          ),
                                                        ),
                                                      ],
                                                    ),
                                                    content: Column(
                                                      mainAxisSize: MainAxisSize.min,
                                                      crossAxisAlignment: CrossAxisAlignment.start,
                                                      children: [
                                                        successWidget,
                                                        failedWidget,
                                                      ],
                                                    ),
                                                    actions: [
                                                      TextButton(
                                                        onPressed: () {
                                                          if (Navigator.canPop(context)) {
                                                            Navigator.of(context, rootNavigator: true).pop();
                                                          }
                                                        },
                                                        child: Text(
                                                          "Close",
                                                          style: TextStyle(
                                                            color: MyTheme.font_grey,
                                                          ),
                                                        ),
                                                      ),

                                                      if (response.successMsgs != null &&
                                                          response.successMsgs!.isNotEmpty)
                                                        ElevatedButton(
                                                          style: ElevatedButton.styleFrom(
                                                            backgroundColor: MyTheme.accent_color,
                                                            elevation: 0,
                                                          ),
                                                          onPressed: () {
                                                            if (Navigator.canPop(context)) {
                                                              Navigator.of(context, rootNavigator: true).pop();
                                                            }

                                                            Navigator.push(
                                                              context,
                                                              MaterialPageRoute(
                                                                builder: (_) =>
                                                                    Cart(hasBottomnav: false),
                                                              ),
                                                            );
                                                          },
                                                          child: Text(
                                                            "Go to Cart",
                                                            style: TextStyle(color: Colors.white),
                                                          ),
                                                        ),
                                                    ],
                                                  );
                                                },
                                              );
                                            },
                                            child: Container(
                                              height: 25,
                                              padding: const EdgeInsets.symmetric(horizontal: 12),
                                              alignment: Alignment.center,
                                              decoration: BoxDecoration(
                                                color: Colors.white,
                                                borderRadius: BorderRadius.circular(16),
                                                border: Border.all(
                                                  color: Colors.grey.shade400,
                                                ),
                                              ),
                                              child: Text(
                                                "Reorder",
                                                style: TextStyle(
                                                  color: Colors.grey.shade700,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w500,
                                                ),
                                              ),
                                            ),
                                          ),

                                           SizedBox(width: 8),

                                          // REVIEW / REVIEWED
                                          GestureDetector(
                                            onTap: () {
                                              if (item.isReviewed != 1) {
                                                Navigator.push(
                                                  context,
                                                  MaterialPageRoute(
                                                    builder: (_) => ProductReviews(
                                                      id: item.productId,
                                                    ),
                                                  ),
                                                );
                                              }
                                            },
                                            child: Container(
                                              height: 25,
                                              padding: const EdgeInsets.symmetric(horizontal: 12),
                                              alignment: Alignment.center,

                                              decoration: BoxDecoration(
                                                borderRadius: .circular(16),
                                                color: item.isReviewed == 1
                                                    ? Colors.grey[500] // reviewed = dark gray
                                                    : Colors.grey[400], // not reviewed = light gray
                                              ),
                                              child: Text(
                                                item.isReviewed == 1
                                                    ? "Reviewed"
                                                    : "Review",
                                                style: TextStyle(
                                                  color: item.isReviewed == 1
                                                      ? Colors.white
                                                      : Colors.white,
                                                  fontSize: 11,
                                                  fontWeight: FontWeight.w600,
                                                ),
                                              ),
                                            ),
                                          ),
                                        ],
                                      ),
                                    ],
                                  )
                                ],
                              ),
                            ),


                          ],
                        ),
                      ))
              );
            }),


          if (isExpandable && !isExpanded)
            GestureDetector(
              behavior: HitTestBehavior.opaque,
              onTap: () {
                setState(() {
                  _expandedStates[index] = true;
                });
              },
              child: Padding(
                padding: const EdgeInsets.only(bottom: 8.0, top: 4.0),
                child: Center(
                  child: Text(
                    "+ ${order.items!.length - 1} more items",
                    style: TextStyle(
                      color: MyTheme.font_grey,
                      fontSize: 11,
                      fontWeight: FontWeight.w600,
                    ),
                  ),
                ),
              ),
            ),

          Padding(
            padding: const EdgeInsets.fromLTRB(14, 14, 0, 10),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Builder(
                    builder: (context) {
                      int totalQty = order.items?.fold(0, (sum, item) => sum! + (item.qty ?? 0)) ?? 0;

                      return Text.rich(
                        TextSpan(
                          text: "Total Amount ",
                          style: TextStyle(
                            color: MyTheme.dark_font_grey,
                            fontSize: 13,
                            fontWeight: FontWeight.w600,
                          ),
                          children: [
                            TextSpan(
                              text: "($totalQty ${totalQty > 1 ? 'Items' : 'Item'})",
                              style: TextStyle(
                                color: MyTheme.font_grey,
                                fontSize: 12,
                                fontWeight: FontWeight.normal,
                              ),
                            ),
                          ],
                        ),
                      );
                    }
                ),
                Text(
                  convertPrice(order.grandTotal ?? ''),
                  style: const TextStyle(
                    color: MyTheme.accent_color,
                    fontSize: 16,
                    fontWeight: FontWeight.w700,
                  ),
                ),
              ],
            ),
          ),
          Divider()
        ],
      ),
    );
  }

  Container buildPaymentStatusCheckContainer(String paymentStatus) {
    return Container(
      height: 16,
      width: 16,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16.0),
        color: paymentStatus == "paid" ? Colors.green : Colors.red,
      ),
      child: Padding(
        padding: const EdgeInsets.all(3),
        child: Icon(
          paymentStatus == "paid" ? Icons.check : Icons.check,
          color: Colors.white,
          size: 10,
        ),
      ),
    );
  }
}
