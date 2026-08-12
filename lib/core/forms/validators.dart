String? validateRequired(final String? value) {
  if (value == null || value.trim().isEmpty) return 'This field is required.';
  return null;
}

String? validateEmail(final String? value) {
  if (value == null || value.trim().isEmpty) return 'This field is required.';
  final pattern = RegExp(r'^[\w.+-]+@[\w-]+\.[\w.]+$');
  if (!pattern.hasMatch(value.trim())) return 'Enter a valid email address.';
  return null;
}

String? validateMinLength(final String? value, {required final int min}) {
  if (value == null || value.length < min) {
    return 'Must be at least $min characters.';
  }
  return null;
}

String? Function(String?) compose(final List<String? Function(String?)> validators) {
  return (final value) {
    for (final v in validators) {
      final error = v(value);
      if (error != null) return error;
    }
    return null;
  };
}

String? validateDni(final String? value) {
  if (value == null || value.trim().isEmpty) return 'This field is required.';
  final pattern = RegExp(r'^\d{8}[A-Za-z]$');
  if (!pattern.hasMatch(value.trim())) return 'Enter a valid DNI.';
  return null;
}

String? validatePassword(final String? value) {
  if (value == null || value.trim().isEmpty) return 'This field is required.';
  if (value.trim().length < 4) return 'Password must be at least 4 characters.';
  return null;
}
