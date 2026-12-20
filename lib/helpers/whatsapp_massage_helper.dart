import 'package:active_ecommerce_cms_demo_app/data_model/whatsapp_response.dart';
import 'package:flutter/material.dart';
import 'package:url_launcher/url_launcher.dart';

String generateWhatsAppMessage({
  required String template,
  required String storeName,
  required String productTitle,
  required String productUrl,
}) {
  String message = template;

  message = message.replaceAll('[[storeName]]', storeName);
  message = message.replaceAll('[[productTitle]]', productTitle);
  message = message.replaceAll('[[productUrl]]', productUrl);
  message = message.replaceAll(r'\r\n', '\n');
  message = message.replaceAll(r'\n', '\n');
  message = message.replaceAll(r'\"', '"');

  message = message.trim();

  return message;
}

//for order with template
Future<void> openWhatsApp({
  required String number,
  required String message,
}) async {
  if (number.isEmpty) return;

  String cleanNumber = number.replaceAll(RegExp(r"[^\d+]"), "");
  if (cleanNumber.startsWith("+")) {
    cleanNumber = cleanNumber.substring(1);
  }

  final encodedMessage = Uri.encodeComponent(message);

  final uri = Uri.parse(
    "whatsapp://send?phone=$cleanNumber&text=$encodedMessage",
  );

  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    debugPrint("WhatsApp error: $e");
  }
}

//for simple chat without template
Future<void> openWhatsAppSimple({required String number}) async {
  if (number.isEmpty) return;

  String cleanNumber = number.replaceAll(RegExp(r"[^\d+]"), "");
  if (cleanNumber.startsWith("+")) {
    cleanNumber = cleanNumber.substring(1);
  }

  final uri = Uri.parse("https://wa.me/$cleanNumber");

  try {
    await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (e) {
    debugPrint("WhatsApp error: $e");
  }
}

bool shouldShowWhatsApp({
  required WhatsAppSettings settings,
  required bool isSellerProduct,
}) {
  if (!settings.orderEnabled) return false;

  if (isSellerProduct) {
    return settings.sellerProductsEnabled;
  }

  return true;
}
