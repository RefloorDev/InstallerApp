class FormValidator {
  String? validateEmail(String? email) {
    if (email == null) return null;

    RegExp exp = new RegExp(
        r"[a-z0-9!#$%&'*+/=?^_`{|}~-]+(?:\.[a-z0-9!#$%&'*+/=?^_`{|}~-]+)*@(?:[a-z0-9](?:[a-z0-9-]*[a-z0-9])?\.)+[a-z0-9](?:[a-z0-9-]*[a-z0-9])?");
    Iterable<RegExpMatch> matches = exp.allMatches(email);

    if (email.isEmpty) {
      return "Email can't be empty";
    } else if (email.trim().length == 0) {
      return "Email can't contain only spaces";
    } else if (matches.length <= 0) {
      return "Email is invalid";
    } else {
      return '';
    }
  }

  String? validatePassword(String? password) {
    if (password == null) return null;

    if (password.isEmpty) {
      return "Password can't be empty";
    } else if (password.trim().length == 0) {
      return "Password can't contain only spaces";
    } else if (password.length > 25) {
      return "Password can't contain more than 25 characters";
    } else if (password.length < 8) {
      return "Password must contain at least 8 characters";
    } else {
      return null;
    }
  }

  String? validatePasswords(String? pass, String? confirmPass) {
    if (pass != confirmPass) {
      return "Passwords don't match";
    }

    return null;
  }

  String? isValidMobileNumber(String input) {
    final RegExp regex = RegExp(r'^[0-9]{10}$');

    return regex.hasMatch(input)==true?'':'Invalid Mobile Number';
  }

  String? validateName(String? name) {
    return name!.isNotEmpty ? null : "Name can't be empty";
  }

  String? validateField(String? name) {
    return name!.isNotEmpty ? null : "Field can't be empty";
  }
  String? isValidPIN(String input) {
    final RegExp regex = RegExp(r'^[0-9]{6}$');

    if (regex.hasMatch(input)) {
      return null;
    } else {
      return 'Invalid PIN Code';
    }
  }

  String? validateAccount(String? pass, String? confirmPass) {
    if (pass != confirmPass) {
      return "Passwords don't match";
    }

    return null;
  }

  String? validateGender(String? value) {
    if (value!.isEmpty) {
      return "Gender can't be empty";
    } else if (value.trim().length == 0) {
      return "Gender can't contain only spaces";
    } else if (value.toString()!='male'&&value.toString()!='female') {
      return "Gender is invalid";
    } else {
      return null;
    }
  }

  String? validateAge(String? age) {
    return age!.isNotEmpty ? null : "Age can't be empty";
  }
  bool isValidPAN(String input) {
    final RegExp regex = RegExp(r'^[A-Z]{5}[0-9]{4}[A-Z]{1}$');
    return regex.hasMatch(input);
  }


  String? isValidAadhaar(String input) {
    final RegExp regex = RegExp(r'^[0-9]{12}$');
    if (regex.hasMatch(input)) {
      return null;
    } else {
      return 'Invalid Aadhaar card number';
    }
  }

}
extension StringValidationExtension on String? {

  bool get isNotNullOrEmpty {
    var current = this;
    if (current != null) return current.isNotEmpty;

    return false;
  }
}

class LuhnValidator {
  static bool validate(String number) {
    int sum = 0;
    bool alternate = false;
    for (int i = number.length - 1; i >= 0; i--) {
      int n = int.parse(number[i]);
      if (alternate) {
        n *= 2;
        if (n > 9) {
          n = (n % 10) + 1;
        }
      }
      sum += n;
      alternate = !alternate;
    }
    return sum % 10 == 0;
  }
}

class CardValidationResult {
  final bool isValid;
  final String errorMessage;
  CardValidationResult(this.isValid, this.errorMessage);
}

class CheckValidationResult {
  final bool isValid;
  final String errorMessage;
  CheckValidationResult(this.isValid, this.errorMessage);
}

class ACHValidationResult {
  final bool isValid;
  final String errorMessage;
  ACHValidationResult(this.isValid, this.errorMessage);
}

CardValidationResult validateForCard({
  required String accountHolderName,
  required String cardNumber,
  required String expiryDate,
  required String cvvOrPin,
}) {
  if (accountHolderName.trim().isEmpty) {
    return CardValidationResult(false, "Please enter account holder name");
  }

  final rawCardNumber = cardNumber.replaceAll(' ', '');
  if (rawCardNumber.isEmpty) {
    return CardValidationResult(false, "Please enter card number");
  }

  final numericRegex = RegExp(r'^[0-9]+$');
  if (!numericRegex.hasMatch(rawCardNumber) || (rawCardNumber.length < 15 || rawCardNumber.length > 16)) {
    return CardValidationResult(false, "Please enter valid card number");
  }

  if (!LuhnValidator.validate(rawCardNumber)) {
    return CardValidationResult(false, "Please enter valid card number");
  }

  if (expiryDate.trim().isEmpty) {
    return CardValidationResult(false, "Please enter expiry date");
  }

  final expiryParts = expiryDate.replaceAll(' ', '').split('/');
  if (expiryParts.length != 2) {
    return CardValidationResult(false, "Please enter expiry date");
  }

  final int? expMonth = int.tryParse(expiryParts[0]);
  final int? expYear = int.tryParse(expiryParts[1]);
  if (expMonth == null || expYear == null || expMonth < 1 || expMonth > 12) {
    return CardValidationResult(false, "Please enter expiry date");
  }

  final now = DateTime.now();
  final currentYear = now.year % 100;
  final currentMonth = now.month;
  if (expYear < currentYear || (expYear == currentYear && expMonth < currentMonth)) {
    return CardValidationResult(false, "The card entered is expired");
  }

  final rawCvvOrPin = cvvOrPin.trim();
  if (rawCvvOrPin.isEmpty) {
    return CardValidationResult(false, "Please enter cvv/pin number");
  }

  if (!numericRegex.hasMatch(rawCvvOrPin) || (rawCvvOrPin.length < 3 || rawCvvOrPin.length > 4)) {
    return CardValidationResult(false, "Please enter correct cvv/pin number");
  }

  return CardValidationResult(true, "");
}

CheckValidationResult validateForCheck({
  required String checkNumber,
  required String accountNumber,
  required String routingNumber,
}) {
  final numericRegex = RegExp(r'^[0-9]+$');

  if (checkNumber.trim().isEmpty) {
    return CheckValidationResult(false, "Please enter check number");
  }
  if (!numericRegex.hasMatch(checkNumber.trim())) {
    return CheckValidationResult(false, "please enter correct check number");
  }

  final rawAccountNumber = accountNumber.replaceAll(' ', '');
  if (rawAccountNumber.isEmpty) {
    return CheckValidationResult(false, "Please enter account number");
  }
  if (!numericRegex.hasMatch(rawAccountNumber)) {
    return CheckValidationResult(false, "Please enter correct account number");
  }

  if (routingNumber.trim().isEmpty) {
    return CheckValidationResult(false, "Please enter routine number");
  }
  if (!numericRegex.hasMatch(routingNumber.trim())) {
    return CheckValidationResult(false, "Please enter correct routing number");
  }

  return CheckValidationResult(true, "");
}

ACHValidationResult validateForACH({
  required String? accountType,
  required String bankAccountNumber,
  required String routingNumber,
}) {
  final numericRegex = RegExp(r'^[0-9]+$');

  if (accountType == null || accountType.trim().isEmpty) {
    return ACHValidationResult(false, "Please select an account type");
  }

  final rawBankAccountNumber = bankAccountNumber.replaceAll(' ', '');
  if (rawBankAccountNumber.isEmpty) {
    return ACHValidationResult(false, "Please enter bank account number");
  }
  if (!numericRegex.hasMatch(rawBankAccountNumber)) {
    return ACHValidationResult(false, "Please enter a valid bank account number");
  }

  if (routingNumber.trim().isEmpty) {
    return ACHValidationResult(false, "Please enter routing number");
  }
  if (!numericRegex.hasMatch(routingNumber.trim())) {
    return ACHValidationResult(false, "Please enter a valid routing number");
  }
  if (routingNumber.trim().length != 9) {
    return ACHValidationResult(false, "Routing number must be exactly 9 digits");
  }

  return ACHValidationResult(true, "");
}