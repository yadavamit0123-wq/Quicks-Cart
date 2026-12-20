import 'dart:convert';
import 'dart:io';
import 'package:active_ecommerce_cms_demo_app/app_config.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/shared_value_helper.dart';
import 'package:active_ecommerce_cms_demo_app/helpers/system_config.dart';
import 'package:active_ecommerce_cms_demo_app/screens/refund/refund_model.dart';
import 'package:flutter/foundation.dart';
import 'package:http/http.dart' as http;

class RefundRepo {
  Map<String, String> _buildHeaders() {
    return {
      "Content-Type": "application/json",
      "System-Key": AppConfig.system_key,
      "Currency-Code": SystemConfig.systemCurrency!.code!,
      "Currency-Exchange-Rate": SystemConfig.systemCurrency!.exchangeRate
          .toString(),
      "App-Language": app_language.$!,
    };
  }

  Map<String, String> _buildAuthHeaders() {
    return {..._buildHeaders(), "Authorization": "Bearer ${access_token.$}"};
  }

  Future<SimpleApiResponse> getRefundReasons() async {
    final url = Uri.parse("${AppConfig.BASE_URL}/refund-request/reason");
    final response = await http.get(url, headers: _buildHeaders());
    return SimpleApiResponse.fromJson(json.decode(response.body));
  }

  Future<SimpleApiResponse> getPaymentInfoList() async {
    final url = Uri.parse("${AppConfig.BASE_URL}/payment-info/list");
    final response = await http.get(url, headers: _buildAuthHeaders());
    return SimpleApiResponse.fromJson(json.decode(response.body));
  }

  Future<SimpleApiResponse> getOfflinePayoutMethods() async {
    final url = Uri.parse("${AppConfig.BASE_URL}/offline-payout/list");
    final response = await http.get(url, headers: _buildHeaders());
    return SimpleApiResponse.fromJson(json.decode(response.body));
  }

  Future<SimpleApiResponse> storePaymentInfo({
    required Map<String, dynamic> body,
  }) async {
    final url = Uri.parse("${AppConfig.BASE_URL}/payment-info/store");
    final response = await http.post(
      url,
      headers: {..._buildAuthHeaders(), 'Content-Type': 'application/json'},
      body: json.encode(body),
    );
    return SimpleApiResponse.fromJson(json.decode(response.body));
  }


  Future<SimpleApiResponse> sendRefundRequestNew({
    required int id,
    required int reasonId,
    required String reason,
    required String preferredChannel,
    int? paymentInfoId,
    List<File>? images,
  }) async {
    final url = Uri.parse("${AppConfig.BASE_URL}/refund-request/send");

    final request = http.MultipartRequest('POST', url);
    request.headers.addAll(_buildAuthHeaders());

    // ── Fields ──────────────────────────────────────────────────────
    request.fields['id'] = id.toString();


    request.fields['reason_id'] = reasonId.toString();
    request.fields['reason'] = reason;
    request.fields['preferred_payment_channel'] = preferredChannel;
    if (paymentInfoId != null) {
      request.fields['payment_information_id'] =
          paymentInfoId.toString();
    }

    // ── Images ───────────────────────────────────────────────────────
    if (images != null && images.isNotEmpty) {
      for (int i = 0; i < images.length; i++) {
        request.files.add(
          await http.MultipartFile.fromPath(
            'images[]',
            images[i].path,
          ),
        );
      }
    } else {
      request.fields['images'] = '';
    }
    if (kDebugMode) {
      print('========= REFUND REQUEST DEBUG =========');
      print('URL: ${request.url}');
      print('METHOD: ${request.method}');

      print('\n--- HEADERS ---');
      request.headers.forEach((k, v) => print('$k: $v'));

      print('\n--- FIELDS ---');
      request.fields.forEach((k, v) => print('$k: $v'));

      print('\n--- FILES ---');
      for (var file in request.files) {
        print('Field: ${file.field}');
        print('Filename: ${file.filename}');
        print('Length: ${file.length}');
      }

      print('========================================');
    }

    final streamedResponse = await request.send();
    final response = await http.Response.fromStream(streamedResponse);

    // 🔥 RESPONSE DEBUG
    if (kDebugMode) {
      print('\n========= RESPONSE =========');
      print('STATUS: ${response.statusCode}');
      print('BODY: ${response.body}');
      print('============================');
    }

    return SimpleApiResponse.fromJson(json.decode(response.body));
  }

  Future<SimpleApiResponse> getRefundRequestSendResponse({
    required int id,
    required String reason,
  }) async {
    final url = Uri.parse("${AppConfig.BASE_URL}/refund-request/send");
    final response = await http.post(
      url,
      headers: {..._buildAuthHeaders(), 'Content-Type': 'application/json'},
      body: json.encode({'order_item_id': id, 'reason': reason}),
    );
    return SimpleApiResponse.fromJson(json.decode(response.body));
  }

  Future<SimpleApiResponse> updatePaymentInfo({
    required Map<String, dynamic> body,
  }) async {
    final id = body['id'];
    var url = Uri.parse("${AppConfig.BASE_URL}/payment-info/update/$id");

    final Map<String, dynamic> requestBody = {
      'payment_type': body['payment_type'] ?? '',
      'bank_name': body['bank_name'] ?? '',
      'other_bank_name': body['other_bank_name'] ?? '',
      'payment_name': body['payment_name'] ?? '',
      'other_payment_method': body['other_payment_method'] ?? '',
      'payment_instructions': body['payment_instructions'] ?? '',
      'account_name': body['account_name'] ?? '',
      'account_number': body['account_number'] ?? '',
      'routing_number': body['routing_number'] ?? '',
    };

    try {
      var response = await http.post(
        url,
        headers: {..._buildAuthHeaders(), 'Content-Type': 'application/json'},
        body: json.encode(requestBody),
      );

      if (kDebugMode) {
        print('UPDATE PAYMENT URL: $url');
        print('UPDATE PAYMENT BODY: ${json.encode(requestBody)}');
        print('UPDATE PAYMENT STATUS: ${response.statusCode}');
        print('UPDATE PAYMENT RESPONSE: ${response.body}');
      }

      if (response.statusCode == 200 || response.statusCode == 201) {
        return SimpleApiResponse.fromJson(json.decode(response.body));
      } else {
        return SimpleApiResponse(
          result: false,
          message: 'Failed to update. Status: ${response.statusCode}',
          data: null,
        );
      }
    } catch (e) {
      if (kDebugMode) print('Error updating payment info: $e');
      return SimpleApiResponse(
        result: false,
        message: 'Something went wrong',
        data: null,
      );
    }
  }
}
