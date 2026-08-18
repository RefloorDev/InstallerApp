import 'dart:async';
import 'dart:io';
import 'package:reflore/common/utilites/payment_jwt.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:get/get.dart';
import 'package:google_fonts/google_fonts.dart';
import 'package:reflore/common/button/my_button.dart';
import 'package:reflore/common/dialog/common_dialog.dart';
import 'package:reflore/common/label/item_label_text.dart';
import 'package:reflore/common/utilites/reflore_colors.dart';
import 'package:reflore/common/utilites/strings.dart';
import 'package:reflore/model/appointment_data.dart';
import 'package:reflore/pages/installer/bloc/installer_bloc.dart';
import 'package:intl/intl.dart' hide TextDirection;
import 'package:connectivity_plus/connectivity_plus.dart';
import 'package:reflore/common/utilites/common_data.dart';
import 'package:reflore/common/load_container/load_container.dart';
import 'package:reflore/repositories/dashboard/dashboard_api.dart';
import 'package:reflore/common/utilites/logger.dart';
import 'package:reflore/common/utilites/network_speed.dart';
import 'package:reflore/repositories/end_point/end_point.dart';
import 'package:reflore/model/scanner_service.dart';
import 'package:reflore/model/card_data.dart';

enum CardField { none, name, number, expiry, cvvOrPin }

Future paymentOptionDebitCardDialog(
  BuildContext context, {
  required String paymentMethod, // "Debit Card"
  required AppointmentData data,
  required InstallerDetailsBloc bloc,
  required Function(bool isVerify) onClick,
}) {
  final TextEditingController nameController = TextEditingController();
  final TextEditingController cardNumberController = TextEditingController();
  final TextEditingController expiryController = TextEditingController();
  final TextEditingController pinController = TextEditingController();
  final ValueNotifier<bool> showPreview = ValueNotifier(false);
  final ValueNotifier<bool> isChecked = ValueNotifier(false);
  final ValueNotifier<bool> isScanning = ValueNotifier(false);
  bool isProcessing = false;

  final FocusNode nameFocusNode = FocusNode();
  final FocusNode cardNumberFocusNode = FocusNode();
  final FocusNode expiryFocusNode = FocusNode();
  final FocusNode pinFocusNode = FocusNode();
  final ValueNotifier<CardField> focusedField = ValueNotifier(CardField.none);

  nameFocusNode.addListener(() {
    if (nameFocusNode.hasFocus) {
      focusedField.value = CardField.name;
    } else if (focusedField.value == CardField.name) {
      focusedField.value = CardField.none;
    }
  });

  cardNumberFocusNode.addListener(() {
    if (cardNumberFocusNode.hasFocus) {
      focusedField.value = CardField.number;
    } else if (focusedField.value == CardField.number) {
      focusedField.value = CardField.none;
    }
  });

  expiryFocusNode.addListener(() {
    if (expiryFocusNode.hasFocus) {
      focusedField.value = CardField.expiry;
    } else if (focusedField.value == CardField.expiry) {
      focusedField.value = CardField.none;
    }
  });

  pinFocusNode.addListener(() {
    if (pinFocusNode.hasFocus) {
      focusedField.value = CardField.cvvOrPin;
    } else if (focusedField.value == CardField.cvvOrPin) {
      focusedField.value = CardField.none;
    }
  });

  return showGeneralDialog(
    context: context,
    barrierColor: RefloreColors.app_bg,
    barrierDismissible: false,
    transitionDuration: const Duration(milliseconds: 400),
    pageBuilder: (context, __, ___) {
      return Scaffold(
        backgroundColor: RefloreColors.app_bg,
        appBar: AppBar(
          backgroundColor: RefloreColors.toolbarColor,
          centerTitle: true,
          leading: IconButton(
            icon: const Icon(Icons.arrow_back_ios_new, color: Colors.white),
            onPressed: () {
              Navigator.of(context).pop();
            },
          ),
          title: ItemLabelText(
            text: paymentMethod,
            fontSize: 18.0,
            fontWight: FontWeight.w600,
            isFont: true,
            fontColor: Colors.white,
          ),
        ),
        body: LoaderContainer(
          stream: bloc.isLoading,
          child: Container(
            width: double.infinity,
            height: double.infinity,
            color: RefloreColors.app_bg,
            child: Padding(
              padding: const EdgeInsets.all(16.0),
              child: Container(
                width: double.infinity,
                height: double.infinity,
                decoration: BoxDecoration(
                  color: RefloreColors.toolbarColor,
                  borderRadius: BorderRadius.circular(4),
                ),
                child: SingleChildScrollView(
                  padding: const EdgeInsets.symmetric(
                      horizontal: 16.0, vertical: 25.0),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        children: [
                          Expanded(
                            child: ItemLabelText(
                              text: Strings.addDebitCardDetails,
                              fontSize: 18.0,
                              fontWight: FontWeight.w600,
                              isFont: true,
                              fontColor: Colors.white,
                            ),
                          ),
                          Row(
                            children: [
                              ValueListenableBuilder<bool>(
                                valueListenable: isScanning,
                                builder: (context, scanning, _) {
                                  return GestureDetector(
                                    onTap: scanning
                                        ? null
                                        : () async {
                                            isScanning.value = true;

                                            final CardData result =
                                                await ScannerService.scanCard(
                                              cardType: "Debit Card",
                                            );

                                            isScanning.value = false;

                                            if (result.isEmpty) return;

                                            cardNumberController.text =
                                                result.formattedNumber;

                                            nameController.text = result.name;

                                            if (result.expiry.isNotEmpty) {
                                              final digits = result.expiry
                                                  .replaceAll(
                                                      RegExp(r'\D'), '');

                                              if (digits.length == 4) {
                                                final formatted =
                                                    '${digits.substring(0, 2)} / ${digits.substring(2)}';

                                                expiryController.value =
                                                    TextEditingValue(
                                                  text: formatted,
                                                  selection:
                                                      TextSelection.collapsed(
                                                    offset: formatted.length,
                                                  ),
                                                );
                                              } else {
                                                expiryController.text =
                                                    result.expiry;
                                              }
                                            }
                                          },
                                    child: scanning
                                        ? const SizedBox(
                                            width: 20,
                                            height: 20,
                                            child: CircularProgressIndicator(
                                              strokeWidth: 2,
                                              color: Colors.white70,
                                            ),
                                          )
                                        : const Icon(
                                            Icons.document_scanner_outlined,
                                            color: Colors.white70,
                                            size: 22,
                                          ),
                                  );
                                },
                              ),
                              const SizedBox(width: 10),
                              GestureDetector(
                                onTap: () =>
                                    showPreview.value = !showPreview.value,
                                child: const Icon(
                                  Icons.info,
                                  color: Colors.blue,
                                  size: 24,
                                ),
                              ),
                            ],
                          ),
                        ],
                      ),
                      const SizedBox(height: 25),
                      ValueListenableBuilder<bool>(
                        valueListenable: showPreview,
                        builder: (context, visible, _) {
                          if (!visible) return const SizedBox.shrink();
                          return ValueListenableBuilder<CardField>(
                            valueListenable: focusedField,
                            builder: (context, activeField, _) {
                              return AnimatedBuilder(
                                animation: Listenable.merge([
                                  nameController,
                                  cardNumberController,
                                  expiryController,
                                  pinController,
                                ]),
                                builder: (context, _) {
                                  return _FlippableCard(
                                    cardType: 'Debit Card',
                                    name: nameController.text,
                                    cardNumber: cardNumberController.text,
                                    expiry: expiryController.text,
                                    cvvOrPin: pinController.text,
                                    cvvLabel: 'PIN',
                                    focusedField: activeField,
                                    showGuide: true,
                                  );
                                },
                              );
                            },
                          );
                        },
                      ),
                      ItemLabelText(
                        text: Strings.accountHolderName,
                        fontColor: Colors.white70,
                        fontSize: 14.0,
                        fontWight: FontWeight.w500,
                      ),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: nameController,
                        focusNode: nameFocusNode,
                        hint: 'John Smith',
                      ),
                      const SizedBox(height: 20),
                      ItemLabelText(
                          text: Strings.debitCardNumber,
                          fontColor: Colors.white70,
                          fontSize: 14.0,
                          fontWight: FontWeight.w500),
                      const SizedBox(height: 8),
                      _buildTextField(
                        controller: cardNumberController,
                        focusNode: cardNumberFocusNode,
                        hint: '0000 0000 0000 0000',
                        keyboardType: TextInputType.number,
                        inputFormatters: [
                          FilteringTextInputFormatter.digitsOnly,
                          LengthLimitingTextInputFormatter(20),
                          _CardNumberFormatter(),
                        ],
                      ),
                      const SizedBox(height: 20),
                      Row(
                        children: [
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ItemLabelText(
                                    text: Strings.expiry,
                                    fontColor: Colors.white70,
                                    fontSize: 14.0,
                                    fontWight: FontWeight.w500),
                                const SizedBox(height: 8),
                                _buildTextField(
                                  controller: expiryController,
                                  focusNode: expiryFocusNode,
                                  hint: '00 / 30',
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(4),
                                    _ExpiryFormatter(),
                                  ],
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(width: 15),
                          Expanded(
                            child: Column(
                              crossAxisAlignment: CrossAxisAlignment.start,
                              children: [
                                ItemLabelText(
                                    text: Strings.pin,
                                    fontColor: Colors.white70,
                                    fontSize: 14.0,
                                    fontWight: FontWeight.w500),
                                const SizedBox(height: 8),
                                _buildTextField(
                                  controller: pinController,
                                  focusNode: pinFocusNode,
                                  hint: '____',
                                  keyboardType: TextInputType.number,
                                  inputFormatters: [
                                    FilteringTextInputFormatter.digitsOnly,
                                    LengthLimitingTextInputFormatter(4),
                                  ],
                                ),
                              ],
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 30),
                      Builder(builder: (context) {
                        late Future<void> Function() doSubmit;
                        doSubmit = () async {
                          if (isProcessing) return;
                          if (nameController.text.trim().isEmpty) {
                            commonDialog(context, Strings.errEnterAccountHolder,
                                Strings.ok, () {});
                            return;
                          }
                          final rawCardNumber =
                              cardNumberController.text.replaceAll(' ', '');
                          if (rawCardNumber.length < 15 ||
                              rawCardNumber.length > 20) {
                            commonDialog(context, Strings.errEnterCardNumber,
                                Strings.ok, () {});
                            return;
                          }
                          if (expiryController.text.trim().length < 7) {
                            commonDialog(context, Strings.errEnterExpiry,
                                Strings.ok, () {});
                            return;
                          }
                          final rawPIN = pinController.text.trim();
                          if (rawPIN.length < 3 || rawPIN.length > 4) {
                            commonDialog(context, Strings.errEnterPIN,
                                Strings.ok, () {});
                            return;
                          }

                          printLog('doSubmit reached', 'checking connectivity');
                          if (await CommonData.checkConnectivity() !=
                              ConnectivityResult.none) {
                            isProcessing = true;
                            bloc.addIsLoading.add(true);

                            final rawAmount = data.balanceDue ??
                                data.laborBillAmount ??
                                bloc.currentInvoiceAmount;
                            printLog('rawAmount', rawAmount);
                            final double? amount = rawAmount != null
                                ? double.tryParse(rawAmount.toString())
                                : null;
                            printLog('amount parsed', amount);
                            if (amount == null || amount == 0.0) {
                              isProcessing = false;
                              bloc.addIsLoading.add(false);
                              if (!context.mounted) return;
                              commonDialog(
                                  context,
                                  'Payment amount is not available. Please contact support.',
                                  Strings.ok,
                                  () {});
                              return;
                            }

                            printLog('cardName', nameController.text.trim());
                            printLog(
                                'cardNumber', cardNumberController.text.trim());
                            printLog('expiry', expiryController.text.trim());
                            printLog('cvv', pinController.text.trim());
                            printLog('amount', amount);
                            printLog('paymentMethod', 'debit_card');
                            final paymentSecret = buildPaymentSecret(
                              cardName: nameController.text.trim(),
                              cardNumber: cardNumberController.text.trim(),
                              expiry: expiryController.text.trim(),
                              cvv: pinController.text.trim(),
                              amount: amount,
                              paymentMethod: 'debit_card',
                            );
                            printLog('payment_method_secret', paymentSecret);

                            final creds =
                                await bloc.userDataStore?.getLoginCredentials();
                            final userData =
                                await bloc.userDataStore?.getUser();
                            if (creds == null) {
                              isProcessing = false;
                              bloc.addIsLoading.add(false);
                              if (!context.mounted) return;
                              commonDialog(
                                  context,
                                  'Session expired. Please log in again.',
                                  Strings.ok,
                                  () {});
                              return;
                            }
                            final authResult = await DashboardService()
                                .authenticateForPayment({
                              'login': creds.email,
                              'password': creds.password,
                              'device_name':
                                  Platform.isIOS ? 'iPhone' : 'Android',
                              'device_os': Platform.operatingSystemVersion,
                              'app_version': '3.3.8',
                              'device_reg_id': 'installer_app',
                              'restrict_multi_lo': '1',
                              'installer_user': '1',
                            });
                            if (authResult.data == null) {
                              isProcessing = false;
                              bloc.addIsLoading.add(false);
                              if (!context.mounted) return;
                              commonDialog(context, 'try another after 5 min ',
                                  Strings.ok, () {});
                              return;
                            }

                            final networkSpeed = await measureNetworkSpeed();

                            final Map<String, dynamic> body = {
                              "data": {
                                "payment_method_secret": paymentSecret,
                                "operation_mode": "online",
                                "appointment_id":
                                    data.appointmentId ?? data.id ?? "",
                              },
                              "network_strength": networkSpeed,
                              "create_date": DateFormat('yyyy-MM-dd HH:mm:ss')
                                  .format(DateTime.now()),
                              "token": authResult.data!,
                              "decode_options": {"verify_signature": false},
                            };

                            DashboardService().processCreditCardPayment(
                                body, {}).then((value) async {
                              isProcessing = false;
                              bloc.addIsLoading.add(false);
                              if (!context.mounted) return;

                              final responseData = value.data;
                              final paymentStatus =
                                  responseData?['payment_status']?.toString();
                              final transactionId =
                                  responseData?['transaction_id']?.toString();
                              final paymentMessage =
                                  responseData?['payment_message']
                                          ?.toString() ??
                                      '';

                              final isSuccess = paymentStatus == 'Success';
                              final isSoftSuccess = paymentStatus == 'Failed' &&
                                  transactionId != null &&
                                  transactionId.isNotEmpty &&
                                  transactionId != 'Invalid';

                              if (isSuccess || isSoftSuccess) {
                                DashboardService().createReceiptAdjustment(
                                  EndPoints.refloor_auth,
                                  {
                                    'Id': '',
                                    'SaleId': data.saleId ?? '',
                                    'Amount': amount,
                                    'AuthorizationCode': transactionId ?? '',
                                    'TypeDetail': 'Debit Card',
                                    'Type': 'Deposit',
                                    'Received': DateFormat('yyyy-MM-dd')
                                        .format(DateTime.now()),
                                    'SalesAppProcessor': true,
                                    'Status': 'Pending - GM',
                                  },
                                  {},
                                ).catchError((e) => printLog(
                                    'createReceiptAdjustment error', e));
                                onClick(true);
                                await showDialog(
                                  context: context,
                                  barrierDismissible: false,
                                  builder: (ctx) => AlertDialog(
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(20)),
                                    contentPadding: const EdgeInsets.all(20),
                                    backgroundColor:
                                        RefloreColors.login_border_color,
                                    content: Column(
                                      mainAxisSize: MainAxisSize.min,
                                      mainAxisAlignment:
                                          MainAxisAlignment.center,
                                      crossAxisAlignment:
                                          CrossAxisAlignment.center,
                                      children: [
                                        ItemLabelText(
                                          text: paymentMessage.isNotEmpty
                                              ? paymentMessage
                                              : 'Payment Collected Successfully!',
                                          fontColor: Colors.white,
                                          fontSize: 14.0,
                                          fontWight: FontWeight.w700,
                                          isFont: true,
                                          textAlignment: TextAlign.center,
                                        ),
                                        const SizedBox(height: 30),
                                        GestureDetector(
                                          onTap: () => Navigator.pop(ctx),
                                          child: myButton(
                                            width:
                                                MediaQuery.of(ctx).size.width *
                                                    0.25,
                                            height: 45,
                                            child: Center(
                                              child: ItemLabelText(
                                                text: Strings.ok,
                                                fontColor: Colors.white,
                                                fontSize: 14.0,
                                                fontWight: FontWeight.w600,
                                                isFont: true,
                                              ),
                                            ),
                                          ),
                                        ),
                                      ],
                                    ),
                                  ),
                                );
                                if (context.mounted) {
                                  Navigator.of(context).pop();
                                  Navigator.of(context).pop();
                                }
                              } else {
                                String err =
                                    'An error occurred while collecting payment';
                                if (paymentMessage.isNotEmpty) {
                                  err = paymentMessage;
                                } else if (value.error != null) {
                                  if (value.error!.errors != null &&
                                      value.error!.errors!.isNotEmpty) {
                                    err =
                                        value.error!.errors![0].message ?? err;
                                  } else if (value.error!.error != null) {
                                    err = value.error!.error!;
                                  }
                                }
                                showDialog(
                                  context: context,
                                  builder: (ctx) => AlertDialog(
                                    backgroundColor: RefloreColors.toolbarColor,
                                    shape: RoundedRectangleBorder(
                                        borderRadius:
                                            BorderRadius.circular(20)),
                                    contentPadding: const EdgeInsets.all(20),
                                    content: ItemLabelText(
                                      text: err,
                                      fontColor: Colors.white,
                                      fontSize: 14.0,
                                      fontWight: FontWeight.w500,
                                      isFont: true,
                                      textAlignment: TextAlign.center,
                                    ),
                                    actionsAlignment:
                                        MainAxisAlignment.spaceBetween,
                                    actionsPadding: const EdgeInsets.symmetric(
                                        horizontal: 16.0, vertical: 8.0),
                                    actions: [
                                      TextButton(
                                        onPressed: () {
                                          Navigator.pop(ctx);
                                          doSubmit();
                                        },
                                        child: const Text('Retry',
                                            style: TextStyle(
                                                color: Colors.blue,
                                                fontWeight: FontWeight.w600)),
                                      ),
                                      TextButton(
                                        onPressed: () => Navigator.pop(ctx),
                                        child: const Text('Cancel',
                                            style: TextStyle(
                                                color: Colors.white54,
                                                fontWeight: FontWeight.w600)),
                                      ),
                                    ],
                                  ),
                                );
                              }
                            });
                          } else {
                            commonDialog(context, 'No Internet Connection!',
                                Strings.ok, () {});
                          }
                        };
                        return GestureDetector(
                          onTap: () => doSubmit(),
                          child: myButton(
                            width: Get.width,
                            height: 57,
                            isChange: 0,
                            child: Center(
                                child: ItemLabelText(
                                    text: Strings.collect,
                                    fontColor: Colors.white,
                                    fontSize: 18.0,
                                    fontWight: FontWeight.w600,
                                    isFont: true)),
                          ),
                        );
                      }),
                    ],
                  ),
                ),
              ),
            ),
          ),
        ),
      );
    },
  );
}

class _FlippableCard extends StatefulWidget {
  final String cardType;
  final String name;
  final String cardNumber;
  final String expiry;
  final String cvvOrPin;
  final String cvvLabel;
  final CardField focusedField;
  final bool showGuide;

  const _FlippableCard({
    required this.cardType,
    required this.name,
    required this.cardNumber,
    required this.expiry,
    required this.cvvOrPin,
    this.cvvLabel = 'CVV',
    required this.focusedField,
    required this.showGuide,
  });

  @override
  State<_FlippableCard> createState() => _FlippableCardState();
}

class _FlippableCardState extends State<_FlippableCard>
    with SingleTickerProviderStateMixin {
  late AnimationController _controller;
  late Animation<double> _animation;
  bool _showBack = false;
  Timer? _autoFlipTimer;

  @override
  void initState() {
    super.initState();
    _controller = AnimationController(
      vsync: this,
      duration: const Duration(milliseconds: 500),
    );
    _animation = Tween<double>(begin: 0, end: 1).animate(
      CurvedAnimation(parent: _controller, curve: Curves.easeInOut),
    );

    // Start auto-flip if no field is focused
    if (widget.focusedField == CardField.none) {
      _startAutoFlip();
    }
  }

  void _startAutoFlip() {
    _autoFlipTimer?.cancel();
    _autoFlipTimer = Timer.periodic(const Duration(seconds: 4), (_) {
      if (mounted) _flip();
    });
  }

  void _stopAutoFlip() {
    _autoFlipTimer?.cancel();
    _autoFlipTimer = null;
  }

  @override
  void didUpdateWidget(_FlippableCard oldWidget) {
    super.didUpdateWidget(oldWidget);
    if (widget.focusedField != oldWidget.focusedField) {
      if (widget.focusedField == CardField.cvvOrPin) {
        _stopAutoFlip();
        if (!_showBack) {
          _controller.forward();
          setState(() => _showBack = true);
        }
      } else if (widget.focusedField != CardField.none) {
        _stopAutoFlip();
        if (_showBack) {
          _controller.reverse();
          setState(() => _showBack = false);
        }
      } else {
        _startAutoFlip();
      }
    }
  }

  @override
  void dispose() {
    _stopAutoFlip();
    _controller.dispose();
    super.dispose();
  }

  void _flip() {
    if (_showBack) {
      _controller.reverse();
    } else {
      _controller.forward();
    }
    setState(() => _showBack = !_showBack);
  }

  @override
  Widget build(BuildContext context) {
    return GestureDetector(
      onTap: () {
        _stopAutoFlip();
        _flip();
      },
      child: AnimatedBuilder(
        animation: _animation,
        builder: (context, child) {
          final angle = _animation.value * 3.14159265;
          final showingFront = angle < 1.5708;
          return Transform(
            alignment: Alignment.center,
            transform: Matrix4.identity()
              ..setEntry(3, 2, 0.001)
              ..rotateY(angle),
            child: showingFront
                ? _buildFront()
                : Transform(
                    alignment: Alignment.center,
                    transform: Matrix4.identity()..rotateY(3.14159265),
                    child: _buildBack(),
                  ),
          );
        },
      ),
    );
  }

  Widget _buildFront() {
    final displayCardNumber =
        widget.cardNumber.isEmpty ? '•••• •••• •••• ••••' : widget.cardNumber;
    final displayExpiry = widget.expiry.isEmpty ? 'MM/YY' : widget.expiry;
    final displayName =
        widget.name.isEmpty ? 'CARDHOLDER NAME' : widget.name.toUpperCase();

    final cardWidget = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF2E2E2E), Color(0xFF141414)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.4),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.08), width: 1),
      ),
      child: AspectRatio(
        aspectRatio: 1.586,
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16.0, vertical: 10.0),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            mainAxisAlignment: MainAxisAlignment.spaceBetween,
            children: [
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.cardType,
                    style: GoogleFonts.inter(
                      color: Colors.white.withOpacity(0.9),
                      fontSize: 14,
                      fontWeight: FontWeight.w600,
                      letterSpacing: 0.5,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        'Tap to PIN',
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.35),
                          fontSize: 9,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.flip,
                          color: Colors.white.withOpacity(0.35), size: 12),
                    ],
                  ),
                ],
              ),
              Align(
                alignment: Alignment.centerLeft,
                child: Container(
                  width: 36,
                  height: 26,
                  decoration: BoxDecoration(
                    gradient: const LinearGradient(
                      colors: [Color(0xFFFFD700), Color(0xFFFFA500)],
                      begin: Alignment.topLeft,
                      end: Alignment.bottomRight,
                    ),
                    borderRadius: BorderRadius.circular(6),
                    boxShadow: [
                      BoxShadow(
                        color: Colors.black.withOpacity(0.2),
                        blurRadius: 4,
                        offset: const Offset(0, 2),
                      ),
                    ],
                  ),
                  child: Stack(
                    children: [
                      Positioned.fill(
                        child: GridPaper(
                          color: Colors.black.withOpacity(0.15),
                          divisions: 1,
                          subdivisions: 1,
                          interval: 10,
                          child: const SizedBox(),
                        ),
                      ),
                      Center(
                        child: Container(
                          width: 12,
                          height: 12,
                          decoration: BoxDecoration(
                            border: Border.all(
                                color: Colors.black.withOpacity(0.2), width: 1),
                            shape: BoxShape.circle,
                          ),
                        ),
                      ),
                    ],
                  ),
                ),
              ),
              Text(
                displayCardNumber,
                maxLines: 1,
                overflow: TextOverflow.ellipsis,
                style: GoogleFonts.shareTechMono(
                  color: Colors.white,
                  fontSize: 13,
                  letterSpacing: 1.5,
                  fontWeight: FontWeight.w500,
                ),
              ),
              Row(
                crossAxisAlignment: CrossAxisAlignment.end,
                children: [
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      mainAxisSize: MainAxisSize.min,
                      children: [
                        Text(
                          displayName,
                          maxLines: 1,
                          overflow: TextOverflow.ellipsis,
                          style: GoogleFonts.inter(
                            color: Colors.white,
                            fontSize: 11,
                            fontWeight: FontWeight.w500,
                            letterSpacing: 1.0,
                          ),
                        ),
                      ],
                    ),
                  ),
                  Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    mainAxisSize: MainAxisSize.min,
                    children: [
                      Row(
                        children: [
                          Text(
                            'VALID\nTHRU',
                            style: GoogleFonts.inter(
                              color: Colors.white.withOpacity(0.4),
                              fontSize: 6,
                              fontWeight: FontWeight.w700,
                              height: 1.1,
                            ),
                          ),
                          const SizedBox(width: 4),
                          Icon(Icons.play_arrow,
                              color: Colors.white.withOpacity(0.6), size: 8),
                          const SizedBox(width: 4),
                          Text(
                            displayExpiry,
                            style: GoogleFonts.shareTechMono(
                              color: Colors.white,
                              fontSize: 12,
                              fontWeight: FontWeight.w600,
                            ),
                          ),
                        ],
                      ),
                      const SizedBox(height: 2),
                    ],
                  ),
                ],
              ),
            ],
          ),
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
      child: Stack(
        children: [
          cardWidget,
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: CardGuidePainter(
                  activeField: widget.focusedField,
                  isFront: true,
                  showAll: widget.showGuide,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildBack() {
    final displayPin = widget.cvvOrPin.isEmpty ? '••••' : widget.cvvOrPin;

    final cardWidget = Container(
      width: double.infinity,
      decoration: BoxDecoration(
        borderRadius: BorderRadius.circular(16),
        gradient: const LinearGradient(
          colors: [Color(0xFF1A1A1A), Color(0xFF0D0D0D)],
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
        ),
        boxShadow: [
          BoxShadow(
            color: Colors.black.withOpacity(0.5),
            blurRadius: 12,
            offset: const Offset(0, 6),
          ),
        ],
        border: Border.all(color: Colors.white.withOpacity(0.06), width: 1),
      ),
      child: AspectRatio(
        aspectRatio: 1.586,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            const SizedBox(height: 16),
            Container(
              width: double.infinity,
              height: 30,
              color: const Color(0xFF111111),
            ),
            const SizedBox(height: 12),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16),
              child: Row(
                children: [
                  Expanded(
                    child: Container(
                      height: 36,
                      decoration: BoxDecoration(
                        color: Colors.white,
                        borderRadius: BorderRadius.circular(3),
                      ),
                      alignment: Alignment.centerLeft,
                      padding: const EdgeInsets.symmetric(horizontal: 8),
                      child: Text(
                        'Authorized Signature',
                        style: GoogleFonts.inter(
                          color: Colors.black45,
                          fontSize: 8,
                          fontStyle: FontStyle.italic,
                        ),
                      ),
                    ),
                  ),
                  const SizedBox(width: 8),
                  Container(
                    padding:
                        const EdgeInsets.symmetric(horizontal: 8, vertical: 4),
                    decoration: BoxDecoration(
                      color: Colors.white,
                      borderRadius: BorderRadius.circular(3),
                    ),
                    child: Column(
                      mainAxisSize: MainAxisSize.min,
                      mainAxisAlignment: MainAxisAlignment.center,
                      children: [
                        Text(
                          widget.cvvLabel,
                          style: GoogleFonts.inter(
                            color: Colors.black54,
                            fontSize: 7,
                            fontWeight: FontWeight.w700,
                          ),
                        ),
                        Text(
                          displayPin,
                          style: GoogleFonts.shareTechMono(
                            color: Colors.black87,
                            fontSize: 12,
                            fontWeight: FontWeight.w700,
                            letterSpacing: 2,
                          ),
                        ),
                      ],
                    ),
                  ),
                ],
              ),
            ),
            const Spacer(),
            Padding(
              padding: const EdgeInsets.symmetric(horizontal: 16, vertical: 10),
              child: Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  Text(
                    widget.cardType,
                    style: GoogleFonts.inter(
                      color: Colors.white.withOpacity(0.3),
                      fontSize: 10,
                      fontWeight: FontWeight.w500,
                    ),
                  ),
                  Row(
                    children: [
                      Text(
                        'Tap to Card Number',
                        style: GoogleFonts.inter(
                          color: Colors.white.withOpacity(0.3),
                          fontSize: 9,
                        ),
                      ),
                      const SizedBox(width: 4),
                      Icon(Icons.flip,
                          color: Colors.white.withOpacity(0.3), size: 12),
                    ],
                  ),
                ],
              ),
            ),
          ],
        ),
      ),
    );

    return Padding(
      padding: const EdgeInsets.symmetric(horizontal: 24.0, vertical: 12.0),
      child: Stack(
        children: [
          cardWidget,
          Positioned.fill(
            child: IgnorePointer(
              child: CustomPaint(
                painter: CardGuidePainter(
                  activeField: widget.focusedField,
                  isFront: false,
                  showAll: widget.showGuide,
                  cvvLabel: widget.cvvLabel,
                ),
              ),
            ),
          ),
        ],
      ),
    );
  }
}

class CardGuidePainter extends CustomPainter {
  final CardField activeField;
  final bool isFront;
  final bool showAll;
  final String cvvLabel;

  CardGuidePainter({
    required this.activeField,
    required this.isFront,
    required this.showAll,
    this.cvvLabel = 'CVV',
  });

  @override
  void paint(Canvas canvas, Size size) {
    final paintLine = Paint()
      ..color = Colors.white.withValues(alpha: 0.6)
      ..style = PaintingStyle.stroke
      ..strokeWidth = 1.0;

    final paintDot = Paint()
      ..color = Colors.white.withValues(alpha: 0.8)
      ..style = PaintingStyle.fill;

    final textStyle = GoogleFonts.inter(
      color: Colors.white,
      fontSize: 9,
      fontWeight: FontWeight.w600,
    );

    final bgPaint = Paint()
      ..color = Colors.blue.withValues(alpha: 0.75)
      ..style = PaintingStyle.fill;

    final double maxLabelWidth = size.width * 0.36;

    void drawGuide({
      required Offset start,
      required Offset labelCenter,
      required String label,
      bool horizontalFirst = false,
    }) {
      final textSpan = TextSpan(text: label, style: textStyle);
      final textPainter = TextPainter(
        text: textSpan,
        textDirection: TextDirection.ltr,
      );
      textPainter.layout(maxWidth: maxLabelWidth);

      final double pillH = textPainter.height + 6;
      final double pillW = textPainter.width + 10;
      final double pillLeft =
          (labelCenter.dx - pillW / 2).clamp(4.0, size.width - pillW - 4);
      final double pillTop = labelCenter.dy - pillH / 2;

      final Offset knee = horizontalFirst
          ? Offset(labelCenter.dx, start.dy)
          : Offset(start.dx, labelCenter.dy);
      canvas.drawCircle(start, 2.5, paintDot);
      final path = Path()
        ..moveTo(start.dx, start.dy)
        ..lineTo(knee.dx, knee.dy)
        ..lineTo(labelCenter.dx, labelCenter.dy);
      canvas.drawPath(path, paintLine);
      canvas.drawCircle(labelCenter, 2.5, paintDot);

      final bgRect = RRect.fromRectAndRadius(
        Rect.fromLTWH(pillLeft, pillTop, pillW, pillH),
        const Radius.circular(4),
      );
      canvas.drawRRect(bgRect, bgPaint);
      textPainter.paint(canvas, Offset(pillLeft + 5, pillTop + 3));
    }

    if (isFront) {
      // Card Number — right of chip, upper area
      if (showAll || activeField == CardField.number) {
        drawGuide(
          start: Offset(size.width * 0.50, size.height * 0.57),
          labelCenter: Offset(size.width * 0.50, size.height * 0.35),
          label: 'Card Number',
        );
      }
      // Expiry date — right side
      if (showAll || activeField == CardField.expiry) {
        drawGuide(
          start: Offset(size.width * 0.78, size.height * 0.82),
          labelCenter: Offset(size.width * 0.80, size.height * 0.35),
          label: 'Expiry date',
        );
      }
      // Cardholder Name — near bottom, above bottom row
      if (showAll || activeField == CardField.name) {
        drawGuide(
          start: Offset(size.width * 0.22, size.height * 0.82),
          labelCenter: Offset(size.width * 0.50, size.height * 0.76),
          label: 'Cardholder Name',
        );
      }
    } else {
      // CVV/PIN label — top-left area, line goes up then right to CVV box
      if (showAll || activeField == CardField.cvvOrPin) {
        drawGuide(
          start: Offset(size.width * 0.82, size.height * 0.45),
          labelCenter: Offset(size.width * 0.30, size.height * 0.10),
          label: cvvLabel,
          horizontalFirst: false,
        );
      }
    }
  }

  @override
  bool shouldRepaint(covariant CardGuidePainter oldDelegate) {
    return oldDelegate.activeField != activeField ||
        oldDelegate.isFront != isFront ||
        oldDelegate.showAll != showAll ||
        oldDelegate.cvvLabel != cvvLabel;
  }
}

Widget _buildTextField({
  required TextEditingController controller,
  required String hint,
  FocusNode? focusNode,
  TextInputType? keyboardType,
  List<TextInputFormatter>? inputFormatters,
}) {
  return SizedBox(
    height: 60,
    child: TextField(
      controller: controller,
      focusNode: focusNode,
      keyboardType: keyboardType,
      inputFormatters: inputFormatters,
      style: GoogleFonts.inter(
          color: Colors.white, fontSize: 15, fontWeight: FontWeight.w500),
      decoration: InputDecoration(
        filled: true,
        fillColor: RefloreColors.login_fields_color,
        contentPadding:
            const EdgeInsets.symmetric(horizontal: 16, vertical: 18),
        focusedBorder: OutlineInputBorder(
          borderSide:
              BorderSide(color: RefloreColors.login_border_color, width: 1.5),
          borderRadius: BorderRadius.circular(4),
        ),
        enabledBorder: OutlineInputBorder(
          borderSide:
              BorderSide(color: RefloreColors.login_border_color, width: 1),
          borderRadius: BorderRadius.circular(4),
        ),
        border: OutlineInputBorder(
          borderSide:
              BorderSide(color: RefloreColors.login_border_color, width: 1),
          borderRadius: BorderRadius.circular(4),
        ),
        hintText: hint,
        hintStyle: GoogleFonts.inter(
            color: Colors.grey, fontSize: 15, fontWeight: FontWeight.w400),
      ),
    ),
  );
}

class _CardNumberFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }
    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 4 == 0 && nonZeroIndex != text.length) {
        buffer.write(' ');
      }
    }
    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}

class _ExpiryFormatter extends TextInputFormatter {
  @override
  TextEditingValue formatEditUpdate(
      TextEditingValue oldValue, TextEditingValue newValue) {
    var text = newValue.text;
    if (newValue.selection.baseOffset == 0) {
      return newValue;
    }
    var buffer = StringBuffer();
    for (int i = 0; i < text.length; i++) {
      buffer.write(text[i]);
      var nonZeroIndex = i + 1;
      if (nonZeroIndex % 2 == 0 && nonZeroIndex != text.length) {
        buffer.write(' / ');
      }
    }
    var string = buffer.toString();
    return newValue.copyWith(
      text: string,
      selection: TextSelection.collapsed(offset: string.length),
    );
  }
}
