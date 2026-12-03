import 'package:flutter/material.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../data/models/order.dart';

/// PLACEHOLDER payment step for UPI / Razorpay.
///
/// Returns a fake payment reference on "success", or null if cancelled.
/// To go live, replace this with the `razorpay_flutter` SDK (mobile) or
/// Razorpay Checkout JS (web), create the Razorpay order on the backend, and
/// verify the payment signature server-side before marking the order paid.
Future<String?> showMockPayment(BuildContext context, {required PaymentMethod method, required int amount}) {
  return showDialog<String>(
    context: context,
    barrierDismissible: false,
    builder: (_) => _MockPaymentDialog(method: method, amount: amount),
  );
}

class _MockPaymentDialog extends StatefulWidget {
  const _MockPaymentDialog({required this.method, required this.amount});

  final PaymentMethod method;
  final int amount;

  @override
  State<_MockPaymentDialog> createState() => _MockPaymentDialogState();
}

class _MockPaymentDialogState extends State<_MockPaymentDialog> {
  bool _processing = false;

  Future<void> _pay() async {
    setState(() => _processing = true);
    await Future<void>.delayed(const Duration(milliseconds: 1400));
    if (!mounted) return;
    final stamp = DateTime.now().millisecondsSinceEpoch;
    final ref = widget.method == PaymentMethod.upi ? 'UPI-MOCK-$stamp' : 'pay_mock_$stamp';
    Navigator.of(context).pop(ref);
  }

  @override
  Widget build(BuildContext context) {
    final isUpi = widget.method == PaymentMethod.upi;
    return AlertDialog(
      backgroundColor: AppColors.paper,
      titlePadding: EdgeInsets.zero,
      title: Container(
        padding: const EdgeInsets.fromLTRB(24, 18, 12, 18),
        decoration: const BoxDecoration(
          color: Color(0xFF0C2451),
          borderRadius: BorderRadius.vertical(top: Radius.circular(28)),
        ),
        child: Row(
          children: [
            Icon(isUpi ? Icons.qr_code_2 : Icons.credit_card, color: Colors.white),
            const SizedBox(width: 12),
            Expanded(
              child: Text(
                isUpi ? 'Pay with UPI' : 'Secure checkout',
                style: AppText.body(size: 16, color: Colors.white).copyWith(fontWeight: FontWeight.w600),
              ),
            ),
            Container(
              padding: const EdgeInsets.symmetric(horizontal: 8, vertical: 3),
              decoration: BoxDecoration(color: AppColors.ochre, borderRadius: BorderRadius.circular(4)),
              child: Text('TEST MODE', style: AppText.label(size: 10, color: Colors.white)),
            ),
          ],
        ),
      ),
      content: ConstrainedBox(
        constraints: const BoxConstraints(maxWidth: 360),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          children: [
            Text('Amount payable', style: AppText.label()),
            const SizedBox(height: 4),
            Text(formatInr(widget.amount), style: AppText.headline(size: 36)),
            const SizedBox(height: 18),
            if (isUpi) ...[
              Container(
                width: 160,
                height: 160,
                decoration: BoxDecoration(
                  border: Border.all(color: AppColors.border),
                  borderRadius: BorderRadius.circular(8),
                ),
                child: const Icon(Icons.qr_code_2, size: 140, color: AppColors.charcoal),
              ),
              const SizedBox(height: 10),
              Text('treethecraft@upi (demo)', style: AppText.label(color: AppColors.charcoal)),
            ] else
              Text(
                'Cards, UPI, netbanking and wallets via Razorpay.',
                textAlign: TextAlign.center,
                style: AppText.body(size: 14, color: AppColors.muted),
              ),
            const SizedBox(height: 18),
            Text(
              'This is a simulated payment — no money will be charged.',
              textAlign: TextAlign.center,
              style: AppText.label(size: 12),
            ),
          ],
        ),
      ),
      actions: [
        TextButton(
          onPressed: _processing ? null : () => Navigator.of(context).pop(),
          child: const Text('Cancel'),
        ),
        FilledButton(
          onPressed: _processing ? null : _pay,
          child: _processing
              ? const SizedBox(
                  width: 18,
                  height: 18,
                  child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.cream),
                )
              : Text(isUpi ? 'I have paid' : 'Pay ${formatInr(widget.amount)}'),
        ),
      ],
    );
  }
}
