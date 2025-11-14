class DeliveryModel {
  final String id;
  final int deliveryNumber;
  final String address;
  final String clientId;
  final String clientEmail;
  final String delivererId;
  final String delivererEmail;
  final String status; // 'pendente' or 'concluida'
  final DateTime createdAt;

  DeliveryModel({
    required this.id,
    required this.deliveryNumber,
    required this.address,
    required this.clientId,
    required this.clientEmail,
    required this.delivererId,
    required this.delivererEmail,
    required this.status,
    required this.createdAt,
  });

  factory DeliveryModel.fromMap(String id, Map<String, dynamic> map) {
    return DeliveryModel(
      id: id,
      deliveryNumber: map['deliveryNumber'] as int,
      address: map['address'] as String,
      clientId: map['clientId'] as String,
      clientEmail: map['clientEmail'] as String,
      delivererId: map['delivererId'] as String,
      delivererEmail: map['delivererEmail'] as String,
      status: map['status'] as String,
      createdAt: DateTime.parse(map['createdAt'] as String),
    );
  }

  Map<String, dynamic> toMap() {
    return {
      'deliveryNumber': deliveryNumber,
      'address': address,
      'clientId': clientId,
      'clientEmail': clientEmail,
      'delivererId': delivererId,
      'delivererEmail': delivererEmail,
      'status': status,
      'createdAt': createdAt.toIso8601String(),
    };
  }
}