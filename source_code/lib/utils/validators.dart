import 'package:my_school/utils/strings.dart';

String? Function(String?) required({String? message, String field = 'field'}) {
  final error = message ?? AppText.fieldRequired.replaceAll(":field", field);

  return (String? value) {
    if (value == null || value.trim().isEmpty) return error;
    return null;
  };
}

String? minLength(String? value, int length, {String? message}) {
  if (value == null || value.length < length) {
    return message ?? 'Must be at least $length characters';
  }
  return null;
}

String? maxLength(String? value, int length, {String? message}) {
  if (value != null && value.length > length) {
    return message ?? 'Must be at most $length characters';
  }
  return null;
}

String? numeric(String? value, {String message = 'Enter numbers only'}) {
  if (value == null || !RegExp(r'^\d+$').hasMatch(value.trim())) {
    return message;
  }
  return null;
}

String? matches(String? value, String? otherValue, {String message = 'Values do not match'}) {
  if (value != otherValue) return message;
  return null;
}

String? Function(String?) email({bool required = true}) {
  final pattern = RegExp(r'^[\w-.]+@([\w-]+\.)+[\w-]{2,4}$');

  return (String? value) {
    return switch (value) {
      String v when v.trim().isEmpty && required => AppText.emailRequired,
      String v when !pattern.hasMatch(v.trim()) => AppText.emailInvalid,
      _ => null,
    };
  };
}

String? Function(String?) phone({bool required = true}) {
  final pattern = RegExp(r'^\+?\d{7,15}$');

  return (String? value) {
    return switch (value) {
      String v when v.trim().isEmpty && required => AppText.phoneRequired,
      String v when !pattern.hasMatch(v.trim()) => AppText.phoneInvalid,
      _ => null,
    };
  };
}

String? Function(String?) password({bool required = true, bool strong = false, int min = 6, int max = 20}) {
  final RegExp regX = RegExp(r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)[A-Za-z\d]+$');

  return (String? value) {
    return switch (value) {
      String v when v.trim().isEmpty && required => AppText.passwordRequired,
      String v when v.length < min => AppText.passwordMinLength.replaceAll(":min", min.toString()),
      String v when v.length > max => AppText.passwordMaxLength.replaceAll(":max", max.toString()),
      String v when !regX.hasMatch(v) && strong => AppText.passwordComplexity,
      _ => null,
    };
  };
}

/// Combines multiple validators into one.
/// Returns the first error message found, or null if all pass.
String? Function(String?) all(List<String? Function(String?)> validators) {
  return (value) {
    for (final validator in validators) {
      final result = validator(value);
      if (result != null) return result;
    }
    return null;
  };
}
