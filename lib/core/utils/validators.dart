class Validators {
  static String? username(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter a username';
    }
    final regex = RegExp(r'^[a-z0-9_]{3,20}$');
    if (!regex.hasMatch(value)) {
      return 'Username must be 3–20 chars, lowercase, digits or _ only';
    }
    return null;
  }

  static String? password(String? value) {
    if (value == null || value.isEmpty) {
      return 'Enter a password';
    }
    final regex = RegExp(
      r'^(?=.*[a-z])(?=.*[A-Z])(?=.*\d)(?=.*[@$!%*?&])[A-Za-z\d@$!%*?&]{8,}$',
    );
    if (!regex.hasMatch(value)) {
      return 'Password must be 8+ chars with upper, lower, number & special char';
    }
    return null;
  }

  static String? itemName(String? value) {
    if (value == null || value.trim().isEmpty) return 'Enter item name';
    return null;
  }

  static String? description(String? value) {
    if (value != null && value.length > 200) return 'Max 200 characters';
    return null;
  }

  static String? value(String? value) {
    if (value != null && value.isNotEmpty && double.tryParse(value) == null) {
      return 'Invalid number';
    }
    return null;
  }
}
