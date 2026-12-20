
import 'dart:io';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_details/refund_details_model.dart';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_details/refund_details_repo.dart';
import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../refund_model.dart';

enum RefundDetailsState { idle, loading, success, error }
enum DisputeState { idle, loading, success, error }

class RefundDetailsProvider extends ChangeNotifier {

  final repository = RefundDetailsRepository();

  // ── Refund Details ──────────────────────────────────────────────────────────
  RefundDetailsState _state = RefundDetailsState.idle;
  RefundDetailsState get state => _state;

  RefundDetailsModel? _refundDetails;
  RefundDetailsModel? get refundDetails => _refundDetails;

  String _errorMessage = '';
  String get errorMessage => _errorMessage;

  bool _agreeToPolicy = false;
  bool get agreeToPolicy => _agreeToPolicy;

  void toggleAgreeToPolicy() {
    _agreeToPolicy = !_agreeToPolicy;
    notifyListeners();
  }

  Future<void> fetchRefundDetails(int refundId) async {
    _state = RefundDetailsState.loading;
    _errorMessage = '';
    notifyListeners();

    try {
      _refundDetails = await repository.getRefundDetails(refundId);
      _state = RefundDetailsState.success;
    } catch (e) {
      _errorMessage = e.toString();
      _state = RefundDetailsState.error;
    }

    notifyListeners();
  }

  // ── Dispute Reasons ─────────────────────────────────────────────────────────

  List<DisputReason> disputeReasons = [];
  DisputReason? selectedReason;


  Future<void> fetchDisputeReasons() async {
    try {
      final reasons = await repository.getDisputeReasons();
      disputeReasons = reasons;
      debugPrint('Dispute reasons loaded: ${reasons.length}');
      for (var r in reasons) {
        debugPrint('Reason: id=${r.id}, reason=${r.reason}');
      }
      notifyListeners();
    } catch (e) {
      debugPrint('fetchDisputeReasons error: $e');
    }
  }

  // ── Dispute Submit ──────────────────────────────────────────────────────────
  DisputeState _disputeState = DisputeState.idle;
  DisputeState get disputeState => _disputeState;

  Future<bool> sendDispute({
    required int refundId,
    required int reasonId,         // send id, not text
    String? otherReason,           // only when "Others" selected
    List<XFile> images = const [], // up to 6 images
  }) async {
    _disputeState = DisputeState.loading;
    notifyListeners();

    try {
      final success = await repository.sendDisputeRequest(
        refundId: refundId,
        reasonId: reasonId,
        otherReason: otherReason,
        images: images,
      );

      _disputeState = success ? DisputeState.success : DisputeState.error;
      notifyListeners();

      if (success) {
        _agreeToPolicy = false;
        await fetchRefundDetails(refundId);
      }

      return success;
    } catch (e) {
      _errorMessage = e.toString();
      _disputeState = DisputeState.error;
      notifyListeners();
      return false;
    }
  }

  // ── Reset ───────────────────────────────────────────────────────────────────
  void reset() {
    _state = RefundDetailsState.idle;
    _disputeState = DisputeState.idle;
    _refundDetails = null;
    _errorMessage = '';
    _agreeToPolicy = false;
    disputeReasons = [];
    selectedReason = null;
    notifyListeners();
  }
}