import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/formatters.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/art_image.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/responsive.dart';
import '../../core/widgets/site_scaffold.dart';
import '../../data/models/order.dart';
import '../../data/services/api_client.dart';
import '../../data/services/services.dart';
import '../../providers/cart_provider.dart';
import '../../providers/gallery_provider.dart';
import '../../providers/order_history_provider.dart';
import 'mock_payment_sheet.dart';

class CheckoutScreen extends StatefulWidget {
  const CheckoutScreen({super.key});

  @override
  State<CheckoutScreen> createState() => _CheckoutScreenState();
}

class _CheckoutScreenState extends State<CheckoutScreen> {
  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _phone = TextEditingController();
  final _email = TextEditingController();
  final _line1 = TextEditingController();
  final _line2 = TextEditingController();
  final _city = TextEditingController();
  final _state = TextEditingController();
  final _pincode = TextEditingController();
  final _notes = TextEditingController();

  PaymentMethod _method = PaymentMethod.cod;
  bool _submitting = false;

  @override
  void dispose() {
    for (final c in [_name, _phone, _email, _line1, _line2, _city, _state, _pincode, _notes]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _placeOrder() async {
    final cart = context.read<CartProvider>();
    if (cart.isEmpty) return;
    if (!(_formKey.currentState?.validate() ?? false)) {
      showMessage(context, 'Please fix the highlighted fields', error: true);
      return;
    }

    String? paymentRef;
    if (_method != PaymentMethod.cod) {
      paymentRef = await showMockPayment(context, method: _method, amount: cart.total);
      if (paymentRef == null) return; // cancelled
      if (!mounted) return;
    }

    setState(() => _submitting = true);
    try {
      final order = await context.read<OrderService>().create(OrderRequest(
            buyerName: _name.text.trim(),
            phone: _phone.text.trim(),
            email: _email.text.trim(),
            address: ShippingAddress(
              line1: _line1.text.trim(),
              line2: _line2.text.trim(),
              city: _city.text.trim(),
              state: _state.text.trim(),
              pincode: _pincode.text.trim(),
            ),
            paintingIds: cart.items.map((p) => p.id).toList(),
            paymentMethod: _method,
            paymentReference: paymentRef,
            notes: _notes.text.trim(),
          ));
      if (!mounted) return;
      await context.read<OrderHistoryProvider>().remember(order);
      if (!mounted) return;
      cart.clear();
      context.read<GalleryProvider>().refresh(); // those paintings are now sold
      Navigator.of(context).pushNamedAndRemoveUntil(Routes.orderSuccess, (_) => false, arguments: order);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showMessage(context, e.message, error: true);
      if (e.statusCode == 409 || e.statusCode == 404) {
        context.read<GalleryProvider>().refresh();
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final cart = context.watch<CartProvider>();

    return SiteScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ContentWidth(
              padVertical: 32,
              child: cart.isEmpty
                  ? MessageView(
                      icon: Icons.shopping_bag_outlined,
                      title: 'Nothing to check out',
                      message: 'Your cart is empty.',
                      actionLabel: 'Browse the gallery',
                      onAction: () => goToGallery(context),
                    )
                  : Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        const SectionTitle(overline: 'Almost yours', title: 'Checkout'),
                        const SizedBox(height: 28),
                        LayoutBuilder(
                          builder: (context, constraints) {
                            final wide = constraints.maxWidth >= Breakpoints.tablet;
                            final form = _buildForm(context);
                            final summary = _OrderSummary(
                              cart: cart,
                              submitting: _submitting,
                              method: _method,
                              onSubmit: _placeOrder,
                            );
                            if (wide) {
                              return Row(
                                crossAxisAlignment: CrossAxisAlignment.start,
                                children: [
                                  Expanded(child: form),
                                  const SizedBox(width: 40),
                                  SizedBox(width: 380, child: summary),
                                ],
                              );
                            }
                            return Column(children: [form, const SizedBox(height: 24), summary]);
                          },
                        ),
                      ],
                    ),
            ),
            const SiteFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildForm(BuildContext context) {
    final twoCol = context.screenWidth >= Breakpoints.mobile;
    Widget pair(Widget a, Widget b) => twoCol
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: a),
            const SizedBox(width: 16),
            Expanded(child: b),
          ])
        : Column(children: [a, const SizedBox(height: 16), b]);

    return Form(
      key: _formKey,
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Contact', style: AppText.headline(size: 24)),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _name,
                  textCapitalization: TextCapitalization.words,
                  autofillHints: const [AutofillHints.name],
                  decoration: const InputDecoration(labelText: 'Full name'),
                  validator: (v) => Validators.minLength(v, 2, 'Name'),
                ),
                const SizedBox(height: 16),
                pair(
                  TextFormField(
                    controller: _phone,
                    keyboardType: TextInputType.phone,
                    autofillHints: const [AutofillHints.telephoneNumber],
                    decoration: const InputDecoration(labelText: 'Phone number', hintText: '+91 98765 43210'),
                    validator: (v) => Validators.phone(v),
                  ),
                  TextFormField(
                    controller: _email,
                    keyboardType: TextInputType.emailAddress,
                    autofillHints: const [AutofillHints.email],
                    decoration: const InputDecoration(labelText: 'Email'),
                    validator: (v) => Validators.email(v),
                  ),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Shipping address', style: AppText.headline(size: 24)),
                const SizedBox(height: 18),
                TextFormField(
                  controller: _line1,
                  autofillHints: const [AutofillHints.streetAddressLine1],
                  decoration: const InputDecoration(labelText: 'House / flat, street'),
                  validator: (v) => Validators.minLength(v, 3, 'Address'),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _line2,
                  autofillHints: const [AutofillHints.streetAddressLine2],
                  decoration: const InputDecoration(labelText: 'Area, landmark (optional)'),
                ),
                const SizedBox(height: 16),
                pair(
                  TextFormField(
                    controller: _city,
                    autofillHints: const [AutofillHints.addressCity],
                    decoration: const InputDecoration(labelText: 'City'),
                    validator: (v) => Validators.minLength(v, 2, 'City'),
                  ),
                  TextFormField(
                    controller: _state,
                    autofillHints: const [AutofillHints.addressState],
                    decoration: const InputDecoration(labelText: 'State'),
                    validator: (v) => Validators.minLength(v, 2, 'State'),
                  ),
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _pincode,
                  keyboardType: TextInputType.number,
                  maxLength: 6,
                  autofillHints: const [AutofillHints.postalCode],
                  decoration: const InputDecoration(labelText: 'PIN code', counterText: ''),
                  validator: Validators.pincode,
                ),
                const SizedBox(height: 16),
                TextFormField(
                  controller: _notes,
                  maxLines: 2,
                  maxLength: 500,
                  decoration: const InputDecoration(labelText: 'Note for the artist (optional)'),
                ),
              ],
            ),
          ),
          const SizedBox(height: 20),
          Panel(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text('Payment', style: AppText.headline(size: 24)),
                const SizedBox(height: 14),
                for (final m in PaymentMethod.values)
                  _PaymentOption(
                    method: m,
                    selected: _method == m,
                    onTap: _submitting ? null : () => setState(() => _method = m),
                  ),
              ],
            ),
          ),
        ],
      ),
    );
  }
}

class _PaymentOption extends StatelessWidget {
  const _PaymentOption({required this.method, required this.selected, required this.onTap});

  final PaymentMethod method;
  final bool selected;
  final VoidCallback? onTap;

  static const _icons = {
    PaymentMethod.cod: Icons.payments_outlined,
    PaymentMethod.upi: Icons.qr_code_2,
    PaymentMethod.razorpay: Icons.credit_card,
  };
  static const _hints = {
    PaymentMethod.cod: 'Pay in cash when your painting arrives',
    PaymentMethod.upi: 'GPay, PhonePe, Paytm or any UPI app',
    PaymentMethod.razorpay: 'Cards, netbanking & wallets (test mode)',
  };

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 10),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(10),
        child: AnimatedContainer(
          duration: const Duration(milliseconds: 160),
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: selected ? AppColors.cream : AppColors.paper,
            borderRadius: BorderRadius.circular(10),
            border: Border.all(color: selected ? AppColors.charcoal : AppColors.border, width: selected ? 1.4 : 1),
          ),
          child: Row(
            children: [
              Icon(_icons[method], color: selected ? AppColors.terracotta : AppColors.muted),
              const SizedBox(width: 14),
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(method.label, style: AppText.body(size: 15).copyWith(fontWeight: FontWeight.w600)),
                    Text(_hints[method]!, style: AppText.label(size: 12.5)),
                  ],
                ),
              ),
              Icon(
                selected ? Icons.radio_button_checked : Icons.radio_button_unchecked,
                color: selected ? AppColors.charcoal : AppColors.border,
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _OrderSummary extends StatelessWidget {
  const _OrderSummary({
    required this.cart,
    required this.submitting,
    required this.method,
    required this.onSubmit,
  });

  final CartProvider cart;
  final bool submitting;
  final PaymentMethod method;
  final VoidCallback onSubmit;

  @override
  Widget build(BuildContext context) {
    return Panel(
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text('Your order', style: AppText.headline(size: 24)),
          const SizedBox(height: 16),
          for (final p in cart.items)
            Padding(
              padding: const EdgeInsets.only(bottom: 12),
              child: Row(
                children: [
                  ClipRRect(
                    borderRadius: BorderRadius.circular(4),
                    child: SizedBox(width: 52, height: 62, child: ArtImage(p.imageUrl)),
                  ),
                  const SizedBox(width: 12),
                  Expanded(
                    child: Column(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Text(p.title, maxLines: 1, overflow: TextOverflow.ellipsis, style: AppText.body(size: 14)),
                        Text(p.dimensions, style: AppText.label(size: 12)),
                      ],
                    ),
                  ),
                  Text(formatInr(p.price), style: AppText.body(size: 14)),
                ],
              ),
            ),
          const Divider(height: 24),
          Row(
            children: [
              Expanded(child: Text('Shipping', style: AppText.body(size: 14))),
              Text('Free', style: AppText.body(size: 14, color: AppColors.sage)),
            ],
          ),
          const SizedBox(height: 8),
          Row(
            children: [
              Expanded(child: Text('Total', style: AppText.body(size: 16).copyWith(fontWeight: FontWeight.w700))),
              Text(formatInr(cart.total), style: AppText.headline(size: 26)),
            ],
          ),
          const SizedBox(height: 20),
          SizedBox(
            width: double.infinity,
            child: FilledButton(
              onPressed: submitting ? null : onSubmit,
              child: submitting
                  ? const SizedBox(
                      width: 20,
                      height: 20,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.cream),
                    )
                  : Text(method == PaymentMethod.cod ? 'Place order' : 'Continue to payment'),
            ),
          ),
          const SizedBox(height: 12),
          Row(
            children: [
              const Icon(Icons.lock_outline, size: 14, color: AppColors.muted),
              const SizedBox(width: 6),
              Expanded(
                child: Text(
                  'Your details are only used to deliver your painting.',
                  style: AppText.label(size: 12),
                ),
              ),
            ],
          ),
        ],
      ),
    );
  }
}
