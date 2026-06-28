class ApiError implements Exception {
  final String message;
  final int code;
  final Map<String, dynamic>? errors;

  ApiError(this.message, {this.errors, this.code = 400});

  @override
  String toString() {
    final buffer = StringBuffer('ApiError: $message');

    if (errors != null && errors!.isNotEmpty) {
      buffer.write(', Errors: $errors');
    }

    if (code != 400) {
      buffer.write(', Code: $code');
    }

    return buffer.toString();
  }
}
