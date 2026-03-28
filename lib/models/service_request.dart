
class ServiceRequest {
  final int id;
  final String type;
  final String fullName;
  final String phone;
  final String address;
  final String model;
  final String size;
  final String? paymentMethod;
  final String status;
  final double price;
  final String? scheduledAt;
  final String? serialNumber;
  final String? issueDescription;
  final bool urgent;
  final bool includeOutdoorUnit;

  ServiceRequest({
    required this.id,
    required this.type,
    required this.fullName,
    required this.phone,
    required this.address,
    required this.model,
    required this.size,
    this.paymentMethod,
    required this.status,
    required this.price,
    this.scheduledAt,
    this.serialNumber,
    this.issueDescription,
    required this.urgent,
    required this.includeOutdoorUnit,
  });

  factory ServiceRequest.fromJson(Map<String, dynamic> json) => ServiceRequest(
    id: json['id'],
    type: json['type'],
    fullName: json['full_name'],
    phone: json['phone'],
    address: json['address'],
    model: json['model'] ?? '',
    size: json['size'] ?? '',
    paymentMethod: json['payment_method'],
    status: json['status'] ?? 'Primljeno',
    price: (json['price'] ?? 0).toDouble(),
    scheduledAt: json['scheduled_at'],
    serialNumber: json['serial_number'],
    issueDescription: json['issue_description'],
    urgent: json['urgent'] == true || json['urgent'] == 1,
    includeOutdoorUnit: json['include_outdoor_unit'] == true || json['include_outdoor_unit'] == 1,
  );
}
