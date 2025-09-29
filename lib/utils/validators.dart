class Validators {
  // Email validation
  static String? validateEmail(String? value) {
    if (value == null || value.isEmpty) {
      return 'Email is required';
    }

    final emailRegex = RegExp(r'^[\w-\.]+@([\w-]+\.)+[\w-]{2,4}$');
    if (!emailRegex.hasMatch(value)) {
      return 'Enter a valid email address';
    }

    return null;
  }

  // Password validation
  static String? validatePassword(String? value) {
    if (value == null || value.isEmpty) {
      return 'Password is required';
    }

    if (value.length < 6) {
      return 'Password must be at least 6 characters';
    }

    return null;
  }

  // Name validation
  static String? validateName(String? value) {
    if (value == null || value.isEmpty) {
      return 'Name is required';
    }

    if (value.length < 2) {
      return 'Name must be at least 2 characters';
    }

    return null;
  }

  // Number validation
  static String? validateNumber(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }

    final numberRegex = RegExp(r'^\d*\.?\d+$');
    if (!numberRegex.hasMatch(value)) {
      return 'Enter a valid number';
    }

    return null;
  }

  // Positive number validation
  static String? validatePositiveNumber(String? value) {
    final baseValidation = validateNumber(value);
    if (baseValidation != null) {
      return baseValidation;
    }

    final number = double.tryParse(value!);
    if (number == null || number <= 0) {
      return 'Enter a positive number';
    }

    return null;
  }

  // Non-negative number validation
  static String? validateNonNegativeNumber(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Allow empty for optional fields
    }

    final numberRegex = RegExp(r'^\d*\.?\d+$');
    if (!numberRegex.hasMatch(value)) {
      return 'Enter a valid number';
    }

    final number = double.tryParse(value);
    if (number == null || number < 0) {
      return 'Enter a non-negative number';
    }

    return null;
  }

  // Integer validation
  static String? validateInteger(String? value) {
    if (value == null || value.isEmpty) {
      return 'This field is required';
    }

    final number = int.tryParse(value);
    if (number == null) {
      return 'Enter a whole number';
    }

    return null;
  }

  // Positive integer validation
  static String? validatePositiveInteger(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Allow empty for optional fields
    }

    final number = int.tryParse(value);
    if (number == null) {
      return 'Enter a whole number';
    }

    if (number <= 0) {
      return 'Enter a positive whole number';
    }

    return null;
  }

  // Non-negative integer validation
  static String? validateNonNegativeInteger(String? value) {
    if (value == null || value.isEmpty) {
      return null; // Allow empty for optional fields
    }

    final number = int.tryParse(value);
    if (number == null) {
      return 'Enter a whole number';
    }

    if (number < 0) {
      return 'Enter a non-negative number';
    }

    return null;
  }

  // Range validation for numbers
  static String? validateNumberRange(String? value, double min, double max) {
    final baseValidation = validateNumber(value);
    if (baseValidation != null) {
      return baseValidation;
    }

    final number = double.tryParse(value!);
    if (number == null) {
      return 'Enter a valid number';
    }

    if (number < min || number > max) {
      return 'Enter a number between $min and $max';
    }

    return null;
  }

  // Distance validation (for travel)
  static String? validateDistance(String? value) {
    final baseValidation = validatePositiveNumber(value);
    if (baseValidation != null) {
      return baseValidation;
    }

    final distance = double.tryParse(value!);
    if (distance != null && distance > 50000) {
      return 'Distance seems too high. Please check.';
    }

    return null;
  }

  // Weight validation (for food/waste)
  static String? validateWeight(String? value) {
    final baseValidation = validatePositiveNumber(value);
    if (baseValidation != null) {
      return baseValidation;
    }

    final weight = double.tryParse(value!);
    if (weight != null && weight > 1000) {
      return 'Weight seems too high. Please check.';
    }

    return null;
  }

  // Area validation (for home)
  static String? validateArea(String? value) {
    final baseValidation = validatePositiveNumber(value);
    if (baseValidation != null) {
      return baseValidation;
    }

    final area = double.tryParse(value!);
    if (area != null && area > 100000) {
      return 'Area seems too high. Please check.';
    }

    return null;
  }

  // Hours validation (for streaming/activities)
  static String? validateHours(String? value) {
    final baseValidation = validateNonNegativeNumber(value);
    if (baseValidation != null) {
      return baseValidation;
    }

    final hours = double.tryParse(value!);
    if (hours != null && hours > 24) {
      return 'Hours cannot exceed 24 per day';
    }

    return null;
  }

  // Required field validation
  static String? validateRequired(String? value, String fieldName) {
    if (value == null || value.trim().isEmpty) {
      return '$fieldName is required';
    }
    return null;
  }

  // Optional field validation (returns null if empty, validates if not)
  static String? validateOptional(
      String? value, String? Function(String?) validator) {
    if (value == null || value.trim().isEmpty) {
      return null;
    }
    return validator(value);
  }
}
