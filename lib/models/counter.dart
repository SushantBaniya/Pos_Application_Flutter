class CounterResponse {
  final int id;
  final int? businessId;
  final String businessName;
  final int? counterNumber;
  final String? location;

  CounterResponse({
    required this.id,
    required this.businessId,
    required this.businessName,
    required this.counterNumber,
    required this.location,
  });

  factory CounterResponse.fromJson(Map<String, dynamic> json) {
    final counterJson = json['data'] is Map
        ? Map<String, dynamic>.from(json['data'] as Map)
        : json;
    return CounterResponse(
      id: counterJson['id'] as int,
      businessId: counterJson['business_id'] as int?,
      businessName: counterJson['business_name'] as String,
      counterNumber: counterJson['counter_number'] as int?,
      location: counterJson['location'] as String?,
    );
  }
}

class CounterRequest {
  final int? counterNumber;
  final String? location;

  CounterRequest({this.counterNumber, this.location});

  Map<String, dynamic> toJson() {
    return {'counter_number': counterNumber, 'location': location};
  }
}
