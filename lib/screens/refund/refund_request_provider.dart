import 'dart:io';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_model.dart';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_repo.dart';
import 'package:flutter/foundation.dart';

class RefundRequestProvider extends ChangeNotifier {
  // ── Loading States ──────────────────────────────────────────────────────────
  bool _isLoading = false;
  bool _isSubmitting = false;

  bool get isLoading => _isLoading;
  bool get isSubmitting => _isSubmitting;

  // ── Reasons ─────────────────────────────────────────────────────────────────
  List<RefundReason> _reasons = [];
  RefundReason? _selectedReason;

  List<RefundReason> get reasons => _reasons;
  RefundReason? get selectedReason => _selectedReason;

  // ── Other Reason Text ───────────────────────────────────────────────────────
  String _otherReasonText = '';
  String get otherReasonText => _otherReasonText;

  void setOtherReasonText(String value) {
    _otherReasonText = value;
    notifyListeners();
  }

  // ── Images ──────────────────────────────────────────────────────────────────
  List<File> _selectedImages = [];
  List<File> get selectedImages => List.unmodifiable(_selectedImages);

  // ── Preferred Channel ───────────────────────────────────────────────────────
  String _preferredChannel = 'offline';
  String get preferredChannel => _preferredChannel;

  // ── Payment Info ─────────────────────────────────────────────────────────────
  List<PaymentInfo> _paymentInfoList = [];
  PaymentInfo? _selectedPaymentInfo;

  List<PaymentInfo> get paymentInfoList => _paymentInfoList;
  PaymentInfo? get selectedPaymentInfo => _selectedPaymentInfo;

  // ── Offline Payout Methods ───────────────────────────────────────────────────
  List<OfflinePayoutMethod> _offlinePayoutMethods = [];
  List<OfflinePayoutMethod> get offlinePayoutMethods => _offlinePayoutMethods;

  // ── Error ────────────────────────────────────────────────────────────────────
  String? _errorMessage;
  String? get errorMessage => _errorMessage;

  // ── Fetch All ────────────────────────────────────────────────────────────────
  Future<void> fetchInitialData() async {
    _isLoading = true;
    _errorMessage = null;
    notifyListeners();

    await Future.wait([
      _fetchReasons(),
      _fetchPaymentInfoList(),
      _fetchOfflinePayoutMethods(),
    ]);

    _isLoading = false;
    notifyListeners();
  }

  Future<void> _fetchReasons() async {
    try {
      final response = await RefundRepo().getRefundReasons();
      if (response.result && response.data != null) {
        _reasons = (response.data as List)
            .map((e) => RefundReason.fromJson(e))
            .toList();
      }
    } catch (e) {
      if (kDebugMode) print('Error fetching reasons: $e');
    }
  }

  Future<void> _fetchPaymentInfoList() async {
    try {
      final response = await RefundRepo().getPaymentInfoList();
      if (response.result && response.data != null) {
        _paymentInfoList = (response.data as List)
            .map((e) => PaymentInfo.fromJson(e))
            .toList();
        if (_paymentInfoList.isNotEmpty) {
          _selectedPaymentInfo = _paymentInfoList.first;
        }
      }
    } catch (e) {
      if (kDebugMode) print('Error fetching payment info: $e');
    }
  }

  Future<void> _fetchOfflinePayoutMethods() async {
    try {
      final response = await RefundRepo().getOfflinePayoutMethods();
      if (response.result && response.data != null) {
        _offlinePayoutMethods = (response.data as List)
            .map((e) => OfflinePayoutMethod.fromJson(e))
            .toList();
      }
    } catch (e) {
      if (kDebugMode) print('Error fetching offline payout methods: $e');
    }
  }

  // ── Setters ──────────────────────────────────────────────────────────────────
  void selectReason(RefundReason? reason) {
    _selectedReason = reason;
    if (reason?.reason.toLowerCase() != 'others') {
      _otherReasonText = '';
    }
    notifyListeners();
  }

  void setPreferredChannel(String channel) {
    _preferredChannel = channel;
    notifyListeners();
  }

  void selectPaymentInfo(PaymentInfo info) {
    _selectedPaymentInfo = info;
    notifyListeners();
  }

  void addPaymentInfo(PaymentInfo info) {
    _paymentInfoList.add(info);
    _selectedPaymentInfo = info;
    notifyListeners();
  }

  // ── Image Management ──────────────────────────────────────────────────────────
  bool get canAddMoreImages => _selectedImages.length < 6;

  void addImage(File file) {
    if (canAddMoreImages) {
      _selectedImages.add(file);
      notifyListeners();
    }
  }

  void removeImage(int index) {
    if (index >= 0 && index < _selectedImages.length) {
      _selectedImages.removeAt(index);
      notifyListeners();
    }
  }

  // ── Validation ────────────────────────────────────────────────────────────────
  String? validate() {
    if (_selectedReason == null) {
      return 'Please select a refund reason';
    }
    if (_selectedReason!.reason.toLowerCase() == 'others' &&
        _otherReasonText.trim().isEmpty) {
      return 'Please write your reason';
    }
    if (_preferredChannel == 'offline' && _selectedPaymentInfo == null) {
      return 'Please select payment information';
    }
    return null;
  }

  // ── Submit ────────────────────────────────────────────────────────────────────
  Future<SimpleApiResponse?> submit({required int itemId}) async {
    final validationError = validate();
    if (validationError != null) {
      _errorMessage = validationError;
      notifyListeners();
      return null;
    }

    _isSubmitting = true;
    _errorMessage = null;
    notifyListeners();

    try {
      final reason = _selectedReason!.reason.toLowerCase() == 'others'
          ? _otherReasonText.trim()
          : _selectedReason!.reason;

      final response = await RefundRepo().sendRefundRequestNew(
        id: itemId,
        reasonId: _selectedReason!.id,
        reason: reason,
        preferredChannel: _preferredChannel,
        paymentInfoId: _selectedPaymentInfo?.id,
        images: _selectedImages,
      );

      return response;
    } catch (e) {
      _errorMessage = 'Failed to send request';
      notifyListeners();
      return null;
    } finally {
      _isSubmitting = false;
      notifyListeners();
    }
  }

  // ── Reset ─────────────────────────────────────────────────────────────────────
  void reset() {
    _isLoading = false;
    _isSubmitting = false;
    _reasons = [];
    _selectedReason = null;
    _otherReasonText = '';
    _selectedImages = [];
    _preferredChannel = 'offline';
    _paymentInfoList = [];
    _selectedPaymentInfo = null;
    _offlinePayoutMethods = [];
    _errorMessage = null;
    notifyListeners();
  }
}