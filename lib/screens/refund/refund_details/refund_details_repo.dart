// import 'dart:convert';
// import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_details/refund_details_model.dart';
// import 'package:http/http.dart' as http;
//
// import '../../../app_config.dart';
// import '../../../helpers/shared_value_helper.dart';
//
// class RefundDetailsRepository {
//
//
//
//
//   Map<String, String> get _headers => {
//     "Content-Type": "application/json",
//     "Authorization": "Bearer ${access_token.$}",
//     "App-Language": app_language.$!,
//     "Accept": "application/json",
//     "System-Key": AppConfig.system_key,
//   };
//
//   Future<RefundDetailsModel> getRefundDetails(int refundId) async {
//     final uri = Uri.parse('${AppConfig.BASE_URL}/refund-request/details/$refundId');
//     final response = await http.get(uri, headers: _headers);
//
//     if (response.statusCode == 200) {
//       final json = jsonDecode(response.body);
//       return RefundDetailsModel.fromJson(json);
//     } else {
//       throw Exception('Failed to fetch refund details: ${response.statusCode}');
//     }
//   }
//
//   Future<bool> sendDisputeRequest({
//     required int refundId,
//     required String reason,
//     String disputeImages = '',
//   }) async {
//     final uri =
//     Uri.parse('${AppConfig.BASE_URL}/dispute-refund-request/send/$refundId');
//     final body = jsonEncode({
//       'reason': reason,
//       'dispute_images': disputeImages,
//     });
//
//     final response = await http.post(uri, headers: _headers, body: body);
//
//     if (response.statusCode == 200) {
//       final json = jsonDecode(response.body);
//       return json['success'] == true;
//     } else {
//       throw Exception(
//           'Failed to send dispute request: ${response.statusCode}');
//     }
//   }
// }

// refund_details_repo.dart

import 'dart:convert';
import 'dart:io';

import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_details/refund_details_model.dart';
import 'package:http/http.dart' as http;
import 'package:image_picker/image_picker.dart';

import '../../../app_config.dart';
import '../../../helpers/shared_value_helper.dart';

// ─── Model ────────────────────────────────────────────────────────────────────

class RefundReason {
  final int id;
  final String reason;

  RefundReason({required this.id, required this.reason});

  factory RefundReason.fromJson(Map<String, dynamic> j) =>
      RefundReason(id: j['id'], reason: j['reason']);
}

// ─── Repository ───────────────────────────────────────────────────────────────

class RefundDetailsRepository {

  Map<String, String> get _headers => {
    "Authorization": "Bearer ${access_token.$}",
    "App-Language": app_language.$!,
    "Accept": "application/json",
    "System-Key": AppConfig.system_key,
  };

  // ── Get Refund Details ──────────────────────────────────────────────────────
  Future<RefundDetailsModel> getRefundDetails(int refundId) async {
    final uri = Uri.parse(
        '${AppConfig.BASE_URL}/refund-request/details/$refundId');
    final response = await http.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return RefundDetailsModel.fromJson(json);
    } else {
      throw Exception(
          'Failed to fetch refund details: ${response.statusCode}');
    }
  }

  // ── Get Dispute Reasons ─────────────────────────────────────────────────────
  Future<List<DisputReason>> getDisputeReasons() async {
    final uri =
    Uri.parse('${AppConfig.BASE_URL}/refund-request/reason');
    final response = await http.get(uri, headers: _headers);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      final list = json['data'] as List;
      return list.map((e) => DisputReason.fromJson(e)).toList();
    } else {
      throw Exception(
          'Failed to fetch dispute reasons: ${response.statusCode}');
    }
  }

  // ── Send Dispute Request ────────────────────────────────────────────────────
  Future<bool> sendDisputeRequest({
    required int refundId,
    required int reasonId,
    String? otherReason,
    List<XFile> images = const [],
  }) async {
    final uri = Uri.parse(
        '${AppConfig.BASE_URL}/dispute-refund-request/send/$refundId');

    // Use multipart because images may be attached
    final request = http.MultipartRequest('POST', uri)
      ..headers.addAll(_headers)
      ..fields['reason'] = (reasonId == 0 && otherReason != null && otherReason.isNotEmpty)
          ? otherReason
          : reasonId.toString();



    if (otherReason != null && otherReason.isNotEmpty) {
      request.fields['other_reason'] = otherReason;
    }

    // Attach images
    for (final xFile in images) {
      final file = File(xFile.path);
      final stream = http.ByteStream(file.openRead());
      final length = await file.length();
      final ext = xFile.name.split('.').last.toLowerCase();
      final mime = ext == 'png' ? 'png' : 'jpeg';

      request.files.add(http.MultipartFile(
        'dispute_images[]',
        stream,
        length,
        filename: xFile.name,
        contentType: http.MediaType('image', mime),
      ));
    }

    final streamed = await request.send();
    final response = await http.Response.fromStream(streamed);

    if (response.statusCode == 200) {
      final json = jsonDecode(response.body);
      return json['result'] == true ||
          json['success'] == true ||
          json['status'] == true;
    } else {
      throw Exception(
          'Failed to send dispute request: ${response.statusCode}');
    }
  }
}