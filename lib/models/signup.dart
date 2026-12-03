class SignupRequest {
  String? username;
  String? email;
  String? password;
  String? phoneNumber;
  String? businessName;

  SignupRequest({
    this.username,
    this.email,
    this.password,
    this.phoneNumber,
    this.businessName,
  });

  Map<String, dynamic> toJson() {
    return {
      'username': username,
      'email': email,
      'password': password,
      'phone_number': phoneNumber,
      'business_name': businessName,
    };
  }
}

class SignupResponse {
  final String message;

  SignupResponse({required this.message});

  factory SignupResponse.fromJson(Map<String, dynamic> json) {
    return SignupResponse(message: json['message'] as String);
  }
}
