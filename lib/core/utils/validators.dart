/// Reusable form-field validators (return null when valid, else an error msg).
class Validators {
  Validators._();

  /// A required, non-negative number (decimals allowed).
  static String? requiredAmount(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return 'Required';
    final n = double.tryParse(v);
    if (n == null) return 'Enter a valid number';
    if (n < 0) return 'Cannot be negative';
    return null;
  }

  /// An optional, non-negative number; empty is treated as zero.
  static String? optionalAmount(String? value) {
    final v = value?.trim() ?? '';
    if (v.isEmpty) return null;
    final n = double.tryParse(v);
    if (n == null) return 'Enter a valid number';
    if (n < 0) return 'Cannot be negative';
    return null;
  }
}
