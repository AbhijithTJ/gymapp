class Payment {
  final String id;
  final String memberId;
  final double amount;
  final String paymentMethod; // 'cash' or 'google_pay'
  final String? transactionId; // Optional for Google Pay
  final DateTime paymentDate;
  final String type; // 'initial' or 'renewal'
  final DateTime? createdAt;

  Payment({
    required this.id,
    required this.memberId,
    required this.amount,
    required this.paymentMethod,
    this.transactionId,
    required this.paymentDate,
    required this.type,
    this.createdAt,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'memberId': memberId,
      'amount': amount,
      'paymentMethod': paymentMethod,
      'transactionId': transactionId,
      'paymentDate': paymentDate.toIso8601String(),
      'type': type,
      'createdAt': createdAt?.toIso8601String(),
    };
  }

  factory Payment.fromMap(Map<String, dynamic> map) {
    return Payment(
      id: map['id'] ?? '',
      memberId: map['memberId'] ?? '',
      amount: (map['amount'] ?? 0).toDouble(),
      paymentMethod: map['paymentMethod'] ?? 'cash',
      transactionId: map['transactionId'],
      paymentDate: DateTime.parse(map['paymentDate'] ?? DateTime.now().toIso8601String()),
      type: map['type'] ?? 'renewal',
      createdAt: map['createdAt'] != null ? DateTime.parse(map['createdAt']) : null,
    );
  }
}
