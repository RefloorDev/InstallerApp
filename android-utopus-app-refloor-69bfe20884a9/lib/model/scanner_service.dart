// lib/services/scanner_service.dart

import 'package:flutter/foundation.dart';
import 'package:scanbot_sdk/scanbot_sdk.dart';

import '../model/card_data.dart';
import '../model/cheque_data.dart';

class ScannerService {
  // ─────────────────────────────────────────────────────────────
  // Credit Card
  // ─────────────────────────────────────────────────────────────

  static Future<CardData> scanCard({
    String cardType = "Credit Card",
  }) async {
    return _scanCardOnce(cardType);
  }

  static Future<CardData> _scanCardOnce(String cardType) async {
    try {
      final config = CreditCardScannerScreenConfiguration();
      final lowerCardType = cardType.toLowerCase();

      // Transparent gradient top bar — only Cancel button visible
      config.topBar.mode = TopBarMode.GRADIENT;
      config.topBar.backgroundColor = ScanbotColor('#0F0F75');
      config.topBar.statusBarMode = StatusBarMode.LIGHT;
      config.topBar.cancelButton.text = 'Cancel';
      config.topBar.cancelButton.foreground.color = ScanbotColor('#FFFFFFFF');
      config.topBar.cancelButton.foreground.iconVisible = false;

      config.actionBar.flashButton.visible = true;
      config.actionBar.flipCameraButton.visible = true;

      config.scanningProgress.enabled = false;
      config.scannerConfiguration.useDocumentDetector = false;
      config.topBar.title.visible = false;

      config.scanStatusUserGuidance.title.text =
          "Looking for $lowerCardType...";
      
      config.scanStatusUserGuidance.statesTitles.scanningProgress = "Scanning the $lowerCardType...";

      config.scanStatusUserGuidance.statesTitles.noCardFound = "No $lowerCardType found";

      config.localization.topUserGuidance =
          "Point the camera at the $lowerCardType";

      config.actionBar.zoomButton.visible = false;
      config.cameraConfiguration.touchToFocusEnabled = true;
      config.exampleOverlayVisible = false;
      config.scanIncompleteDataTimeout = 1500;

      config.introScreen.title.text = "How to scan $lowerCardType";

      config.introScreen.explanation.text =
          "To quickly and securely input your $lowerCardType details, please hold your device over the $lowerCardType so that the camera aligns with the numbers on the front of the card.\n\n"
          "The scanner will guide you to the optimal scanning position. Once the scan is complete, your card details will automatically be extracted and processed.\n\n"
          "Press 'Start Scanning' to begin.";

      config.introScreen.doneButton.background.fillColor = ScanbotColor("#292562");

      config.introScreen.backgroundColor = ScanbotColor("#d5d5db");

      final result = await ScanbotSdk.creditCard.startScanner(config);

      switch (result) {
        case Ok():
          return _parseCardResult(result.value);
        case Error():
        case Cancel():
          return const CardData();
      }
    } catch (_) {
      return const CardData();
    }
  }

  static CardData _parseCardResult(CreditCardScannerUiResult uiResult) {
    final genericDoc = uiResult.creditCard;

    if (genericDoc == null) {
      return const CardData();
    }

    final card = CreditCard(genericDoc);

    final numberRaw = card.cardNumber.value?.text ?? '';
    final nameRaw = card.cardholderName?.value?.text ?? '';
    final expiryRaw = card.expiryDate?.value?.text ?? '';

    final number = _digitsOnly(numberRaw);
    final name = _cleanText(nameRaw);
    final expiry = _cleanText(expiryRaw);

    if (number.isEmpty && expiry.isEmpty && name.isEmpty) {
      return const CardData();
    }

    final data = CardData(
      number: number,
      name: name,
      expiry: expiry,
    );

    _logCardData(data);

    if (!_isValidCardData(data)) {
      return const CardData();
    }

    return data;
  }

  static bool _isValidCardData(CardData data) {
    final number = _digitsOnly(data.number);

    if (number.length < 13 || number.length > 19) {
      return false;
    }

    if (!_isValidLuhn(number)) {
      return false;
    }

    if (data.expiry.trim().isEmpty) {
      return false;
    }

    return true;
  }

  static bool _isValidLuhn(String number) {
    if (number.isEmpty) return false;

    int sum = 0;
    bool alternate = false;

    for (int i = number.length - 1; i >= 0; i--) {
      final digit = int.tryParse(number[i]);
      if (digit == null) return false;

      var value = digit;

      if (alternate) {
        value *= 2;
        if (value > 9) value -= 9;
      }

      sum += value;
      alternate = !alternate;
    }

    return sum % 10 == 0;
  }

  // ─────────────────────────────────────────────────────────────
  // Cheque
  // ─────────────────────────────────────────────────────────────

  static Future<ChequeData> scanCheque() async {
    return _scanChequeOnce();
  }

  static Future<ChequeData> _scanChequeOnce() async {
    try {
      final config = CheckScannerScreenConfiguration();

      config.topBar.mode = TopBarMode.GRADIENT;
      config.topBar.backgroundColor = ScanbotColor('#0F0F75');
      config.topBar.statusBarMode = StatusBarMode.LIGHT;
      config.topBar.cancelButton.text = 'Cancel';
      config.topBar.cancelButton.foreground.color = ScanbotColor('#FFFFFFFF');
      config.topBar.cancelButton.foreground.iconVisible = false;
      config.topBar.title.visible = false;

      config.actionBar.flashButton.visible = true;
      config.actionBar.flipCameraButton.visible = true;

      config.scanningProgress.enabled = false;
      config.exampleOverlayVisible = false;

      config.actionBar.zoomButton.visible = false;
      config.cameraConfiguration.touchToFocusEnabled = true;
      config.successOverlay.timeout = 1500;

      final result = await ScanbotSdk.check.startScanner(config);

      switch (result) {
        case Ok():
          return _parseChequeResult(result.value);
        case Error():
        case Cancel():
          return const ChequeData();
      }
    } catch (_) {
      return const ChequeData();
    }
  }

  static ChequeData _parseChequeResult(CheckScannerUiResult uiResult) {
    final genericDoc = uiResult.check;
    if (genericDoc == null) return const ChequeData();

    String routing = '';
    String account = '';
    String checkNumber = '';
    String rawString = '';

    for (final field in genericDoc.fields) {
      final fieldName = (field.type.name ?? '').toLowerCase();
      final rawValue = field.value?.text ?? '';
      final value = _cleanMicrValue(rawValue);

      _safeDebug('[Scanner] field: "$fieldName" → "$value"');

      if (value.isEmpty) continue;

      // Routing / transit / sort
      if (fieldName.contains('transit') ||
          fieldName.contains('routing') ||
          fieldName.contains('sort')) {
        routing = value;
      }
      // Account
      else if (fieldName.contains('account')) {
        account = value;
      }
      // Check number — explicit field names
      else if (fieldName.contains('checknumber') ||
          fieldName.contains('check_number') ||
          fieldName.contains('serial')) {
        checkNumber = value;
      }
      // Raw string — keep original with delimiters for parsing
      else if (fieldName.contains('rawstring') ||
          fieldName.contains('raw_string')) {
        rawString = rawValue.trim();
      }
      // auxOnUs fallback
      else if (fieldName.contains('auxiliary') ||
          fieldName.contains('aux_on_us') ||
          fieldName.contains('auxonus') ||
          fieldName.contains('onus')) {
        if (checkNumber.isEmpty) checkNumber = value;
      }
    }

    // If still empty, try to extract from rawstring
    if (checkNumber.isEmpty && rawString.isNotEmpty) {
      checkNumber = _extractCheckNumberFromRaw(rawString);
    }

    if (routing.isEmpty && account.isEmpty && checkNumber.isEmpty) {
      return const ChequeData();
    }

    final data = ChequeData(
      routing: routing,
      account: account,
      checkNumber: checkNumber,
    );

    _logChequeData(data);
    return data;
  }

  static String _extractCheckNumberFromRaw(String raw) {
    // Normalise MICR symbols to ASCII delimiters
    final normalised = raw
        .replaceAll('\u2446', 'T') // ⑆ transit
        .replaceAll('\u2448', 'U') // ⑈ on-us
        .replaceAll('\u2447', 'A') // ⑇ amount
        .replaceAll(' ', '');

    // Indian format: starts with UU → extract first UU-delimited segment
    if (normalised.startsWith('UU')) {
      final inner = normalised.replaceFirst('UU', '');
      final end = inner.indexOf('UU');
      if (end > 0) {
        final candidate = inner.substring(0, end).replaceAll(RegExp(r'\D'), '');
        if (candidate.length >= 4 && candidate.length <= 10) return candidate;
      }
    }

    // US format: split on T+ → first segment is check number
    final parts = normalised.split(RegExp(r'T+'));
    if (parts.isNotEmpty) {
      final candidate = parts.first.replaceAll(RegExp(r'\D'), '');
      if (candidate.length >= 4 && candidate.length <= 10) return candidate;
    }

    return '';
  }

  // ─────────────────────────────────────────────────────────────
  // Captured Data Logs Only
  // ─────────────────────────────────────────────────────────────

  static void _logCardData(CardData data) {
    _safeDebug('[Scanner] Card data captured');
    _safeDebug(
        '[Scanner]   number digits : ${_digitsOnly(data.number).length}');
    _safeDebug(
        '[Scanner]   name          : ${data.name.isEmpty ? "<empty>" : data.name}');
    _safeDebug(
        '[Scanner]   expiry        : ${data.expiry.isEmpty ? "<empty>" : data.expiry}');
    _safeDebug(
        '[Scanner]   luhnOk        : ${_isValidLuhn(_digitsOnly(data.number))}');
  }

  static void _logChequeData(ChequeData data) {
    _safeDebug('[Scanner] Cheque data captured');
    _safeDebug(
        '[Scanner]   routing     : ${data.routing.isEmpty ? "<empty>" : "***"}');
    _safeDebug(
        '[Scanner]   account     : ${data.account.isEmpty ? "<empty>" : "***"}');
    _safeDebug(
        '[Scanner]   checkNumber : ${data.checkNumber.isEmpty ? "<empty>" : data.checkNumber}');
  }

  // ─────────────────────────────────────────────────────────────
  // String Helpers
  // ─────────────────────────────────────────────────────────────

  static String _digitsOnly(String value) {
    return value.replaceAll(RegExp(r'\D'), '');
  }

  static String _cleanText(String value) {
    return value.trim().replaceAll(RegExp(r'\s+'), ' ');
  }

  static String _cleanMicrValue(String value) {
    return value
        .trim()
        .replaceAll(RegExp(r'[^0-9A-Za-z]'), '')
        .replaceAll(RegExp(r'\s+'), '');
  }

  static void _safeDebug(String message) {
    if (kDebugMode) {
      debugPrint(message);
    }
  }
}
