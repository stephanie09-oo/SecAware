class ResetCodeResponseModel {
  final String resetToken;
  final int expiresInMinutes;

  const ResetCodeResponseModel({
    required this.resetToken,
    required this.expiresInMinutes,
  });

  factory ResetCodeResponseModel.fromJson(
      Map<String, dynamic> json,
      ) {
    return ResetCodeResponseModel(
      resetToken: json['resetToken'] as String,
      expiresInMinutes: json['expiresInMinutes'] as int,
    );
  }
}
