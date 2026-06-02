class FormValidators {
  const FormValidators._();

  static String? requiredText(String? value, String label) {
    if (value == null || value.trim().isEmpty) {
      return '$label is required';
    }

    return null;
  }

  static String? email(String? value) {
    final requiredError = requiredText(value, 'Email');
    if (requiredError != null) {
      return requiredError;
    }

    final email = value!.trim();
    if (!email.contains('@') || !email.contains('.')) {
      return 'Enter a valid email address';
    }

    return null;
  }

  static String? password(String? value) {
    final requiredError = requiredText(value, 'Password');
    if (requiredError != null) {
      return requiredError;
    }

    if (value!.length < 8) {
      return 'Use at least 8 characters';
    }

    return null;
  }
}
