import 'dart:convert';

import 'package:active_ecommerce_cms_demo_app/app_config.dart';
import 'package:active_ecommerce_cms_demo_app/data_model/whatsapp_response.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/api-request.dart';

class WhatsAppRepository {
  Future<WhatsAppSettings> getWhatsAppSettings() async {
    final generalRes = await ApiRequest.get(
      url: '${AppConfig.BASE_URL}/general-settings',
    );

    final businessRes = await ApiRequest.get(
      url: '${AppConfig.BASE_URL}/business-settings',
    );

    final generalData = jsonDecode(generalRes.body);
    final businessData = jsonDecode(businessRes.body);

    final rawNumber = generalData['data']['whatsapp_number']?.toString() ?? "";

    final settingsList = businessData['data'];

    bool chatEnabled = false;
    bool orderEnabled = false;
    bool sellerProductsEnabled = false;
    String template = "";

    for (var item in settingsList) {
      final type = item['type']?.toString() ?? "";
      final value = item['value']?.toString() ?? "";

      switch (type) {
        case 'whatsapp_chat':
          chatEnabled = value == "1";
          break;

        case 'whatsapp_order':
          orderEnabled = value == "1";
          break;

        case 'whatsapp_order_seller_prods':
          sellerProductsEnabled = value == "1";
          break;

        case 'order_messege_template':
          template = value;
          break;
      }
    }

    return WhatsAppSettings(
      number: _sanitizeNumber(rawNumber),
      chatEnabled: chatEnabled,
      orderEnabled: orderEnabled,
      sellerProductsEnabled: sellerProductsEnabled,
      template: template,
    );
  }

  String _sanitizeNumber(String number) {
    if (number.isEmpty) return "";

    number = number.replaceAll(RegExp(r"[^\d+]"), "");

    if (number.startsWith("+")) {
      number = number.substring(1);
    }

    return number;
  }
}
