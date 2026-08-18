// lib/models/cheque_data.dart

class ChequeData {
  final String routing;
  final String account;
  final String checkNumber;

  const ChequeData({
    this.routing = '',
    this.account = '',
    this.checkNumber = '',
  });

  bool get isEmpty =>
      routing.isEmpty && account.isEmpty && checkNumber.isEmpty;

  bool get hasRequiredData =>
      routing.isNotEmpty && account.isNotEmpty;

  String get accountLast4 {
    if (account.length < 4) return account;
    return account.substring(account.length - 4);
  }

  @override
  String toString() {
    return 'ChequeData('
        'hasRouting: ${routing.isNotEmpty}, '
        'accountLast4: $accountLast4, '
        'hasCheckNumber: ${checkNumber.isNotEmpty}'
        ')';
  }
}