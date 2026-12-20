import 'dart:io';
import 'package:active_ecommerce_cms_demo_app/custom/toast_component.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_repo.dart';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_request_list.dart';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_request_shimmer.dart';
import 'package:cached_network_image/cached_network_image.dart';
import 'package:flutter/cupertino.dart';
import 'package:flutter/foundation.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../../helpers/main_helpers.dart';
import '../../l10n/app_localizations.dart';

class RefundReason {
  final int id;
  final String reason;
  RefundReason({required this.id, required this.reason});
  factory RefundReason.fromJson(Map<String, dynamic> json) =>
      RefundReason(id: json['id'], reason: json['reason']);
}

class PaymentInfo {
  final int id;
  final String paymentType;
  final String? bankName;
  final String? accountName;
  final String? accountNumber;
  final String? routingNumber;
  final String? paymentName;
  final String? paymentInstructions;

  PaymentInfo({
    required this.id,
    required this.paymentType,
    this.bankName,
    this.accountName,
    this.accountNumber,
    this.routingNumber,
    this.paymentName,
    this.paymentInstructions,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) => PaymentInfo(
    id: json['id'],
    paymentType: json['payment_type'] ?? '',
    bankName: json['bank_name'],
    accountName: json['account_name'],
    accountNumber: json['account_number'],
    routingNumber: json['routing_number'],
    paymentName: json['payment_name'],
    paymentInstructions: json['payment_instruction'],
  );

  String get displayLabel {
    List<String> parts = [];
    if (bankName != null && bankName!.isNotEmpty) {
      parts.add(bankName!.toUpperCase());
    }
    if (paymentName != null && paymentName!.isNotEmpty) parts.add(paymentName!);
    if (accountName != null && accountName!.isNotEmpty) parts.add(accountName!);
    if (accountNumber != null && accountNumber!.isNotEmpty) {
      parts.add(accountNumber!);
    }
    if (routingNumber != null && routingNumber!.isNotEmpty) {
      parts.add(routingNumber!);
    }
    return parts.join(', ');
  }

  String get maskedAccountNumber {
    if (accountNumber == null || accountNumber!.isEmpty) return '';
    final num = accountNumber!;
    if (num.length <= 4) return num;
    final last4 = num.substring(num.length - 4);
    return '**** **** **** $last4';
  }
}

class OfflinePayoutMethod {
  final int id;
  final String type;
  final String name;
  OfflinePayoutMethod({
    required this.id,
    required this.type,
    required this.name,
  });
  factory OfflinePayoutMethod.fromJson(Map<String, dynamic> json) =>
      OfflinePayoutMethod(
        id: json['id'],
        type: json['type'],
        name: json['name'],
      );
}

// ─── Main Screen ─────────────────────────────────────────────────────────────

class RefundRequestNew extends StatefulWidget {
  final int itemId;
  final String productName;
  final String productAmount;
  final String orderCode;
  final String productImage;

  const RefundRequestNew({
    super.key,
    required this.itemId,
    required this.productName,
    required this.productAmount,
    required this.orderCode,
    required this.productImage,
  });

  @override
  State<RefundRequestNew> createState() => _RefundRequestNewState();
}

class _RefundRequestNewState extends State<RefundRequestNew> {
  bool _loading = true;
  bool _isDropdownOpen = false;
  List<RefundReason> _reasons = [];
  RefundReason? _selectedReason;
  final TextEditingController _otherReasonController = TextEditingController();

  final List<File> _selectedImages = [];
  final ImagePicker _picker = ImagePicker();

  String _preferredChannel = 'wallet';

  List<PaymentInfo> _paymentInfoList = [];
  PaymentInfo? _selectedPaymentInfo;

  List<OfflinePayoutMethod> _offlinePayoutMethods = [];

  bool _submitting = false;

  @override
  void initState() {
    super.initState();
    _fetchInitialData();
  }

  @override
  void dispose() {
    _otherReasonController.dispose();
    super.dispose();
  }

  Future<void> _fetchInitialData() async {
    setState(() => _loading = true);
    await Future.wait([
      _fetchReasons(),
      _fetchPaymentInfoList(),
      _fetchOfflinePayoutMethods(),
    ]);
    setState(() => _loading = false);
  }

  Future<void> _fetchReasons() async {
    try {
      final response = await RefundRepo().getRefundReasons();
      _reasons = (response.data as List)
          .map((e) => RefundReason.fromJson(e))
          .toList();
    } catch (e) {
      if (kDebugMode) print('Error fetching reasons: $e');
    }
  }

  Future<void> _fetchPaymentInfoList() async {
    try {
      final response = await RefundRepo().getPaymentInfoList();
      _paymentInfoList = (response.data as List)
          .map((e) => PaymentInfo.fromJson(e))
          .toList();
      if (_paymentInfoList.isNotEmpty) {
        _selectedPaymentInfo = _paymentInfoList.first;
      }
    } catch (e) {
      if (kDebugMode) print('Error fetching payment info: $e');
    }
  }

  Future<void> _fetchOfflinePayoutMethods() async {
    try {
      final response = await RefundRepo().getOfflinePayoutMethods();
      _offlinePayoutMethods = (response.data as List)
          .map((e) => OfflinePayoutMethod.fromJson(e))
          .toList();
    } catch (e) {
      if (kDebugMode) print('Error fetching offline payout methods: $e');
    }
  }

  Future<void> _pickImage() async {
    if (_selectedImages.length >= 6) {
      ToastComponent.showDialog('Maximum 6 images allowed');
      return;
    }
    try {
      final int remining = 6 - _selectedImages.length;
      final List<XFile> pickedFile = await _picker.pickMultiImage(
        limit: remining,
        imageQuality: 100,
        maxWidth: 800,
        maxHeight: 800,
      );

      if (pickedFile.isNotEmpty) {
        setState(() {
          for (final f in pickedFile) {
            if (_selectedImages.length < 6) {
              _selectedImages.add(File(f.path));
            }
          }
        });

        //Total Size
        double totalSizeInMB = 0;
        for (File file in _selectedImages) {
          int bytes = await file.length();
          totalSizeInMB += (bytes / (1024 * 1024));
        }

        if (kDebugMode) {
          print('Total Selected Images: ${_selectedImages.length}');
          print('Total File Size: ${totalSizeInMB.toStringAsFixed(2)} MB');
        }
        // -------------------------------------
      }
    } catch (e) {
      if (kDebugMode) print('Image pick error: $e');
    }
  }

  void _removeImage(int index) {
    setState(() => _selectedImages.removeAt(index));
  }

  Future<void> _submit() async {
    if (_selectedReason == null) {
      ToastComponent.showDialog('Please select a refund reason');
      return;
    }
    if (_selectedReason!.reason.toLowerCase() == 'others' &&
        _otherReasonController.text.trim().isEmpty) {
      ToastComponent.showDialog('Please write your reason');
      return;
    }
    if (_preferredChannel == 'offline' && _selectedPaymentInfo == null) {
      ToastComponent.showDialog('Please select payment information');
      return;
    }

    setState(() => _submitting = true);

    try {
      final bool isOthers = _selectedReason!.reason.toLowerCase() == 'others';

      final String reasonValue = isOthers
          ? _otherReasonController.text.trim()
          : _selectedReason!.id.toString();

      var response = await RefundRepo().sendRefundRequestNew(
        id: widget.itemId,
        reasonId: _selectedReason!.id,
        reason: reasonValue,
        preferredChannel: _preferredChannel,
        paymentInfoId: _selectedPaymentInfo?.id,
        images: _selectedImages,
      );

      if (!mounted) return;

      if (response.result == true) {
        ToastComponent.showDialog(response.message ?? 'Refund request sent');
        Navigator.of(context).pushAndRemoveUntil(
          MaterialPageRoute(builder: (context) => const RefundRequestList()),
          (route) => route.isFirst,
        );
      } else {
        ToastComponent.showDialog(response.message ?? 'Something went wrong');
      }
    } catch (e) {
      ToastComponent.showDialog('Failed to send request');
    } finally {
      if (mounted) setState(() => _submitting = false);
    }
  }

  void _showEditPaymentInfoDialog(PaymentInfo info) async {
    PaymentInfo? updatedInfo;

    await showDialog(
      context: context,
      useRootNavigator: true,
      barrierDismissible: true,
      builder: (dialogContext) => _EditPaymentInfoDialog(
        paymentInfo: info,
        offlinePayoutMethods: _offlinePayoutMethods,
        onUpdated: (result) {
          updatedInfo = result;
          Navigator.of(dialogContext, rootNavigator: true).pop();
        },
      ),
    );

    if (updatedInfo != null && mounted) {
      setState(() {
        final idx = _paymentInfoList.indexWhere((p) => p.id == updatedInfo!.id);
        if (idx != -1) _paymentInfoList[idx] = updatedInfo!;
        if (_selectedPaymentInfo?.id == updatedInfo!.id) {
          _selectedPaymentInfo = updatedInfo;
        }
      });
      ToastComponent.showDialog('Payment info updated successfully');
    }
  }

  void _showAddPaymentInfoDialog() {
    showDialog(
      context: context,
      builder: (_) => _AddPaymentInfoDialog(
        offlinePayoutMethods: _offlinePayoutMethods,
        onSaved: (newInfo) {
          setState(() {
            _paymentInfoList.add(newInfo);
            _selectedPaymentInfo = newInfo;
          });
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Directionality(
      textDirection: app_language_rtl.$!
          ? TextDirection.rtl
          : TextDirection.ltr,
      child: Scaffold(
        backgroundColor: const Color(0xFFF5F6FA),
        appBar: _buildAppBar(),
        bottomNavigationBar: _loading
            ? null
            : Container(
                color: Colors.white,
                padding: EdgeInsets.only(
                  left: 16,
                  right: 16,
                  top: 12,
                  bottom: MediaQuery.of(context).padding.bottom + 12,
                ),
                child: _buildSubmitButton(),
              ),
        body: _loading
            ? const RefundRequestShimmer()
            : RefreshIndicator(
                color: MyTheme.accent_color,
                backgroundColor: MyTheme.white,
                onRefresh: () async {
                  await _fetchInitialData();
                },
                child: SingleChildScrollView(
                  physics: const AlwaysScrollableScrollPhysics(),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 16,
                  ),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      _buildProductCard(),
                      const SizedBox(height: 10),
                      _buildReasonSection(),

                      const SizedBox(height: 10),
                      _buildImageSection(),
                      const SizedBox(height: 10),
                      _buildPreferredChannelSection(),
                      if (_preferredChannel == 'offline') ...[
                        const SizedBox(height: 10),
                        _buildPaymentInfoSection(),
                      ],
                      const SizedBox(height: 16),
                    ],
                  ),
                ),
              ),
      ),
    );
  }

  AppBar _buildAppBar() {
    return AppBar(
      scrolledUnderElevation: 0,
      backgroundColor: Colors.white,
      leading: IconButton(
        icon: Icon(CupertinoIcons.arrow_left, color: MyTheme.dark_grey),
        onPressed: () => Navigator.of(context).pop(),
      ),
      title: Text(
        AppLocalizations.of(context)!.refund_requests_ucf,
        style: TextStyle(
          fontSize: 16,
          color: MyTheme.dark_font_grey,
          fontWeight: FontWeight.bold,
        ),
      ),
      elevation: 0,
      titleSpacing: 0,
    );
  }

  Widget _buildProductCard() {
    return Container(
      padding: const EdgeInsets.all(12),
      decoration: BoxDecoration(
        color: Colors.white,
        borderRadius: BorderRadius.circular(10),
        border: Border.all(color: Colors.grey.shade200),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Row(
            children: [
              Container(
                width: 70,
                height: 70,
                decoration: BoxDecoration(
                  borderRadius: BorderRadius.circular(8),
                ),
                child: ClipRRect(
                  borderRadius: BorderRadius.circular(8),
                  child: CachedNetworkImage(
                    imageUrl: widget.productImage,
                    fit: BoxFit.cover,
                    placeholder: (context, url) => Container(
                      color: Colors.grey.shade100,
                      child: const Center(
                        child: SizedBox(
                          height: 20,
                          width: 20,
                          child: CircularProgressIndicator(strokeWidth: 2),
                        ),
                      ),
                    ),
                    errorWidget: (context, url, error) => Container(
                      color: Colors.grey.shade100,
                      child: Icon(
                        Icons.image_not_supported,
                        color: Colors.grey.shade400,
                      ),
                    ),
                  ),
                ),
              ),
              const SizedBox(width: 12),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      widget.productName,
                      maxLines: 2,
                      overflow: TextOverflow.ellipsis,
                      style: TextStyle(
                        fontSize: 13,
                        fontWeight: FontWeight.w600,
                        color: MyTheme.dark_font_grey,
                      ),
                    ),
                    const SizedBox(height: 4),

                    RichText(
                      text: TextSpan(
                        children: [
                          TextSpan(
                            text:
                                ' ${AppLocalizations.of(context)!.amount_ucf} :',
                            style: TextStyle(
                              color: MyTheme.font_grey,
                              fontSize: 13,
                            ),
                          ),
                          TextSpan(
                            text: convertPrice(widget.productAmount),
                            style: TextStyle(
                              color: MyTheme.accent_color,
                              fontSize: 13,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                    ),
                  ],
                ),
              ),
            ],
          ),
          const SizedBox(height: 8),
          RichText(
            text: TextSpan(
              children: [
                TextSpan(
                  text: '${AppLocalizations.of(context)!.order_code_ucf} : ',
                  style: TextStyle(color: MyTheme.accent_color, fontSize: 13),
                ),
                TextSpan(
                  text: widget.orderCode,
                  style: TextStyle(
                    color: MyTheme.accent_color,
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                  ),
                ),
              ],
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildReasonSection() {
    final isOthers =
        _selectedReason != null &&
        _selectedReason!.reason.toLowerCase() == 'others';

    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.refund_reasons_ucf,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: MyTheme.dark_font_grey,
          ),
        ),
        const SizedBox(height: 8),

        GestureDetector(
          onTap: () {
            setState(() {
              _isDropdownOpen = !_isDropdownOpen;
            });
          },
          child: AnimatedContainer(
            duration: const Duration(milliseconds: 200),
            padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 14),
            decoration: BoxDecoration(
              color: Colors.white,
              border: Border.all(color: Colors.grey.shade300),

              borderRadius: _isDropdownOpen
                  ? const BorderRadius.vertical(top: Radius.circular(8))
                  : BorderRadius.circular(8),
            ),
            child: Row(
              mainAxisAlignment: MainAxisAlignment.spaceBetween,
              children: [
                Text(
                  _selectedReason?.reason ??
                      AppLocalizations.of(context)!.select_a_reason_ucf,
                  style: TextStyle(
                    color: _selectedReason != null
                        ? MyTheme.dark_font_grey
                        : MyTheme.font_grey,
                    fontSize: 14,
                  ),
                ),
                Icon(
                  _isDropdownOpen
                      ? Icons.keyboard_arrow_up
                      : Icons.keyboard_arrow_down,
                  color: MyTheme.font_grey,
                ),
              ],
            ),
          ),
        ),

        AnimatedSize(
          duration: const Duration(milliseconds: 300),
          curve: Curves.easeInOut,
          alignment: Alignment.topCenter,
          child: _isDropdownOpen
              ? Container(
                  constraints: const BoxConstraints(maxHeight: 200),
                  clipBehavior: Clip.antiAlias,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    border: Border(
                      left: BorderSide(color: Colors.grey.shade300),
                      right: BorderSide(color: Colors.grey.shade300),
                      bottom: BorderSide(color: Colors.grey.shade300),
                    ),

                    borderRadius: const BorderRadius.vertical(
                      bottom: Radius.circular(8),
                    ),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withValues(alpha: 0.05),
                        blurRadius: 10,
                        offset: const Offset(0, 5),
                      ),
                    ],
                  ),
                  child: ListView(
                    padding: EdgeInsets.zero,
                    shrinkWrap: true,
                    children: [
                      ..._reasons.map((r) => _buildDropdownItem(r)),
                      _buildDropdownItem(RefundReason(id: 0, reason: 'Others')),
                    ],
                  ),
                )
              : const SizedBox.shrink(),
        ),
        if (isOthers) ...[
          const SizedBox(height: 16),
          TextField(
            controller: _otherReasonController,
            maxLines: 4,
            maxLength: 120,
            keyboardType: TextInputType.multiline,
            decoration: InputDecoration(
              hintText: AppLocalizations.of(context)!.write_your_reason_ucf,
              hintStyle: TextStyle(color: MyTheme.textfield_grey, fontSize: 13),
              contentPadding: const EdgeInsets.all(12),
              filled: true,
              fillColor: Colors.white,
              border: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              enabledBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: Colors.grey.shade300),
              ),
              focusedBorder: OutlineInputBorder(
                borderRadius: BorderRadius.circular(8),
                borderSide: BorderSide(color: MyTheme.accent_color),
              ),
              counterText: AppLocalizations.of(context)!.max_120_character_ucf,
              counterStyle: TextStyle(color: MyTheme.font_grey, fontSize: 11),
            ),
          ),
        ],
      ],
    );
  }

  Widget _buildDropdownItem(RefundReason reason) {
    final isSelected = _selectedReason?.reason == reason.reason;

    return InkWell(
      onTap: () {
        setState(() {
          _selectedReason = reason;
          _isDropdownOpen = false;
          if (reason.reason.toLowerCase() != 'others') {
            _otherReasonController.clear();
          }
        });
      },
      child: Container(
        padding: const EdgeInsets.symmetric(horizontal: 12, vertical: 12),
        decoration: BoxDecoration(
          color: isSelected ? Colors.grey.shade50 : Colors.white,
          border: Border(bottom: BorderSide(color: Colors.grey.shade100)),
        ),
        child: Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Text(
              reason.reason,
              style: TextStyle(
                fontSize: 14,
                color: isSelected
                    ? MyTheme.accent_color
                    : MyTheme.dark_font_grey,
                fontWeight: isSelected ? FontWeight.w600 : FontWeight.normal,
              ),
            ),
            if (isSelected)
              Icon(Icons.check, color: MyTheme.accent_color, size: 18),
          ],
        ),
      ),
    );
  }

  Widget _buildImageSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Row(
          mainAxisAlignment: MainAxisAlignment.spaceBetween,
          children: [
            Row(
              children: [
                Text(
                  AppLocalizations.of(context)!.images_ucf,
                  style: TextStyle(
                    fontSize: 13,
                    fontWeight: FontWeight.w600,
                    color: MyTheme.dark_font_grey,
                  ),
                ),
                Text(
                  AppLocalizations.of(context)!.max_6_files_ucf,
                  style: TextStyle(fontSize: 12, color: MyTheme.font_grey),
                ),
              ],
            ),
            Text(
              '${_selectedImages.length} / 6',
              style: TextStyle(fontSize: 12, color: MyTheme.font_grey),
            ),
          ],
        ),
        const SizedBox(height: 10),
        Wrap(
          spacing: 10,
          runSpacing: 10,
          children: [
            if (_selectedImages.length < 6)
              GestureDetector(
                onTap: _pickImage,
                child: Container(
                  width: 90,
                  height: 90,
                  decoration: BoxDecoration(
                    color: Colors.white,
                    borderRadius: BorderRadius.circular(10),
                    border: Border.all(color: Colors.grey.shade300, width: 1.5),
                  ),
                  child: Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      Icon(
                        Icons.add_photo_alternate_outlined,
                        size: 28,
                        color: Colors.grey.shade400,
                      ),
                      const SizedBox(height: 4),
                      Text(
                        AppLocalizations.of(context)!.update_ucf,
                        style: TextStyle(
                          fontSize: 11,
                          color: Colors.grey.shade400,
                          fontWeight: FontWeight.w500,
                          letterSpacing: 0.5,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ...List.generate(
              (2 - _selectedImages.length).clamp(0, 2),
              (i) => Container(
                width: 90,
                height: 90,
                decoration: BoxDecoration(
                  color: Colors.grey.shade100,
                  borderRadius: BorderRadius.circular(10),
                  border: Border.all(color: Colors.grey.shade200),
                ),
              ),
            ),
            ..._selectedImages.asMap().entries.map((entry) {
              final index = entry.key;
              final file = entry.value;
              return Stack(
                children: [
                  Container(
                    width: 90,
                    height: 90,
                    decoration: BoxDecoration(
                      borderRadius: BorderRadius.circular(10),
                      border: Border.all(color: Colors.grey.shade200),
                      image: DecorationImage(
                        image: FileImage(file),
                        fit: BoxFit.cover,
                      ),
                    ),
                  ),
                  Positioned(
                    top: 4,
                    right: 4,
                    child: GestureDetector(
                      onTap: () => _removeImage(index),
                      child: Container(
                        width: 20,
                        height: 20,
                        decoration: const BoxDecoration(
                          color: Colors.red,
                          shape: BoxShape.circle,
                        ),
                        child: const Icon(
                          Icons.close,
                          color: Colors.white,
                          size: 12,
                        ),
                      ),
                    ),
                  ),
                ],
              );
            }),
          ],
        ),
      ],
    );
  }

  Widget _buildPreferredChannelSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.preferred_channel_ucf,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: MyTheme.dark_font_grey,
          ),
        ),
        const SizedBox(height: 10),
        Row(
          children: [
            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () => setState(() => _preferredChannel = 'wallet'),
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: _preferredChannel == 'wallet'
                        ? const Color(0xFFEEF0FA)
                        : Colors.white,
                    border: Border.all(
                      color: _preferredChannel == 'wallet'
                          ? MyTheme.accent_color
                          : Colors.grey.shade300,
                      width: _preferredChannel == 'wallet' ? 1.5 : 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.account_balance_wallet_outlined,
                        color: _preferredChannel == 'wallet'
                            ? MyTheme.accent_color
                            : Colors.grey.shade500,
                        size: 26,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppLocalizations.of(context)!.wallet_ucf,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _preferredChannel == 'wallet'
                              ? MyTheme.accent_color
                              : MyTheme.dark_font_grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
            const SizedBox(width: 12),

            Expanded(
              child: GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() => _preferredChannel = 'offline');
                },
                child: Container(
                  padding: const EdgeInsets.symmetric(vertical: 16),
                  decoration: BoxDecoration(
                    color: _preferredChannel == 'offline'
                        ? const Color(0xFFEEF0FA)
                        : Colors.white,
                    border: Border.all(
                      color: _preferredChannel == 'offline'
                          ? MyTheme.accent_color
                          : Colors.grey.shade300,
                      width: _preferredChannel == 'offline' ? 1.5 : 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Column(
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Icon(
                        Icons.payment_outlined,
                        color: _preferredChannel == 'offline'
                            ? MyTheme.accent_color
                            : Colors.grey.shade500,
                        size: 26,
                      ),
                      const SizedBox(height: 6),
                      Text(
                        AppLocalizations.of(context)!.offline_ucf,
                        style: TextStyle(
                          fontSize: 14,
                          fontWeight: FontWeight.w600,
                          color: _preferredChannel == 'offline'
                              ? MyTheme.accent_color
                              : MyTheme.dark_font_grey,
                        ),
                      ),
                    ],
                  ),
                ),
              ),
            ),
          ],
        ),
      ],
    );
  }

  Widget _buildPaymentInfoSection() {
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(
          AppLocalizations.of(context)!.payment_information_ucf,
          style: TextStyle(
            fontSize: 13,
            fontWeight: FontWeight.w600,
            color: MyTheme.dark_font_grey,
          ),
        ),
        const SizedBox(height: 10),
        if (_paymentInfoList.isNotEmpty)
          Column(
            children: _paymentInfoList.take(2).map((info) {
              final bool isBank =
                  info.paymentType == 'bank_transfer' ||
                  (info.bankName != null && info.bankName!.isNotEmpty);

              final bool isSelected = _selectedPaymentInfo?.id == info.id;

              return GestureDetector(
                behavior: HitTestBehavior.opaque,
                onTap: () {
                  setState(() => _selectedPaymentInfo = info);
                },
                child: Container(
                  margin: const EdgeInsets.only(bottom: 10),
                  padding: const EdgeInsets.symmetric(
                    horizontal: 14,
                    vertical: 12,
                  ),
                  decoration: BoxDecoration(
                    color: isSelected ? const Color(0xFFEEF0FA) : Colors.white,
                    border: Border.all(
                      color: isSelected
                          ? MyTheme.accent_color
                          : Colors.grey.shade200,
                      width: isSelected ? 1.5 : 1,
                    ),
                    borderRadius: BorderRadius.circular(12),
                  ),
                  child: Row(
                    children: [
                      Container(
                        width: 40,
                        height: 40,
                        decoration: BoxDecoration(
                          color: isSelected
                              ? MyTheme.accent_color.withValues(alpha: 0.15)
                              : const Color(0xFFEEF0FA),
                          borderRadius: BorderRadius.circular(8),
                        ),
                        child: Icon(
                          isBank
                              ? Icons.account_balance_outlined
                              : Icons.payment_outlined,
                          color: MyTheme.accent_color,
                          size: 20,
                        ),
                      ),
                      const SizedBox(width: 12),
                      Expanded(
                        child: Column(
                          crossAxisAlignment: CrossAxisAlignment.start,
                          children: [
                            Text(
                              info.bankName?.toUpperCase() ??
                                  info.paymentName ??
                                  '',
                              style: TextStyle(
                                fontSize: 12,
                                fontWeight: FontWeight.bold,

                                color: isSelected
                                    ? MyTheme.accent_color
                                    : const Color(0xFF1A1A2E),
                              ),
                            ),
                            const SizedBox(height: 2),
                            Text(
                              info.accountNumber != null &&
                                      info.accountNumber!.isNotEmpty
                                  ? info.maskedAccountNumber
                                  : (info.paymentInstructions?.isNotEmpty ==
                                            true
                                        ? info.paymentInstructions!
                                        : 'Select to add details'),
                              style: TextStyle(
                                fontSize: 12,
                                color: MyTheme.font_grey,
                              ),
                            ),
                          ],
                        ),
                      ),
                      const SizedBox(width: 8),

                      GestureDetector(
                        behavior: HitTestBehavior.opaque,
                        onTap: () => _showEditPaymentInfoDialog(info),
                        child: Text(
                          AppLocalizations.of(context)!.change_ucf,
                          style: TextStyle(
                            fontSize: 13,
                            color: MyTheme.accent_color,
                            fontWeight: FontWeight.w500,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              );
            }).toList(),
          ),
        if (_paymentInfoList.length < 2)
          GestureDetector(
            behavior: HitTestBehavior.opaque,
            onTap: _showAddPaymentInfoDialog,
            child: Container(
              padding: const EdgeInsets.symmetric(vertical: 12, horizontal: 16),
              decoration: BoxDecoration(
                border: Border.all(color: Colors.grey.shade300),
                borderRadius: BorderRadius.circular(24),
              ),
              child: Row(
                mainAxisSize: MainAxisSize.min,
                children: [
                  Icon(Icons.add, size: 18, color: MyTheme.font_grey),
                  const SizedBox(width: 6),
                  Text(
                    AppLocalizations.of(
                      context,
                    )!.add_new_payment_information_ucf,
                    style: TextStyle(
                      fontSize: 14,
                      color: MyTheme.accent_color,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                ],
              ),
            ),
          ),
      ],
    );
  }

  Widget _buildSubmitButton() {
    return SizedBox(
      width: double.infinity,
      child: ElevatedButton.icon(
        onPressed: _submitting ? null : _submit,
        icon: _submitting
            ? const SizedBox.shrink()
            : const Icon(Icons.send, color: Colors.white, size: 18),
        label: _submitting
            ? const SizedBox(
                height: 20,
                width: 20,
                child: CircularProgressIndicator(
                  color: Colors.white,
                  strokeWidth: 2,
                ),
              )
            : Text(
                AppLocalizations.of(context)!.send_request_ucf,
                style: TextStyle(
                  color: Colors.white,
                  fontSize: 16,
                  fontWeight: FontWeight.w600,
                ),
              ),
        style: ElevatedButton.styleFrom(
          backgroundColor: MyTheme.accent_color,
          padding: const EdgeInsets.symmetric(vertical: 16),
          shape: RoundedRectangleBorder(
            borderRadius: BorderRadius.circular(10),
          ),
          elevation: 0,
        ),
      ),
    );
  }
}

// ─── Edit Payment Info Dialog ─────────────────────────────────────────────────

class _EditPaymentInfoDialog extends StatefulWidget {
  final PaymentInfo paymentInfo;
  final List<OfflinePayoutMethod> offlinePayoutMethods;
  final Function(PaymentInfo) onUpdated;

  const _EditPaymentInfoDialog({
    required this.paymentInfo,
    required this.offlinePayoutMethods,
    required this.onUpdated,
  });

  @override
  State<_EditPaymentInfoDialog> createState() => _EditPaymentInfoDialogState();
}

class _EditPaymentInfoDialogState extends State<_EditPaymentInfoDialog> {
  late String _selectedType;
  OfflinePayoutMethod? _selectedBank;
  bool _isOtherBank = false;
  OfflinePayoutMethod? _selectedOtherMethod;
  bool _isOtherPaymentMethod = false;

  late final TextEditingController _otherBankNameController;
  late final TextEditingController _accountNameController;
  late final TextEditingController _accountNumberController;
  late final TextEditingController _routingNumberController;
  late final TextEditingController _paymentNameController;
  late final TextEditingController _paymentInstructionsController;

  bool _saving = false;

  List<OfflinePayoutMethod> get _bankOptions => widget.offlinePayoutMethods
      .where((m) => m.type == 'bank_payment')
      .toList();

  List<OfflinePayoutMethod> get _otherOptions =>
      widget.offlinePayoutMethods.where((m) => m.type == 'others').toList();

  @override
  void initState() {
    super.initState();
    final info = widget.paymentInfo;

    _selectedType = (info.paymentType == 'bank_transfer')
        ? 'bank_transfer'
        : 'others';

    if (_selectedType == 'bank_transfer' && info.bankName != null) {
      if (info.bankName == 'other_bank') {
        _isOtherBank = true;
      } else {
        final match = _bankOptions
            .where(
              (b) =>
                  b.name.toLowerCase().replaceAll(' ', '_') ==
                  info.bankName!.toLowerCase(),
            )
            .toList();
        if (match.isNotEmpty) {
          _selectedBank = match.first;
        } else {
          final matchByName = _bankOptions
              .where(
                (b) => b.name.toLowerCase() == info.bankName!.toLowerCase(),
              )
              .toList();
          if (matchByName.isNotEmpty) _selectedBank = matchByName.first;
        }
      }
    }

    if (_selectedType == 'others' &&
        info.paymentName != null &&
        info.paymentName!.isNotEmpty) {
      final match = _otherOptions
          .where((m) => m.name.toLowerCase() == info.paymentName!.toLowerCase())
          .toList();
      if (match.isNotEmpty) {
        _selectedOtherMethod = match.first;
      } else {
        _isOtherPaymentMethod = true;
      }
    }

    _otherBankNameController = TextEditingController();
    _accountNameController = TextEditingController(
      text: info.accountName ?? '',
    );
    _accountNumberController = TextEditingController(
      text: info.accountNumber ?? '',
    );
    _routingNumberController = TextEditingController(
      text: info.routingNumber ?? '',
    );
    _paymentNameController = TextEditingController(
      text: info.paymentName ?? '',
    );
    _paymentInstructionsController = TextEditingController(
      text: info.paymentInstructions ?? '',
    );
  }

  @override
  void dispose() {
    _otherBankNameController.dispose();
    _accountNameController.dispose();
    _accountNumberController.dispose();
    _routingNumberController.dispose();
    _paymentNameController.dispose();
    _paymentInstructionsController.dispose();
    super.dispose();
  }

  Future<void> _update() async {
    setState(() => _saving = true);

    if (_selectedType == 'bank_transfer') {
      if (_selectedBank == null && !_isOtherBank) {
        ToastComponent.showDialog('Please select a bank');
        setState(() => _saving = false);
        return;
      }
    } else {
      if (_selectedOtherMethod == null && !_isOtherPaymentMethod) {
        ToastComponent.showDialog('Please select a payment name');
        setState(() => _saving = false);
        return;
      }
    }

    final Map<String, dynamic> body = {
      'id': widget.paymentInfo.id,
      'payment_type': _selectedType,
      'bank_name': _selectedType == 'bank_transfer'
          ? (_isOtherBank
                ? 'other_bank'
                : (_selectedBank?.name.toLowerCase().replaceAll(' ', '_') ??
                      ''))
          : '',
      'other_bank_name': (_isOtherBank && _selectedType == 'bank_transfer')
          ? _otherBankNameController.text.trim()
          : '',
      'account_name': _selectedType == 'bank_transfer'
          ? _accountNameController.text.trim()
          : '',
      'account_number': _selectedType == 'bank_transfer'
          ? _accountNumberController.text.trim()
          : '',
      'routing_number': _selectedType == 'bank_transfer'
          ? _routingNumberController.text.trim()
          : '',
      'payment_name': _selectedType == 'others'
          ? (_isOtherPaymentMethod
                ? _paymentNameController.text.trim()
                : _selectedOtherMethod?.name ?? '')
          : '',
      'other_payment_method': '',
      'payment_instructions': _selectedType == 'others'
          ? _paymentInstructionsController.text.trim()
          : '',
    };

    try {
      final response = await RefundRepo().updatePaymentInfo(body: body);

      if (!mounted) return;

      if (response.result == true) {
        final updatedInfo = PaymentInfo(
          id: widget.paymentInfo.id,
          paymentType: _selectedType,
          bankName: _selectedType == 'bank_transfer'
              ? (_isOtherBank ? 'other_bank' : _selectedBank?.name)
              : null,
          accountName: _selectedType == 'bank_transfer'
              ? _accountNameController.text.trim()
              : null,
          accountNumber: _selectedType == 'bank_transfer'
              ? _accountNumberController.text.trim()
              : null,
          routingNumber: _selectedType == 'bank_transfer'
              ? _routingNumberController.text.trim()
              : null,
          paymentName: _selectedType == 'others'
              ? (_isOtherPaymentMethod
                    ? _paymentNameController.text.trim()
                    : _selectedOtherMethod?.name)
              : null,
          paymentInstructions: _selectedType == 'others'
              ? _paymentInstructionsController.text.trim()
              : null,
        );

        widget.onUpdated(updatedInfo);
      } else {
        ToastComponent.showDialog(response.message ?? 'Failed to update');
      }
    } catch (e) {
      ToastComponent.showDialog('Error updating payment info');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    'Update Payment Information',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: MyTheme.dark_font_grey,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(
                      Icons.close,
                      color: MyTheme.font_grey,
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 4),
              Text(
                'Your saved details are pre-filled below. Edit and tap Update to save changes.',
                style: TextStyle(fontSize: 12, color: MyTheme.font_grey),
              ),
              const SizedBox(height: 20),

              _buildLabel(
                AppLocalizations.of(context)!.type_ucf,
                required: true,
              ),
              const SizedBox(height: 6),
              _buildDropdown<String>(
                value: _selectedType,
                hint: AppLocalizations.of(context)!.select_payment_type_ucf,
                items: [
                  DropdownMenuItem(
                    value: 'bank_transfer',
                    child: Text(
                      AppLocalizations.of(context)!.bank_transfer_ucf,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'others',
                    child: Text(AppLocalizations.of(context)!.others_ucf),
                  ),
                ],
                onChanged: (v) {
                  setState(() {
                    _selectedType = v!;
                    _selectedBank = null;
                    _isOtherBank = false;
                    _selectedOtherMethod = null;
                    _isOtherPaymentMethod = false;
                    _otherBankNameController.clear();
                    _paymentNameController.clear();
                  });
                },
              ),
              const SizedBox(height: 14),

              if (_selectedType == 'bank_transfer') ...[
                _buildLabel('Bank Name', required: true),
                const SizedBox(height: 6),
                _buildDropdown<String>(
                  value: _isOtherBank ? 'others' : _selectedBank?.name,
                  hint: 'Select Bank',
                  items: [
                    ..._bankOptions.map(
                      (b) => DropdownMenuItem(
                        value: b.name,
                        child: Text(b.name.toUpperCase()),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'others',
                      child: Text(AppLocalizations.of(context)!.others_ucf),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() {
                      if (v == 'others') {
                        _isOtherBank = true;
                        _selectedBank = null;
                      } else {
                        _isOtherBank = false;
                        _selectedBank = _bankOptions.firstWhere(
                          (b) => b.name == v,
                        );
                      }
                    });
                  },
                ),
                if (_isOtherBank) ...[
                  const SizedBox(height: 10),
                  _buildTextField(
                    controller: _otherBankNameController,
                    hint: AppLocalizations.of(context)!.enter_bank_name_ucf,
                  ),
                ],
                const SizedBox(height: 12),
                _buildLabel(
                  AppLocalizations.of(context)!.account_name_ucf,
                  required: true,
                ),
                const SizedBox(height: 6),
                _buildTextField(controller: _accountNameController),
                const SizedBox(height: 12),
                _buildLabel(
                  AppLocalizations.of(context)!.account_number_ucf,
                  required: true,
                ),
                const SizedBox(height: 6),
                _buildTextField(
                  controller: _accountNumberController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _buildLabel(
                  AppLocalizations.of(context)!.routing_number_ucf,
                  required: true,
                ),
                const SizedBox(height: 6),
                _buildTextField(
                  controller: _routingNumberController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
              ],
              if (_selectedType == 'others') ...[
                _buildLabel(
                  AppLocalizations.of(context)!.enter_payment_name_ucf,
                  required: true,
                ),
                const SizedBox(height: 6),
                _buildDropdown<String>(
                  value: _isOtherPaymentMethod
                      ? 'others'
                      : _selectedOtherMethod?.name,
                  hint: AppLocalizations.of(context)!.name_ucf,
                  items: [
                    ..._otherOptions.map(
                      (m) =>
                          DropdownMenuItem(value: m.name, child: Text(m.name)),
                    ),
                    DropdownMenuItem(
                      value: 'others',
                      child: Text(AppLocalizations.of(context)!.others_ucf),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() {
                      if (v == 'others') {
                        _isOtherPaymentMethod = true;
                        _selectedOtherMethod = null;
                      } else {
                        _isOtherPaymentMethod = false;
                        _selectedOtherMethod = _otherOptions.firstWhere(
                          (m) => m.name == v,
                        );
                      }
                    });
                  },
                ),
                if (_isOtherPaymentMethod) ...[
                  const SizedBox(height: 10),
                  _buildTextField(
                    controller: _paymentNameController,
                    hint: AppLocalizations.of(context)!.enter_payment_name_ucf,
                  ),
                ],
                const SizedBox(height: 12),
                _buildLabel(
                  AppLocalizations.of(context)!.payment_instructions_ucf,
                  required: true,
                ),
                const SizedBox(height: 6),
                _buildTextField(
                  controller: _paymentInstructionsController,
                  maxLines: 3,
                ),
                const SizedBox(height: 20),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _update,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyTheme.accent_color,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          AppLocalizations.of(context)!.update_ucf,
                          style: TextStyle(color: Colors.white, fontSize: 15),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool required = false}) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: MyTheme.dark_font_grey,
            ),
          ),
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red, fontSize: 13),
            ),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: value,
          hint: Text(
            hint,
            style: TextStyle(color: MyTheme.font_grey, fontSize: 14),
          ),
          icon: Icon(Icons.keyboard_arrow_down, color: MyTheme.font_grey),
          items: items,
          onChanged: onChanged,
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(fontSize: 14, color: MyTheme.dark_font_grey),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: MyTheme.textfield_grey, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: MyTheme.accent_color),
        ),
      ),
    );
  }
}

// ─── Add Payment Info Dialog ──────────────────────────────────────────────────

class _AddPaymentInfoDialog extends StatefulWidget {
  final List<OfflinePayoutMethod> offlinePayoutMethods;
  final Function(PaymentInfo) onSaved;

  const _AddPaymentInfoDialog({
    required this.offlinePayoutMethods,
    required this.onSaved,
  });

  @override
  State<_AddPaymentInfoDialog> createState() => _AddPaymentInfoDialogState();
}

class _AddPaymentInfoDialogState extends State<_AddPaymentInfoDialog> {
  String? _selectedType;
  OfflinePayoutMethod? _selectedBank;
  bool _isOtherBank = false;

  OfflinePayoutMethod? _selectedOtherMethod;
  bool _isOtherPaymentMethod = false;

  final TextEditingController _otherBankNameController =
      TextEditingController();
  final TextEditingController _accountNameController = TextEditingController();
  final TextEditingController _accountNumberController =
      TextEditingController();
  final TextEditingController _routingNumberController =
      TextEditingController();
  final TextEditingController _paymentNameController = TextEditingController();
  final TextEditingController _paymentInstructionsController =
      TextEditingController();

  bool _saving = false;

  List<OfflinePayoutMethod> get _bankOptions => widget.offlinePayoutMethods
      .where((m) => m.type == 'bank_payment')
      .toList();

  List<OfflinePayoutMethod> get _otherOptions =>
      widget.offlinePayoutMethods.where((m) => m.type == 'others').toList();

  @override
  void dispose() {
    _otherBankNameController.dispose();
    _accountNameController.dispose();
    _accountNumberController.dispose();
    _routingNumberController.dispose();
    _paymentNameController.dispose();
    _paymentInstructionsController.dispose();
    super.dispose();
  }

  Future<void> _confirm() async {
    if (_selectedType == null) {
      ToastComponent.showDialog('Please select a payment type');
      return;
    }

    setState(() => _saving = true);
    try {
      Map<String, dynamic> body = {'payment_type': _selectedType};

      if (_selectedType == 'bank_transfer') {
        if (_selectedBank == null && !_isOtherBank) {
          ToastComponent.showDialog('Please select a bank');
          setState(() => _saving = false);
          return;
        }
        body['bank_name'] = _isOtherBank
            ? 'other_bank'
            : _selectedBank!.name.toLowerCase().replaceAll(' ', '_');
        if (_isOtherBank) {
          body['other_bank_name'] = _otherBankNameController.text.trim();
        }
        body['account_name'] = _accountNameController.text.trim();
        body['account_number'] = _accountNumberController.text.trim();
        body['routing_number'] = _routingNumberController.text.trim();
      } else {
        if (_selectedOtherMethod == null && !_isOtherPaymentMethod) {
          ToastComponent.showDialog('Please select a payment name');
          setState(() => _saving = false);
          return;
        }

        body['payment_name'] = _isOtherPaymentMethod
            ? _paymentNameController.text.trim()
            : _selectedOtherMethod!.name;
        body['other_payment_method'] = '';
        body['payment_instructions'] = _paymentInstructionsController.text
            .trim();
      }

      final response = await RefundRepo().storePaymentInfo(body: body);

      if (!mounted) return;

      if (response.result == true) {
        final newInfo = PaymentInfo.fromJson(response.data);
        widget.onSaved(newInfo);
        Navigator.of(context, rootNavigator: true).pop();
      } else {
        ToastComponent.showDialog(response.message ?? 'Failed to save');
      }
    } catch (e) {
      ToastComponent.showDialog('Error saving payment info');
    } finally {
      if (mounted) setState(() => _saving = false);
    }
  }

  @override
  Widget build(BuildContext context) {
    return Dialog(
      backgroundColor: Colors.white,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12)),
      insetPadding: const EdgeInsets.symmetric(horizontal: 16, vertical: 24),
      child: Padding(
        padding: const EdgeInsets.all(20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    AppLocalizations.of(
                      context,
                    )!.add_new_payment_information_ucf,
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.bold,
                      color: MyTheme.dark_font_grey,
                    ),
                  ),
                  GestureDetector(
                    onTap: () =>
                        Navigator.of(context, rootNavigator: true).pop(),
                    child: Icon(
                      Icons.close,
                      color: MyTheme.font_grey,
                      size: 22,
                    ),
                  ),
                ],
              ),
              const SizedBox(height: 20),
              _buildLabel('Type', required: true),
              const SizedBox(height: 6),
              _buildDropdown<String>(
                value: _selectedType,
                hint: AppLocalizations.of(context)!.select_payment_type_ucf,
                items: [
                  DropdownMenuItem(
                    value: 'bank_transfer',
                    child: Text(
                      AppLocalizations.of(context)!.bank_transfer_ucf,
                    ),
                  ),
                  DropdownMenuItem(
                    value: 'others',
                    child: Text(AppLocalizations.of(context)!.others_ucf),
                  ),
                ],
                onChanged: (v) => setState(() {
                  _selectedType = v;
                  _selectedBank = null;
                  _isOtherBank = false;
                  _selectedOtherMethod = null;
                  _isOtherPaymentMethod = false;
                }),
              ),
              const SizedBox(height: 14),
              if (_selectedType == 'bank_transfer') ...[
                _buildLabel('Bank Name', required: true),
                const SizedBox(height: 6),
                _buildDropdown<String>(
                  value: _isOtherBank ? 'others' : _selectedBank?.name,
                  hint: AppLocalizations.of(context)!.select_bank_ucf,
                  items: [
                    ..._bankOptions.map(
                      (b) => DropdownMenuItem(
                        value: b.name,
                        child: Text(b.name.toUpperCase()),
                      ),
                    ),
                    DropdownMenuItem(
                      value: 'others',
                      child: Text(AppLocalizations.of(context)!.others_ucf),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() {
                      if (v == 'others') {
                        _isOtherBank = true;
                        _selectedBank = null;
                      } else {
                        _isOtherBank = false;
                        _selectedBank = _bankOptions.firstWhere(
                          (b) => b.name == v,
                        );
                      }
                    });
                  },
                ),
                if (_isOtherBank) ...[
                  const SizedBox(height: 10),
                  _buildTextField(
                    controller: _otherBankNameController,
                    hint: AppLocalizations.of(context)!.enter_bank_name_ucf,
                  ),
                ],
                const SizedBox(height: 12),
                _buildLabel(
                  AppLocalizations.of(context)!.account_name_ucf,
                  required: true,
                ),
                const SizedBox(height: 6),
                _buildTextField(controller: _accountNameController),
                const SizedBox(height: 12),
                _buildLabel(
                  AppLocalizations.of(context)!.account_number_ucf,
                  required: true,
                ),
                const SizedBox(height: 6),
                _buildTextField(
                  controller: _accountNumberController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 12),
                _buildLabel(
                  AppLocalizations.of(context)!.routing_number_ucf,
                  required: true,
                ),
                const SizedBox(height: 6),
                _buildTextField(
                  controller: _routingNumberController,
                  keyboardType: TextInputType.number,
                ),
                const SizedBox(height: 20),
              ],

              if (_selectedType == 'others') ...[
                _buildLabel(
                  AppLocalizations.of(context)!.name_ucf,
                  required: true,
                ),
                const SizedBox(height: 6),
                _buildDropdown<String>(
                  value: _isOtherPaymentMethod
                      ? 'others'
                      : _selectedOtherMethod?.name,
                  hint: AppLocalizations.of(context)!.select_payment_method_ucf,
                  items: [
                    ..._otherOptions.map(
                      (m) =>
                          DropdownMenuItem(value: m.name, child: Text(m.name)),
                    ),
                    DropdownMenuItem(
                      value: 'others',
                      child: Text(AppLocalizations.of(context)!.others_ucf),
                    ),
                  ],
                  onChanged: (v) {
                    setState(() {
                      if (v == 'others') {
                        _isOtherPaymentMethod = true;
                        _selectedOtherMethod = null;
                      } else {
                        _isOtherPaymentMethod = false;
                        _selectedOtherMethod = _otherOptions.firstWhere(
                          (m) => m.name == v,
                        );
                      }
                    });
                  },
                ),
                if (_isOtherPaymentMethod) ...[
                  const SizedBox(height: 10),
                  _buildTextField(
                    controller: _paymentNameController,
                    hint: AppLocalizations.of(context)!.enter_payment_name_ucf,
                  ),
                ],
                const SizedBox(height: 12),
                _buildLabel(
                  AppLocalizations.of(context)!.payment_instructions_ucf,
                  required: true,
                ),
                const SizedBox(height: 6),
                _buildTextField(
                  controller: _paymentInstructionsController,
                  maxLines: 3,
                ),
                const SizedBox(height: 20),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _confirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyTheme.accent_color,
                    padding: const EdgeInsets.symmetric(vertical: 12),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8),
                    ),
                    elevation: 0,
                  ),
                  child: _saving
                      ? const SizedBox(
                          height: 18,
                          width: 18,
                          child: CircularProgressIndicator(
                            color: Colors.white,
                            strokeWidth: 2,
                          ),
                        )
                      : Text(
                          AppLocalizations.of(context)!.confirm_ucf,
                          style: TextStyle(color: Colors.white, fontSize: 15),
                        ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildLabel(String text, {bool required = false}) {
    return RichText(
      text: TextSpan(
        children: [
          TextSpan(
            text: text,
            style: TextStyle(
              fontSize: 13,
              fontWeight: FontWeight.w600,
              color: MyTheme.dark_font_grey,
            ),
          ),
          if (required)
            const TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red, fontSize: 13),
            ),
        ],
      ),
    );
  }

  Widget _buildDropdown<T>({
    required T? value,
    required String hint,
    required List<DropdownMenuItem<T>> items,
    required void Function(T?) onChanged,
  }) {
    return Container(
      padding: const EdgeInsets.symmetric(horizontal: 12),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: value,
          style: TextStyle(fontSize: 13, color: MyTheme.dark_font_grey),
          dropdownColor: Colors.white,
          hint: Text(
            hint,
            style: TextStyle(color: MyTheme.font_grey, fontSize: 14),
          ),
          icon: Icon(Icons.keyboard_arrow_down, color: MyTheme.font_grey),
          items: items,
          onChanged: onChanged,
          borderRadius: const BorderRadius.only(
            bottomLeft: Radius.circular(5),
            bottomRight: Radius.circular(5),
          ),
        ),
      ),
    );
  }

  Widget _buildTextField({
    required TextEditingController controller,
    String? hint,
    TextInputType keyboardType = TextInputType.text,
    int maxLines = 1,
  }) {
    return TextField(
      controller: controller,
      keyboardType: keyboardType,
      maxLines: maxLines,
      style: TextStyle(fontSize: 14, color: MyTheme.dark_font_grey),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: MyTheme.textfield_grey, fontSize: 13),
        contentPadding: const EdgeInsets.symmetric(
          horizontal: 12,
          vertical: 10,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8),
          borderSide: BorderSide(color: MyTheme.accent_color),
        ),
      ),
    );
  }
}
