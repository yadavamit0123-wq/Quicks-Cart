

import 'package:flutter/cupertino.dart';

import '../repositories/notification_repository.dart';

class UnReadNotificationCounter extends ChangeNotifier {

  int unReadNotificationCounter = 0;

  Future<void> getCount() async {

    var response =
    await NotificationRepository().getAllNotification();

    final notifications = response.data ?? [];

    unReadNotificationCounter = notifications
        .where((e) => e.isChecked == false)
        .length;

    notifyListeners();
  }
}