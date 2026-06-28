class ApiResponse {
  final bool success;
  final dynamic data;
  final String? message;
  final int code;

  ApiResponse({this.success = true, this.data, this.message, this.code = 200});

  /// Creates an ApiResponse object from a JSON map
  factory ApiResponse.fromJson(Map<String, dynamic> json) {
    return ApiResponse(
      success: json['success'] ?? false,
      data: json['data'] ?? {},
      message: json['message'] ?? 'Request successful',
      code: json['code'] ?? 200,
    );
  }

  /// Converts the ApiResponse object to a JSON map
  Map<String, dynamic> toJson() {
    return {'success': success, 'data': data, 'message': message, 'code': code};
  }
}
