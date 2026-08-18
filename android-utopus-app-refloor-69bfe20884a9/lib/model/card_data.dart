
// lib/models/card_data.dart

class CardData {
  final String number;
  final String name;
  final String expiry;

  const CardData({
    this.number = '',
    this.name = '',
    this.expiry = '',
  });

  bool get isEmpty => number.isEmpty && name.isEmpty && expiry.isEmpty;

  bool get hasRequiredData => number.isNotEmpty && expiry.isNotEmpty;

  String get last4 {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    if (digits.length < 4) return digits;
    return digits.substring(digits.length - 4);
  }

  /// Returns the number formatted as 4-4-4-4 groups.
  /// Handles Amex 4-6-5.
  String get formattedNumber {
    final digits = number.replaceAll(RegExp(r'\D'), '');
    if (digits.isEmpty) return '';

    // Amex: starts with 34 or 37 → 4-6-5
    if (digits.startsWith('34') || digits.startsWith('37')) {
      final groups = <String>[];

      if (digits.isNotEmpty) {
        groups.add(digits.substring(0, digits.length.clamp(0, 4)));
      }

      if (digits.length > 4) {
        groups.add(digits.substring(4, digits.length.clamp(4, 10)));
      }

      if (digits.length > 10) {
        groups.add(digits.substring(10, digits.length.clamp(10, 15)));
      }

      return groups.join(' ');
    }

    // Standard: 4-4-4-4
    final groups = <String>[];

    for (int i = 0; i < digits.length; i += 4) {
      groups.add(digits.substring(i, (i + 4).clamp(0, digits.length)));
    }

    return groups.join(' ');
  }

  @override
  String toString() {
    return 'CardData(number: ****$last4, name: $name, expiry: $expiry)';
  }
}