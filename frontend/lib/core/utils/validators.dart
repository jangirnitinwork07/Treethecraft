class Validators {
  Validators._();

  static final _email = RegExp(r'^[^\s@]+@[^\s@]+\.[^\s@]{2,}$');
  static final _phone = RegExp(r'^\+?[0-9][0-9\s-]{8,16}[0-9]$');
  static final _pincode = RegExp(r'^[1-9][0-9]{5}$');

  static String? required(String? v, [String field = 'This field']) =>
      (v == null || v.trim().isEmpty) ? '$field is required' : null;

  static String? minLength(String? v, int min, [String field = 'This field']) {
    final r = required(v, field);
    if (r != null) return r;
    return v!.trim().length < min ? '$field must be at least $min characters' : null;
  }

  static String? email(String? v, {bool optional = false}) {
    if (v == null || v.trim().isEmpty) return optional ? null : 'Email is required';
    return _email.hasMatch(v.trim()) ? null : 'Enter a valid email';
  }

  static String? phone(String? v, {bool optional = false, String field = 'Phone number'}) {
    if (v == null || v.trim().isEmpty) return optional ? null : '$field is required';
    return _phone.hasMatch(v.trim()) ? null : 'Enter a valid $field (10 digits)';
  }

  static String? pincode(String? v) {
    if (v == null || v.trim().isEmpty) return 'PIN code is required';
    return _pincode.hasMatch(v.trim()) ? null : 'Enter a valid 6-digit PIN code';
  }

  static String? positiveInt(String? v, [String field = 'Value']) {
    final r = required(v, field);
    if (r != null) return r;
    final n = int.tryParse(v!.trim());
    return (n == null || n <= 0) ? '$field must be a whole number above 0' : null;
  }
}
