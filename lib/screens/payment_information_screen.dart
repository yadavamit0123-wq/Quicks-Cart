

import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_model.dart';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_repo.dart';
import 'package:flutter/material.dart';
import 'package:provider/provider.dart';
import 'package:active_ecommerce_cms_demo_app/my_theme.dart';
import 'package:flutter_screenutil/flutter_screenutil.dart';
import 'package:shimmer/shimmer.dart';
import '../../../l10n/app_localizations.dart';
import '../custom/toast_component.dart';
import '../custom/useful_elements.dart';
import '../providers/payment_information_provider.dart';

class PaymentInformationScreen extends StatefulWidget {
  const PaymentInformationScreen({super.key});

  @override
  State<PaymentInformationScreen> createState() =>
      _PaymentInformationScreenState();
}

class _PaymentInformationScreenState extends State<PaymentInformationScreen> {
  @override
  void initState() {
    super.initState();

    WidgetsBinding.instance.addPostFrameCallback((_) {
      context.read<PaymentInformationProvider>().fetchInitialData();
    });
  }

  void _showAddDialog(
      BuildContext context,
      PaymentInformationProvider provider,
      ) {
    showDialog(
      context: context,
      builder: (_) => _AddPaymentInfoDialog(
        offlinePayoutMethods: provider.offlinePayoutMethods,
        onSaved: (newInfo) {

          provider.fetchInitialData();
        },
      ),
    );
  }

  void _showEditDialog(
      BuildContext context,
      PaymentInformationProvider provider,
      PaymentInfo info,
      ) {
    showDialog(
      context: context,
      builder: (_) => _EditPaymentInfoDialog(
        paymentInfo: info,
        offlinePayoutMethods: provider.offlinePayoutMethods,
        onUpdated: (updatedInfo) {
          provider.fetchInitialData();
        },
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: const Color(0xFFF8F9FA),
      appBar: buildAppBar(context),
      body: Consumer<PaymentInformationProvider>(
        builder: (context, provider, child) {
          if (provider.isLoading) {
            return _buildShimmerLoading();
          }

          return Column(
            children: [
              Padding(
                padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
                child: GestureDetector(
                  onTap: () => _showAddDialog(context, provider),
                  child: Container(
                    width: double.infinity,
                    padding: EdgeInsets.symmetric(vertical: 24.h),
                    decoration: BoxDecoration(
                      color: const Color(0xFFEBF0FA),
                      borderRadius: BorderRadius.circular(12.r),
                      border: Border.all(color: Colors.blue.withValues(alpha:  0.1)),
                    ),
                    child: Column(
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          AppLocalizations.of(context)!
                              .add_new_payment_information_ucf,
                          style: TextStyle(
                            fontSize: 15.sp,
                            fontWeight: FontWeight.w600,
                            color: const Color(0xFF4A628A),
                          ),
                        ),
                        SizedBox(height: 12.h),
                        Container(
                          padding: EdgeInsets.all(8.w),
                          decoration: const BoxDecoration(
                            color: Colors.white,
                            shape: BoxShape.circle,
                          ),
                          child: Icon(
                            Icons.add,
                            color: const Color(0xFF4A628A),
                            size: 20.sp,
                          ),
                        ),
                      ],
                    ),
                  ),
                ),
              ),

              // ── SCROLLABLE: Payment Information List ──
              Expanded(
                child: RefreshIndicator(
                  onRefresh: provider.fetchInitialData,
                  color: MyTheme.accent_color,
                  child: ListView.separated(
                    padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
                    physics: const AlwaysScrollableScrollPhysics(),
                    itemCount: provider.paymentInfoList.length,
                    separatorBuilder: (context, index) => SizedBox(height: 16.h),
                    itemBuilder: (context, index) {
                      final info = provider.paymentInfoList[index];
                      final isDefault = info.id == provider.defaultPaymentId;

                      return _buildPaymentInfoCard(
                        context,
                        info,
                        provider,
                        isDefault,
                      );
                    },
                  ),
                ),
              ),
            ],
          );
        },
      ),
    );
  }

  Widget _buildPaymentInfoCard(
      BuildContext context,
      PaymentInfo info,
      PaymentInformationProvider provider,
      bool isDefault,
      ) {
    return GestureDetector(
      onDoubleTap: () => provider.setDefaultPayment(info.id),
      child: Container(
        padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 8.h),
        decoration: BoxDecoration(
          color: Colors.white,
          borderRadius: BorderRadius.circular(10.r),
          border: Border.all(
            color: isDefault
                ? MyTheme.accent_color.withValues(alpha:  0.5)
                : Colors.grey.shade200,
            width: isDefault ? 1.5.w : 1.w,
          ),
          boxShadow: [
            BoxShadow(
              color: Colors.black.withValues(alpha:  0.04),
              blurRadius: 15.r,
              spreadRadius: 0,
              offset: Offset(0, 5.h),
            ),
          ],
        ),
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            // ── Card Header ──
            Row(
              children: [
                Container(
                  padding: EdgeInsets.all(10.w),
                  decoration: BoxDecoration(
                    color: info.paymentType == 'bank_transfer'
                        ? Colors.blue.shade50
                        : Colors.purple.shade50,
                    borderRadius: BorderRadius.circular(10.r),
                  ),
                  child: Icon(
                    info.paymentType == 'bank_transfer'
                        ? Icons.account_balance
                        : Icons.account_balance_wallet,
                    color: info.paymentType == 'bank_transfer'
                        ? Colors.blue.shade700
                        : Colors.purple.shade700,
                    size: 18.sp,
                  ),
                ),
                SizedBox(width: 12.w),
                Expanded(
                  child: Text(
                    info.paymentType == 'bank_transfer'
                        ? 'Bank Transfer'
                        : 'Mobile Payout',
                    style: TextStyle(
                      fontSize: 13.sp,
                      fontWeight: FontWeight.w600,
                      color: Colors.black87,
                    ),
                  ),
                ),
                if (isDefault)
                  Container(
                    margin: EdgeInsets.only(right: 8.w),
                    padding: EdgeInsets.symmetric(
                      horizontal: 10.w,
                      vertical: 4.h,
                    ),
                    decoration: BoxDecoration(
                      color: MyTheme.accent_color.withValues(alpha: 0.1),
                      borderRadius: BorderRadius.circular(20.r),
                      border: Border.all(
                        color: MyTheme.accent_color.withValues(alpha:  0.5),
                      ),
                    ),
                    child: Text(
                      'Default',
                      style: TextStyle(
                        color: MyTheme.accent_color,
                        fontSize: 11.sp,
                        fontWeight: FontWeight.w700,
                      ),
                    ),
                  ),
                PopupMenuButton<String>(
                  icon: const Icon(Icons.more_vert, color: Colors.grey),
                  padding: EdgeInsets.zero,
                  onSelected: (value) {
                    if (value == 'edit') {
                      _showEditDialog(context, provider, info);
                    }
                  },
                  itemBuilder: (context) => [
                    const PopupMenuItem(value: 'edit', child: Text('Edit')),
                  ],
                ),
              ],
            ),

            Padding(
              padding: EdgeInsets.symmetric(vertical: 10.h),
              child: Divider(height: 1.h, color: const Color(0xFFF0F0F0)),
            ),

            // ── Info Rows ──
            if (info.paymentType == 'bank_transfer') ...[
              _buildInfoRow(
                'Bank Name',
                info.bankName?.replaceAll('_', ' ').toUpperCase() ?? '',
                isHighlight: true,
              ),
              _buildInfoRow('Account Name', info.accountName ?? ''),
              _buildInfoRow(
                'Account Number',
                (info.accountNumber != null && info.accountNumber!.length > 4)
                    ? '**** **** **** ${info.accountNumber!.substring(info.accountNumber!.length - 4)}'
                    : (info.accountNumber ?? ''),
              ),
              _buildInfoRow('Routing Number', info.routingNumber ?? ''),
            ] else ...[
              _buildInfoRow(
                'Payment Name',
                info.paymentName ?? '',
                isHighlight: true,
              ),
              _buildInfoRow('Instructions', info.paymentInstructions ?? ''),
            ],
          ],
        ),
      ),
    );
  }

  Widget _buildInfoRow(String label, String value, {bool isHighlight = false}) {
    if (value.isEmpty) return const SizedBox.shrink();
    return Padding(
      padding: EdgeInsets.only(bottom: 10.h),
      child: Row(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Expanded(
            flex: 2,
            child: Text(
              label,
              style: TextStyle(
                fontSize: 13.sp,
                color: Colors.grey.shade500,
                fontWeight: FontWeight.w500,
              ),
            ),
          ),
          Expanded(
            flex: 3,
            child: Text(
              value,
              textAlign: TextAlign.right,
              style: TextStyle(
                fontSize: isHighlight ? 13.sp : 12.sp,
                fontWeight: isHighlight ? FontWeight.bold : FontWeight.w600,
                color: isHighlight ? Colors.black87 : Colors.grey.shade800,
                letterSpacing: 0.3,
              ),
            ),
          ),
        ],
      ),
    );
  }


  AppBar buildAppBar(BuildContext context) {
    return AppBar(
      backgroundColor: MyTheme.mainColor,
      scrolledUnderElevation: 0.0,
      centerTitle: false,
      leading: Builder(
        builder: (context) => IconButton(
          padding: EdgeInsets.zero,
          icon: UsefulElements.backButton(context),
          onPressed: () => Navigator.of(context).pop(),
        ),
      ),
      title:       Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(
            'Payment Information',
            style: TextStyle(
              fontSize: 14.sp,
              color: Colors.black87,
              fontWeight: FontWeight.bold,
            ),
          ),
          SizedBox(height: 2.h),
          Text(
            '* Double tap on an account to make it default',
            style: TextStyle(
              fontSize: 11.sp,
              color: Colors.grey.shade500,
              fontWeight: FontWeight.normal,
            ),
          ),
        ],
      ),
      elevation: 0.0,
      titleSpacing: 0,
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

      // Dismiss dialog when status or success message is received
      if (response.result == true || (response.message != null && response.message!.toLowerCase().contains('success'))) {

        ToastComponent.showDialog(response.message ?? 'Information added successfully');

        final newInfo = response.data != null
            ? PaymentInfo.fromJson(response.data)
            : PaymentInfo(id: 0, paymentType: _selectedType!);

        widget.onSaved(newInfo);

        // Dismiss dialog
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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),
      child: Padding(
        padding: EdgeInsets.all(20.w),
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
                      fontSize: 16.sp,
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
                      size: 22.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              _buildLabel('Type', required: true),
              SizedBox(height: 6.h),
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
              SizedBox(height: 14.h),
              if (_selectedType == 'bank_transfer') ...[
                _buildLabel('Bank Name', required: true),
                SizedBox(height: 6.h),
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
                  SizedBox(height: 10.h),
                  _buildTextField(
                    controller: _otherBankNameController,
                    hint: AppLocalizations.of(context)!.enter_bank_name_ucf,
                  ),
                ],
                SizedBox(height: 12.h),
                _buildLabel(
                  AppLocalizations.of(context)!.account_name_ucf,
                  required: true,
                ),
                SizedBox(height: 6.h),
                _buildTextField(controller: _accountNameController),
                SizedBox(height: 12.h),
                _buildLabel(
                  AppLocalizations.of(context)!.account_number_ucf,
                  required: true,
                ),
                SizedBox(height: 6.h),
                _buildTextField(
                  controller: _accountNumberController,
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 12.h),
                _buildLabel(
                  AppLocalizations.of(context)!.routing_number_ucf,
                  required: true,
                ),
                SizedBox(height: 6.h),
                _buildTextField(
                  controller: _routingNumberController,
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 20.h),
              ],
              if (_selectedType == 'others') ...[
                _buildLabel(
                  AppLocalizations.of(context)!.name_ucf,
                  required: true,
                ),
                SizedBox(height: 6.h),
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
                  SizedBox(height: 10.h),
                  _buildTextField(
                    controller: _paymentNameController,
                    hint: AppLocalizations.of(context)!.enter_payment_name_ucf,
                  ),
                ],
                SizedBox(height: 12.h),
                _buildLabel(
                  AppLocalizations.of(context)!.payment_instructions_ucf,
                  required: true,
                ),
                SizedBox(height: 6.h),
                _buildTextField(
                  controller: _paymentInstructionsController,
                  maxLines: 3,
                ),
                SizedBox(height: 20.h),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _confirm,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyTheme.accent_color,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    elevation: 0,
                  ),
                  child: _saving
                      ? SizedBox(
                    height: 18.w,
                    width: 18.w,
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    AppLocalizations.of(context)!.confirm_ucf,
                    style: TextStyle(color: Colors.white, fontSize: 15.sp),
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
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: MyTheme.dark_font_grey,
            ),
          ),
          if (required)
            TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red, fontSize: 13.sp),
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
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: value,
          style: TextStyle(fontSize: 13.sp, color: MyTheme.dark_font_grey),
          dropdownColor: Colors.white,
          hint: Text(
            hint,
            style: TextStyle(color: MyTheme.font_grey, fontSize: 14.sp),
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
      style: TextStyle(fontSize: 14.sp, color: MyTheme.dark_font_grey),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: MyTheme.textfield_grey, fontSize: 13.sp),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12.w,
          vertical: 10.h,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: MyTheme.accent_color),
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

      // Dismiss dialog when status or success message is received
      if (response.result == true || (response.message != null && response.message!.toLowerCase().contains('success'))) {

        ToastComponent.showDialog(response.message ?? 'Information updated successfully');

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

        // Dismiss dialog
        Navigator.of(context, rootNavigator: true).pop();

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
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(12.r)),
      insetPadding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 24.h),

      child: Padding(
        padding: EdgeInsets.all(20.w),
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
                      fontSize: 16.sp,
                      fontWeight: FontWeight.bold,
                      color: MyTheme.dark_font_grey,
                    ),
                  ),
                  GestureDetector(
                    onTap: () => Navigator.of(context).pop(),
                    child: Icon(
                      Icons.close,
                      color: MyTheme.font_grey,
                      size: 22.sp,
                    ),
                  ),
                ],
              ),
              SizedBox(height: 20.h),
              _buildLabel(
                AppLocalizations.of(context)!.type_ucf,
                required: true,
              ),
              SizedBox(height: 6.h),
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
              SizedBox(height: 14.h),
              if (_selectedType == 'bank_transfer') ...[
                _buildLabel('Bank Name', required: true),
                SizedBox(height: 6.h),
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
                  SizedBox(height: 10.h),
                  _buildTextField(
                    controller: _otherBankNameController,
                    hint: AppLocalizations.of(context)!.enter_bank_name_ucf,
                  ),
                ],
                SizedBox(height: 12.h),
                _buildLabel(
                  AppLocalizations.of(context)!.account_name_ucf,
                  required: true,
                ),
                SizedBox(height: 6.h),
                _buildTextField(controller: _accountNameController),
                SizedBox(height: 12.h),
                _buildLabel(
                  AppLocalizations.of(context)!.account_number_ucf,
                  required: true,
                ),
                SizedBox(height: 6.h),
                _buildTextField(
                  controller: _accountNumberController,
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 12.h),
                _buildLabel(
                  AppLocalizations.of(context)!.routing_number_ucf,
                  required: true,
                ),
                SizedBox(height: 6.h),
                _buildTextField(
                  controller: _routingNumberController,
                  keyboardType: TextInputType.number,
                ),
                SizedBox(height: 20.h),
              ],
              if (_selectedType == 'others') ...[
                _buildLabel(
                  AppLocalizations.of(context)!.enter_payment_name_ucf,
                  required: true,
                ),
                SizedBox(height: 6.h),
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
                  SizedBox(height: 10.h),
                  _buildTextField(
                    controller: _paymentNameController,
                    hint: AppLocalizations.of(context)!.enter_payment_name_ucf,
                  ),
                ],
                SizedBox(height: 12.h),
                _buildLabel(
                  AppLocalizations.of(context)!.payment_instructions_ucf,
                  required: true,
                ),
                SizedBox(height: 6.h),
                _buildTextField(
                  controller: _paymentInstructionsController,
                  maxLines: 3,
                ),
                SizedBox(height: 20.h),
              ],
              SizedBox(
                width: double.infinity,
                child: ElevatedButton(
                  onPressed: _saving ? null : _update,
                  style: ElevatedButton.styleFrom(
                    backgroundColor: MyTheme.accent_color,
                    padding: EdgeInsets.symmetric(vertical: 12.h),
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(8.r),
                    ),
                    elevation: 0,
                  ),
                  child: _saving
                      ? SizedBox(
                    height: 18.w,
                    width: 18.w,
                    child: const CircularProgressIndicator(
                      color: Colors.white,
                      strokeWidth: 2,
                    ),
                  )
                      : Text(
                    AppLocalizations.of(context)!.update_ucf,
                    style: TextStyle(color: Colors.white, fontSize: 15.sp),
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
              fontSize: 13.sp,
              fontWeight: FontWeight.w600,
              color: MyTheme.dark_font_grey,
            ),
          ),
          if (required)
            TextSpan(
              text: ' *',
              style: TextStyle(color: Colors.red, fontSize: 13.sp),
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
      padding: EdgeInsets.symmetric(horizontal: 12.w),
      decoration: BoxDecoration(
        border: Border.all(color: Colors.grey.shade300),
        borderRadius: BorderRadius.circular(8.r),
      ),
      child: DropdownButtonHideUnderline(
        child: DropdownButton<T>(
          isExpanded: true,
          value: value,
          style: TextStyle(fontSize: 13.sp, color: MyTheme.dark_font_grey),
          dropdownColor: Colors.white,
          hint: Text(
            hint,
            style: TextStyle(color: MyTheme.font_grey, fontSize: 14.sp),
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
      style: TextStyle(fontSize: 14.sp, color: MyTheme.dark_font_grey),
      decoration: InputDecoration(
        hintText: hint,
        hintStyle: TextStyle(color: MyTheme.textfield_grey, fontSize: 13.sp),
        contentPadding: EdgeInsets.symmetric(
          horizontal: 12.w,
          vertical: 10.h,
        ),
        border: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        enabledBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: Colors.grey.shade300),
        ),
        focusedBorder: OutlineInputBorder(
          borderRadius: BorderRadius.circular(8.r),
          borderSide: BorderSide(color: MyTheme.accent_color),
        ),
      ),
    );
  }
}
Widget _buildShimmerLoading() {
  return Column(
    children: [
      // ── FIXED: Add New Payment Shimmer ──
      Padding(
        padding: EdgeInsets.fromLTRB(16.w, 16.h, 16.w, 8.h),
        child: Shimmer.fromColors(
          baseColor: Colors.grey.shade300,
          highlightColor: Colors.grey.shade100,
          child: Container(
            width: double.infinity,
            height: 100.h,
            decoration: BoxDecoration(
              color: Colors.white,
              borderRadius: BorderRadius.circular(12.r),
            ),
          ),
        ),
      ),

      Expanded(
        child: ListView.separated(
          padding: EdgeInsets.fromLTRB(16.w, 8.h, 16.w, 16.h),
          physics: const NeverScrollableScrollPhysics(),
          itemCount: 4, 
          separatorBuilder: (context, index) => SizedBox(height: 16.h),
          itemBuilder: (context, index) {
            return Shimmer.fromColors(
              baseColor: Colors.grey.shade300,
              highlightColor: Colors.grey.shade100,
              child: Container(
                padding: EdgeInsets.symmetric(horizontal: 16.w, vertical: 16.h),
                decoration: BoxDecoration(
                  color: Colors.white,
                  borderRadius: BorderRadius.circular(16.r),
                  border: Border.all(color: Colors.grey.shade200),
                ),
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
          
                    Row(
                      children: [
                        Container(
                          width: 38.w,
                          height: 38.w,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(10.r),
                          ),
                        ),
                        SizedBox(width: 12.w),
                        Container(
                          width: 120.w,
                          height: 16.h,
                          decoration: BoxDecoration(
                            color: Colors.white,
                            borderRadius: BorderRadius.circular(4.r),
                          ),
                        ),
                        const Spacer(),
                        Container(
                          width: 16.w,
                          height: 16.h,
                          color: Colors.white,
                        ),
                      ],
                    ),

                    Padding(
                      padding: EdgeInsets.symmetric(vertical: 12.h),
                      child: Divider(height: 1.h, color: Colors.white),
                    ),

      
                    for (int i = 0; i < 3; i++) ...[
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Container(
                            width: 80.w,
                            height: 12.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                          Container(
                            width: 140.w,
                            height: 12.h,
                            decoration: BoxDecoration(
                              color: Colors.white,
                              borderRadius: BorderRadius.circular(4.r),
                            ),
                          ),
                        ],
                      ),
                      if (i < 2) SizedBox(height: 12.h),
                    ],
                  ],
                ),
              ),
            );
          },
        ),
      ),
    ],
  );
}