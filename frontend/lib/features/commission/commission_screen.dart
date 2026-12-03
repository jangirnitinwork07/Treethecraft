import 'package:flutter/material.dart';
import 'package:provider/provider.dart';

import '../../core/router/routes.dart';
import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/image_picker_field.dart';
import '../../core/widgets/responsive.dart';
import '../../core/widgets/site_scaffold.dart';
import '../../data/models/commission.dart';
import '../../data/services/api_client.dart';
import '../../data/services/services.dart';

class CommissionScreen extends StatefulWidget {
  const CommissionScreen({super.key});

  @override
  State<CommissionScreen> createState() => _CommissionScreenState();
}

class _CommissionScreenState extends State<CommissionScreen> {
  static const _sizes = [
    'Small — up to 12 × 16 in',
    'Medium — 18 × 24 in',
    'Large — 24 × 36 in',
    'Extra large — 36 × 48 in or more',
    'Custom size',
  ];
  static const _mediums = ['Oil', 'Acrylic', 'Watercolor', 'Mixed media', "Artist's choice"];
  static const _budgets = [
    '₹5,000 – ₹10,000',
    '₹10,000 – ₹25,000',
    '₹25,000 – ₹50,000',
    '₹50,000 – ₹1,00,000',
    'Above ₹1,00,000',
  ];

  final _formKey = GlobalKey<FormState>();
  final _name = TextEditingController();
  final _email = TextEditingController();
  final _whatsapp = TextEditingController();
  final _customSize = TextEditingController();
  final _description = TextEditingController();

  String? _size;
  String? _medium;
  String? _budget;
  PickedImage? _reference;
  bool _submitting = false;
  Commission? _submitted;

  @override
  void dispose() {
    for (final c in [_name, _email, _whatsapp, _customSize, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  String? _contactValidator(String? _) {
    if (_email.text.trim().isEmpty && _whatsapp.text.trim().isEmpty) {
      return 'Add an email or a WhatsApp number';
    }
    return null;
  }

  Future<void> _submit() async {
    if (!(_formKey.currentState?.validate() ?? false)) {
      showMessage(context, 'Please fix the highlighted fields', error: true);
      return;
    }
    setState(() => _submitting = true);
    final service = context.read<CommissionService>();
    try {
      String? referenceUrl;
      final ref = _reference;
      if (ref != null) {
        referenceUrl = await service.uploadReference(ref.bytes, ref.name);
      }
      final size = _size == 'Custom size' ? 'Custom: ${_customSize.text.trim()}' : _size!;
      final created = await service.create(CommissionRequest(
        name: _name.text.trim(),
        email: _email.text.trim(),
        whatsapp: _whatsapp.text.trim(),
        size: size,
        medium: _medium!,
        budgetRange: _budget!,
        description: _description.text.trim(),
        referenceImageUrl: referenceUrl,
      ));
      if (!mounted) return;
      setState(() {
        _submitted = created;
        _submitting = false;
      });
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _submitting = false);
      showMessage(context, e.message, error: true);
    }
  }

  void _reset() {
    _formKey.currentState?.reset();
    for (final c in [_name, _email, _whatsapp, _customSize, _description]) {
      c.clear();
    }
    setState(() {
      _size = _medium = _budget = null;
      _reference = null;
      _submitted = null;
    });
  }

  @override
  Widget build(BuildContext context) {
    return SiteScaffold(
      body: SingleChildScrollView(
        child: Column(
          children: [
            ContentWidth(
              padVertical: 40,
              child: LayoutBuilder(
                builder: (context, constraints) {
                  final wide = constraints.maxWidth >= Breakpoints.tablet;
                  final intro = _Intro(wide: wide);
                  final form = _submitted != null ? _ThankYou(commission: _submitted!, onAnother: _reset) : _buildForm();
                  if (wide) {
                    return Row(
                      crossAxisAlignment: CrossAxisAlignment.start,
                      children: [
                        Expanded(flex: 4, child: intro),
                        const SizedBox(width: 56),
                        Expanded(flex: 6, child: form),
                      ],
                    );
                  }
                  return Column(children: [intro, const SizedBox(height: 28), form]);
                },
              ),
            ),
            const SiteFooter(),
          ],
        ),
      ),
    );
  }

  Widget _buildForm() {
    final twoCol = context.screenWidth >= Breakpoints.mobile;
    Widget pair(Widget a, Widget b) => twoCol
        ? Row(crossAxisAlignment: CrossAxisAlignment.start, children: [
            Expanded(child: a),
            const SizedBox(width: 16),
            Expanded(child: b),
          ])
        : Column(children: [a, const SizedBox(height: 16), b]);

    return Panel(
      child: Form(
        key: _formKey,
        child: Column(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text('Tell me about your painting', style: AppText.headline(size: 26)),
            const SizedBox(height: 20),
            TextFormField(
              controller: _name,
              textCapitalization: TextCapitalization.words,
              decoration: const InputDecoration(labelText: 'Your name'),
              validator: (v) => Validators.minLength(v, 2, 'Name'),
            ),
            const SizedBox(height: 16),
            pair(
              TextFormField(
                controller: _email,
                keyboardType: TextInputType.emailAddress,
                decoration: const InputDecoration(labelText: 'Email'),
                validator: (v) => Validators.email(v, optional: true) ?? _contactValidator(v),
              ),
              TextFormField(
                controller: _whatsapp,
                keyboardType: TextInputType.phone,
                decoration: const InputDecoration(labelText: 'WhatsApp number', hintText: '+91 98765 43210'),
                validator: (v) =>
                    Validators.phone(v, optional: true, field: 'WhatsApp number') ?? _contactValidator(v),
              ),
            ),
            const SizedBox(height: 6),
            Text('Share at least one so I can reply.', style: AppText.label(size: 12)),
            const SizedBox(height: 16),
            pair(
              _dropdown('Painting size', _sizes, _size, (v) => setState(() => _size = v)),
              _dropdown('Preferred medium', _mediums, _medium, (v) => setState(() => _medium = v)),
            ),
            if (_size == 'Custom size') ...[
              const SizedBox(height: 16),
              TextFormField(
                controller: _customSize,
                decoration: const InputDecoration(labelText: 'Custom size', hintText: 'e.g. 30 x 40 inches'),
                validator: (v) => Validators.required(v, 'Custom size'),
              ),
            ],
            const SizedBox(height: 16),
            _dropdown('Budget range', _budgets, _budget, (v) => setState(() => _budget = v)),
            const SizedBox(height: 16),
            TextFormField(
              controller: _description,
              minLines: 4,
              maxLines: 8,
              maxLength: 3000,
              decoration: const InputDecoration(
                labelText: 'Your idea',
                alignLabelWithHint: true,
                hintText: 'Subject, mood, colours, where it will hang, any deadline…',
              ),
              validator: (v) => Validators.minLength(v, 10, 'Description'),
            ),
            const SizedBox(height: 12),
            ImagePickerField(
              label: 'Reference image (optional)',
              picked: _reference,
              height: 200,
              onPick: () async {
                final img = await pickImage(context, maxDimension: 2000);
                if (img != null && mounted) setState(() => _reference = img);
              },
              onClear: _reference == null ? null : () => setState(() => _reference = null),
            ),
            const SizedBox(height: 24),
            SizedBox(
              width: double.infinity,
              child: FilledButton(
                onPressed: _submitting ? null : _submit,
                child: _submitting
                    ? const SizedBox(
                        width: 20,
                        height: 20,
                        child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.cream),
                      )
                    : const Text('Send commission request'),
              ),
            ),
          ],
        ),
      ),
    );
  }

  Widget _dropdown(String label, List<String> items, String? value, ValueChanged<String?> onChanged) {
    return DropdownButtonFormField<String>(
      value: value,
      isExpanded: true,
      decoration: InputDecoration(labelText: label),
      dropdownColor: AppColors.paper,
      items: [for (final i in items) DropdownMenuItem(value: i, child: Text(i, overflow: TextOverflow.ellipsis))],
      onChanged: onChanged,
      validator: (v) => v == null ? 'Please choose one' : null,
    );
  }
}

class _Intro extends StatelessWidget {
  const _Intro({required this.wide});
  final bool wide;

  @override
  Widget build(BuildContext context) {
    const steps = [
      ('Share your idea', 'Tell me the subject, size, medium and budget. A reference photo helps.'),
      ('Sketch & quote', 'I reply within 2–3 days with a rough sketch, price and timeline.'),
      ('Painting begins', 'A 50% advance confirms your slot. I share progress photos.'),
      ('Delivered to you', 'Finished, signed and shipped safely across India.'),
    ];
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        const SectionTitle(
          overline: 'Commission art',
          title: 'A painting made just for you',
          subtitle: 'Portraits of a place you love, a pet, a memory, or a piece sized for that empty wall.',
        ),
        const SizedBox(height: 28),
        for (var i = 0; i < steps.length; i++)
          Padding(
            padding: const EdgeInsets.only(bottom: 18),
            child: Row(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Container(
                  width: 32,
                  height: 32,
                  alignment: Alignment.center,
                  decoration: const BoxDecoration(color: AppColors.terracottaSoft, shape: BoxShape.circle),
                  child: Text('${i + 1}', style: AppText.label(color: AppColors.terracotta)),
                ),
                const SizedBox(width: 14),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(steps[i].$1, style: AppText.body(size: 15).copyWith(fontWeight: FontWeight.w600)),
                      Text(steps[i].$2, style: AppText.body(size: 14, color: AppColors.muted)),
                    ],
                  ),
                ),
              ],
            ),
          ),
      ],
    );
  }
}

class _ThankYou extends StatelessWidget {
  const _ThankYou({required this.commission, required this.onAnother});

  final Commission commission;
  final VoidCallback onAnother;

  @override
  Widget build(BuildContext context) {
    final contact = commission.email ?? commission.whatsapp ?? '';
    return Panel(
      padding: const EdgeInsets.all(32),
      child: Column(
        children: [
          Container(
            width: 64,
            height: 64,
            decoration: const BoxDecoration(color: AppColors.sageSoft, shape: BoxShape.circle),
            child: const Icon(Icons.brush_outlined, color: AppColors.sage, size: 30),
          ),
          const SizedBox(height: 18),
          Text('Request received!', style: AppText.headline(size: 32)),
          const SizedBox(height: 10),
          Text(
            'Thank you, ${commission.name}. I\'ll get back to you at $contact '
            'within 2–3 days with a sketch and a quote.',
            textAlign: TextAlign.center,
            style: AppText.body(color: AppColors.muted),
          ),
          const SizedBox(height: 24),
          Wrap(
            spacing: 12,
            runSpacing: 12,
            alignment: WrapAlignment.center,
            children: [
              FilledButton(onPressed: () => goToGallery(context), child: const Text('Back to gallery')),
              OutlinedButton(onPressed: onAnother, child: const Text('Send another request')),
            ],
          ),
        ],
      ),
    );
  }
}
