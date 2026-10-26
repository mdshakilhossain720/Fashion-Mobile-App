/// Form validators for demo forms. Each returns `null` when valid.
abstract final class Validators {
  static String? required(String? v, [String field = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$field is required' : null;

  static String? name(String? v) {
    final r = required(v, 'Name');
    if (r != null) return r;
    return v!.trim().length < 3 ? 'Please enter your full name' : null;
  }

  static String? email(String? v) {
    final r = required(v, 'Email');
    if (r != null) return r;
    final ok = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.-]+$').hasMatch(v!.trim());
    return ok ? null : 'Enter a valid email address';
  }

  /// Bangladeshi mobile numbers: 01XXXXXXXXX (optionally +880 prefixed).
  static String? phone(String? v) {
    final r = required(v, 'Phone number');
    if (r != null) return r;
    final digits = v!.replaceAll(RegExp(r'[\s-]'), '');
    final ok = RegExp(r'^(\+?880)?01[3-9]\d{8}$').hasMatch(digits);
    return ok ? null : 'Enter a valid number, e.g. 01712345678';
  }

  static String? password(String? v) {
    final r = required(v, 'Password');
    if (r != null) return r;
    return v!.length < 6 ? 'Use at least 6 characters' : null;
  }

  static String? minLength(String? v, int min, String field) {
    final r = required(v, field);
    if (r != null) return r;
    return v!.trim().length < min
        ? '$field must be at least $min characters'
        : null;
  }
}
