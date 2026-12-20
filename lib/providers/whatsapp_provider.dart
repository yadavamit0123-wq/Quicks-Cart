import 'package:active_ecommerce_cms_demo_app/data_model/whatsapp_response.dart';
import 'package:active_ecommerce_cms_demo_app/repositories/whatsapp_repository.dart';
import 'package:flutter/material.dart';

class WhatsAppProvider extends ChangeNotifier {
  final WhatsAppRepository repo = WhatsAppRepository();

  WhatsAppSettings? settings;
  bool isLoading = false;

  WhatsAppProvider() {
    load();
  }

  Future<void> load() async {
    try {
      isLoading = true;
      notifyListeners();

      settings = await repo.getWhatsAppSettings();
    } catch (e) {
      debugPrint("WhatsApp error: $e");
    } finally {
      isLoading = false;
      notifyListeners();
    }
  }
}
