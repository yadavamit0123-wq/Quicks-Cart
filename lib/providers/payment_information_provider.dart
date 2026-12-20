import 'package:flutter/foundation.dart';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_repo.dart';

import '../screens/refund/refund_model.dart';


class PaymentInformationProvider extends ChangeNotifier {
  bool _isLoading = true;
  bool get isLoading => _isLoading;

  List<PaymentInfo> _paymentInfoList = [];
  List<PaymentInfo> get paymentInfoList => _paymentInfoList;

  List<OfflinePayoutMethod> _offlinePayoutMethods = [];
  List<OfflinePayoutMethod> get offlinePayoutMethods => _offlinePayoutMethods;

  int? _defaultPaymentId;
  int? get defaultPaymentId => _defaultPaymentId;

  Future<void> fetchInitialData() async {
    _isLoading = true;
    notifyListeners();

    try {
      await Future.wait([
        _fetchPaymentInfoList(),
        _fetchOfflinePayoutMethods(),
      ]);
    } catch (e) {
      if (kDebugMode) print('Error fetching data: $e');
    } finally {
      _isLoading = false;
      notifyListeners();
    }
  }

  Future<void> _fetchPaymentInfoList() async {
    final response = await RefundRepo().getPaymentInfoList();
    if (response.result == true && response.data != null) {
      _paymentInfoList = (response.data as List)
          .map((e) => PaymentInfo.fromJson(e))
          .toList();

      // Set the first item as default if not already set
      if (_paymentInfoList.isNotEmpty && _defaultPaymentId == null) {
        _defaultPaymentId = _paymentInfoList.first.id;
      }
    }
  }

  Future<void> _fetchOfflinePayoutMethods() async {
    final response = await RefundRepo().getOfflinePayoutMethods();
    if (response.result == true && response.data != null) {
      _offlinePayoutMethods = (response.data as List)
          .map((e) => OfflinePayoutMethod.fromJson(e))
          .toList();
    }
  }

  void addPaymentInfo(PaymentInfo info) {
    _paymentInfoList.add(info);
    if (_paymentInfoList.length == 1) {
      _defaultPaymentId = info.id;
    }
    notifyListeners();
  }

  void updatePaymentInfo(PaymentInfo updatedInfo) {
    final index = _paymentInfoList.indexWhere((p) => p.id == updatedInfo.id);
    if (index != -1) {
      _paymentInfoList[index] = updatedInfo;
      notifyListeners();
    }
  }

  void setDefaultPayment(int id) {
    _defaultPaymentId = id;
    notifyListeners();
  }
}