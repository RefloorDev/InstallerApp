import 'package:dart_jsonwebtoken/dart_jsonwebtoken.dart';

// Sales App JWT secret — HS256 algorithm, provided by backend team
const kPaymentJwtSecret = 'SflKxwRJSMeKKF2QT4fwpMeJf36POk6yJV_adQssw5c';

String buildPaymentSecret({
  required String paymentMethod,
  required double amount,
  String cardName = '',
  String cardNumber = '',
  String expiry = '',
  String cvv = '',
  String checkNumber = '',
  String bankAccountNumber = '',
  String bankRoutingNumber = '',
  String acctType = '',
}) {
  // expiry input is "MM / YY" — convert to "MM-20YY"
  String expiryFormatted = '';
  if (expiry.isNotEmpty) {
    final parts = expiry.replaceAll(' ', '').split('/');
    expiryFormatted = parts.length == 2 ? '${parts[0]}-20${parts[1]}' : expiry;
  }

  final jwt = JWT({
    'expiry_date': expiryFormatted,
    'payment_method': paymentMethod,
    'card_name': cardName,
    'check_routing_number': checkNumber.isNotEmpty ? bankRoutingNumber : '',
    'bank_account_number': bankAccountNumber,
    'bank_routing_number': bankRoutingNumber,
    'check_account_number': checkNumber.isNotEmpty ? bankAccountNumber : '',
    'acct_type': acctType,
    'card_pinorcvv': cvv,
    'card_number': cardNumber,
    'pay_later': 0,
    'check_number': checkNumber,
    'down_payment_amount': amount,
  });
  return jwt.sign(SecretKey(kPaymentJwtSecret));
}
