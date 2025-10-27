class SensitiveDataModel {
  final String userId;
  final String accessToken;
  final String refreshToken;
  final Map<String, dynamic> additionalData;

  SensitiveDataModel({
    required this.userId,
    required this.accessToken,
    required this.refreshToken,
    this.additionalData = const {},
  });

  Map<String, dynamic> toJson() {
    return {
      'userId': userId,
      'accessToken': accessToken,
      'refreshToken': refreshToken,
      'additionalData': additionalData,
    };
  }

  factory SensitiveDataModel.fromJson(Map<String, dynamic> json) {
    return SensitiveDataModel(
      userId: json['userId'] ?? '',
      accessToken: json['accessToken'] ?? '',
      refreshToken: json['refreshToken'] ?? '',
      additionalData: json['additionalData'] ?? {},
    );
  }
}