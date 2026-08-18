import 'package:flutter/material.dart';
import 'package:get/get.dart';
import 'package:intl/intl.dart';
import 'package:reflore/common/label/item_label_text.dart';
import 'package:reflore/common/utilites/reflore_colors.dart';
import 'package:reflore/common/utilites/strings.dart';
import 'package:reflore/model/installer_ready_to_pay_data.dart';
import 'package:reflore/pages/dashboard/bloc/dashboard_bloc.dart';
import 'package:reflore/pages/dashboard/widget/item_installation.dart' show viewPDFPage;

Widget itemPaymentEligibility(BuildContext context, DashboardBloc? bloc, InstallerReadyToPayData data) {
  return _PaymentEligibilityCard(key: ValueKey(data.id), data: data, bloc: bloc);
}

class _PaymentEligibilityCard extends StatefulWidget {
  final InstallerReadyToPayData data;
  final DashboardBloc? bloc;

  const _PaymentEligibilityCard({super.key, required this.data, required this.bloc});

  @override
  State<_PaymentEligibilityCard> createState() => _PaymentEligibilityCardState();
}

class _PaymentEligibilityCardState extends State<_PaymentEligibilityCard> {
  bool _expanded = false;
  String? _localStatus;

  @override
  Widget build(BuildContext context) {
    final data = widget.data;
    final bloc = widget.bloc;

    String formattedDate = '';
    if (data.completedOn != null && data.completedOn!.isNotEmpty) {
      try {
        formattedDate = DateFormat('MMM dd, yyyy').format(DateTime.parse(data.completedOn!));
      } catch (e) {
        formattedDate = data.completedOn!;
      }
    }

    String formattedAmount = '\$0.00';
    final rawAmount = data.installerBalanceDue;
    if (rawAmount != null) {
      final raw = rawAmount.toString();
      if (raw.contains('\$')) {
        formattedAmount = raw;
      } else {
        try {
          formattedAmount = NumberFormat.currency(symbol: '\$', decimalDigits: 2).format(double.parse(raw));
        } catch (_) {
          formattedAmount = '\$$raw';
        }
      }
    }

    final String? status = _localStatus;
    final bool isApproved = status == 'Approved';
    final bool isChangeRequested = status == 'Not Approved';
    final bool isSubmitted = isApproved || isChangeRequested;

    return GestureDetector(
      onTap: isSubmitted ? () => setState(() => _expanded = !_expanded) : null,
      child: Container(
      margin: const EdgeInsets.symmetric(horizontal: 15, vertical: 10),
      decoration: BoxDecoration(
        color: RefloreColors.toolbarColor,
        borderRadius: BorderRadius.circular(8),
        border: Border.all(color: RefloreColors.login_border_color.withValues(alpha: 0.5), width: 1),
      ),
      child: ClipRRect(
        borderRadius: BorderRadius.circular(7),
        child: IntrinsicHeight(
          child: Row(
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              // Left accent bar
              Container(
                width: 4,
                color: isSubmitted ? const Color(0xFF2E7D32) : Colors.grey.withValues(alpha: 0.5),
              ),
              // Main content
              Expanded(
                child: Padding(
                  padding: const EdgeInsets.all(16),
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      // Name row + status badge + expand icon (when submitted)
                      Row(
                        mainAxisAlignment: MainAxisAlignment.spaceBetween,
                        crossAxisAlignment: CrossAxisAlignment.center,
                        children: [
                          Expanded(
                            child: ItemLabelText(
                              text: data.correspondenceName ?? 'No Name',
                              fontSize: 16.0,
                              isFont: true,
                              fontWight: FontWeight.bold,
                              fontColor: Colors.white,
                            ),
                          ),
                          if (isApproved)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFF2E7D32),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.check, color: Colors.white, size: 14),
                                  SizedBox(width: 4),
                                  Text(
                                    'Approved',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (isChangeRequested)
                            Container(
                              padding: const EdgeInsets.symmetric(horizontal: 10, vertical: 4),
                              decoration: BoxDecoration(
                                color: const Color(0xFFEF6C00),
                                borderRadius: BorderRadius.circular(20),
                              ),
                              child: const Row(
                                mainAxisSize: MainAxisSize.min,
                                children: [
                                  Icon(Icons.warning_amber_rounded, color: Colors.white, size: 14),
                                  SizedBox(width: 4),
                                  Text(
                                    'Not Approved',
                                    style: TextStyle(
                                      color: Colors.white,
                                      fontSize: 11,
                                      fontWeight: FontWeight.bold,
                                    ),
                                  ),
                                ],
                              ),
                            ),
                          if (isSubmitted) ...[
                            const SizedBox(width: 8),
                            Icon(
                              _expanded ? Icons.keyboard_arrow_up : Icons.keyboard_arrow_down,
                              color: Colors.white70,
                              size: 22,
                            ),
                          ],
                        ],
                      ),
                      const SizedBox(height: 4),

                      // Project info
                      ItemLabelText(
                        text: 'Project : ${data.saleId ?? data.id ?? ""}',
                        fontSize: 13.0,
                        isFont: true,
                        fontWight: FontWeight.w500,
                        fontColor: RefloreColors.login_icon_color,
                      ),

                      // Full detail — shown when pending OR when submitted+expanded
                      if (!isSubmitted || _expanded) ...[
                        const SizedBox(height: 8),
                        const Divider(color: Colors.grey, height: 1, thickness: 0.5),
                        const SizedBox(height: 12),

                        // Completion Date
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ItemLabelText(
                              text: 'COMPLETION DATE',
                              fontSize: 12.0,
                              isFont: true,
                              fontWight: FontWeight.w600,
                              fontColor: RefloreColors.login_icon_color,
                            ),
                            ItemLabelText(
                              text: formattedDate,
                              fontSize: 14.0,
                              isFont: true,
                              fontWight: FontWeight.bold,
                              fontColor: Colors.white,
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),

                        // Balance Due
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            ItemLabelText(
                              text: 'BALANCE DUE',
                              fontSize: 12.0,
                              isFont: true,
                              fontWight: FontWeight.w600,
                              fontColor: RefloreColors.login_icon_color,
                            ),
                            ItemLabelText(
                              text: formattedAmount,
                              fontSize: 15.0,
                              isFont: true,
                              fontWight: FontWeight.bold,
                              fontColor: Colors.greenAccent,
                            ),
                          ],
                        ),

                        const SizedBox(height: 16),
                      ],

                      // Submitted state: response submitted row (only when expanded)
                      if (isSubmitted && _expanded) ...[
                        const SizedBox(height: 8),
                        const Divider(color: Colors.grey, height: 1, thickness: 0.5),
                        const SizedBox(height: 10),
                        Row(
                          mainAxisAlignment: MainAxisAlignment.center,
                          children: [
                            const Icon(Icons.check, color: Colors.green, size: 16),
                            const SizedBox(width: 6),
                            Text(
                              isApproved ? 'RESPONSE SUBMITTED' : 'NOT APPROVED SUBMITTED',
                              style: const TextStyle(
                                color: Colors.green,
                                fontSize: 13,
                                fontWeight: FontWeight.bold,
                                letterSpacing: 0.5,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 10),
                      ],

                      // Action buttons — pending only
                      if (!isSubmitted) ...[
                        Row(
                          children: [
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  bloc?.submitReadyToPayApproval(context, data, 'Approved');
                                  setState(() => _localStatus = 'Approved');
                                },
                                child: Container(
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: Colors.green,
                                    borderRadius: BorderRadius.circular(6),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.check, color: Colors.white, size: 18),
                                      SizedBox(width: 6),
                                      Text(
                                        'APPROVE',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: GestureDetector(
                                onTap: () {
                                  bloc?.submitReadyToPayApproval(context, data, 'Not Approved');
                                  setState(() => _localStatus = 'Not Approved');
                                },
                                child: Container(
                                  height: 42,
                                  decoration: BoxDecoration(
                                    color: RefloreColors.button_color,
                                    borderRadius: BorderRadius.circular(6),
                                    border: Border.all(color: RefloreColors.login_border_color, width: 1),
                                  ),
                                  child: const Row(
                                    mainAxisAlignment: MainAxisAlignment.center,
                                    children: [
                                      Icon(Icons.edit, color: Colors.white, size: 18),
                                      SizedBox(width: 6),
                                      Text(
                                        'NOT APPROVED',
                                        style: TextStyle(
                                          color: Colors.white,
                                          fontSize: 14,
                                          fontWeight: FontWeight.bold,
                                        ),
                                      ),
                                    ],
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 16),
                      ],

                      if (!isSubmitted || _expanded)
                        GestureDetector(
                          onTap: () {
                            if (data.laborBill != null && data.laborBill!.isNotEmpty) {
                              viewPDFPage(data.laborBill!, Strings.laborBill, context);
                            } else {
                              Get.snackbar(
                                "Error",
                                "${Strings.laborBill} not available",
                                colorText: Colors.white,
                                backgroundColor: Colors.red,
                                icon: const Icon(Icons.notifications_active_outlined),
                              );
                            }
                          },
                          child: Container(
                            height: 42,
                            width: double.infinity,
                            decoration: BoxDecoration(
                              color: Colors.transparent,
                              borderRadius: BorderRadius.circular(6),
                              border: Border.all(color: Colors.white54, width: 1),
                            ),
                            child: Center(
                              child: Text(
                                Strings.laborBill.toUpperCase(),
                                style: const TextStyle(
                                  color: Colors.white,
                                  fontSize: 14,
                                  fontWeight: FontWeight.bold,
                                  letterSpacing: 0.5,
                                ),
                              ),
                            ),
                          ),
                        ),
                    ],
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
      ),
    );
  }
}
