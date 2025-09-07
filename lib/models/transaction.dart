class Transaction {
  final int? id;
  final String date;
  final double total;
  final String paymentMethod;

  Transaction({
    this.id,
    required this.date,
    required this.total,
    required this.paymentMethod,
  });

  Map<String, dynamic> toMap() {
    return {
      'id': id,
      'date': date,
      'total': total,
      'payment_method': paymentMethod,
    };
  }

  factory Transaction.fromMap(Map<String, dynamic> map) {
    return Transaction(
      id: map['id'],
      date: map['date'],
      total: map['total'],
      paymentMethod: map['payment_method'],
    );
  }
}