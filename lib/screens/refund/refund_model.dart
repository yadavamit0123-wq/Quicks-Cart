
class SimpleApiResponse {
  final bool result;
  final String? message;
  final dynamic data;

  SimpleApiResponse({
    required this.result,
    this.message,
    this.data,
  });

  factory SimpleApiResponse.fromJson(Map<String, dynamic> json) {
    return SimpleApiResponse(
      result: json['status'] == true || json['success'] == true || json['result'] == true,
      message: json['message'],
      data: json['data'],
    );
  }
}

class RefundReason {
  final int id;
  final String reason;

  RefundReason({required this.id, required this.reason});

  factory RefundReason.fromJson(Map<String, dynamic> json) => RefundReason(
    id: json['id'],
    reason: json['reason'],
  );

  @override
  bool operator ==(Object other) =>
      identical(this, other) || other is RefundReason && other.id == id;

  @override
  int get hashCode => id.hashCode;
}

class PaymentInfo {
  final int id;
  final String paymentType;
  final String? bankName;
  final String? accountName;
  final String? accountNumber;
  final String? routingNumber;
  final String? paymentName;
  final String? paymentInstructions;

  PaymentInfo({
    required this.id,
    required this.paymentType,
    this.bankName,
    this.accountName,
    this.accountNumber,
    this.routingNumber,
    this.paymentName,
    this.paymentInstructions,
  });

  factory PaymentInfo.fromJson(Map<String, dynamic> json) => PaymentInfo(
    id: json['id'],
    paymentType: json['payment_type'] ?? '',
    bankName: json['bank_name'],
    accountName: json['account_name'],
    accountNumber: json['account_number'],
    routingNumber: json['routing_number'],
    paymentName: json['payment_name'],
    paymentInstructions: json['payment_instruction'] ?? json['payment_instructions'],
  );

  String get displayLabel {
    final parts = <String>[];
    if (bankName != null && bankName!.isNotEmpty) parts.add(bankName!.toUpperCase());
    if (paymentName != null && paymentName!.isNotEmpty) parts.add(paymentName!);
    if (accountName != null && accountName!.isNotEmpty) parts.add(accountName!);
    if (accountNumber != null && accountNumber!.isNotEmpty) parts.add(accountNumber!);
    if (routingNumber != null && routingNumber!.isNotEmpty) parts.add(routingNumber!);
    return parts.join(', ');
  }
}

class OfflinePayoutMethod {
  final int id;
  final String type;
  final String name;

  OfflinePayoutMethod({
    required this.id,
    required this.type,
    required this.name,
  });

  factory OfflinePayoutMethod.fromJson(Map<String, dynamic> json) =>
      OfflinePayoutMethod(
        id: json['id'],
        type: json['type'],
        name: json['name'],
      );
}
