class Service {
  int? id;
  String name;
  String category;
  DateTime dueDate;
  double amount;
  String? reference;
  String? paymentPortalUrl;
  String? receiptUrl;
  bool isPaid;
  String paymentType; // 'one-time' or 'recurring'
  String? frequency; // 'monthly', 'yearly', etc., null if one-time

  Service({
    this.id,
    required this.name,
    required this.category,
    required this.dueDate,
    required this.amount,
    this.reference,
    this.paymentPortalUrl,
    this.receiptUrl,
    required this.isPaid,
    required this.paymentType,
    this.frequency,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'name': name,
      'category': category,
      'dueDate': dueDate.toIso8601String(),
      'amount': amount,
      'reference': reference,
      'paymentPortalUrl': paymentPortalUrl,
      'receiptUrl': receiptUrl,
      'isPaid': isPaid ? 1 : 0,
      'paymentType': paymentType,
      'frequency': frequency,
    };
  }

  factory Service.fromJson(Map<String, dynamic> json) {
    return Service(
      id: json['id'],
      name: json['name'],
      category: json['category'],
      dueDate: DateTime.parse(json['dueDate']),
      amount: json['amount'],
      reference: json['reference'],
      paymentPortalUrl: json['paymentPortalUrl'],
      receiptUrl: json['receiptUrl'],
      isPaid: json['isPaid'] == 1,
      paymentType: json['paymentType'],
      frequency: json['frequency'],
    );
  }
}