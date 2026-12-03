import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:provider/provider.dart';

import '../../core/theme/app_theme.dart';
import '../../core/utils/validators.dart';
import '../../core/widgets/common.dart';
import '../../core/widgets/image_picker_field.dart';
import '../../core/widgets/responsive.dart';
import '../../data/models/painting.dart';
import '../../data/services/api_client.dart';
import '../../providers/admin_provider.dart';
import '../../providers/gallery_provider.dart';

/// Create (painting == null) or edit a painting. Pops `true` when saved.
class PaintingFormScreen extends StatefulWidget {
  const PaintingFormScreen({super.key, this.painting});

  final Painting? painting;

  @override
  State<PaintingFormScreen> createState() => _PaintingFormScreenState();
}

class _PaintingFormScreenState extends State<PaintingFormScreen> {
  final _formKey = GlobalKey<FormState>();
  late final TextEditingController _title;
  late final TextEditingController _dimensions;
  late final TextEditingController _price;
  late final TextEditingController _year;
  late final TextEditingController _description;

  late PaintingCategory _category;
  late PaintingStatus _status;
  PickedImage? _picked;
  String? _imageError;
  bool _saving = false;

  bool get _isEdit => widget.painting != null;

  @override
  void initState() {
    super.initState();
    final p = widget.painting;
    _title = TextEditingController(text: p?.title ?? '');
    _dimensions = TextEditingController(text: p?.dimensions ?? '');
    _price = TextEditingController(text: p == null ? '' : '${p.price}');
    _year = TextEditingController(text: p?.year?.toString() ?? '');
    _description = TextEditingController(text: p?.description ?? '');
    _category = p?.category ?? PaintingCategory.oil;
    _status = p?.status ?? PaintingStatus.available;
  }

  @override
  void dispose() {
    for (final c in [_title, _dimensions, _price, _year, _description]) {
      c.dispose();
    }
    super.dispose();
  }

  Future<void> _save() async {
    final formOk = _formKey.currentState?.validate() ?? false;
    final hasImage = _picked != null || (widget.painting?.imageUrl.isNotEmpty ?? false);
    setState(() => _imageError = hasImage ? null : 'Please add a photo of the painting');
    if (!formOk || !hasImage) return;

    setState(() => _saving = true);
    final admin = context.read<AdminProvider>();
    final gallery = context.read<GalleryProvider>();
    try {
      var imageUrl = widget.painting?.imageUrl ?? '';
      final picked = _picked;
      if (picked != null) {
        imageUrl = await admin.uploadPaintingImage(picked.bytes, picked.name);
      }
      final yearText = _year.text.trim();
      final body = <String, dynamic>{
        'title': _title.text.trim(),
        'category': _category.value,
        'dimensions': _dimensions.text.trim(),
        'price': int.parse(_price.text.trim()),
        'image_url': imageUrl,
        'description': _description.text.trim(),
        'status': _status.value,
        'year': yearText.isEmpty ? null : int.parse(yearText),
      };
      await admin.savePainting(id: widget.painting?.id, body: body);
      gallery.refresh();
      if (!mounted) return;
      showMessage(context, _isEdit ? 'Painting updated' : 'Painting added to the gallery');
      Navigator.of(context).pop(true);
    } on ApiException catch (e) {
      if (!mounted) return;
      setState(() => _saving = false);
      showMessage(context, e.message, error: true);
    }
  }

  @override
  Widget build(BuildContext context) {
    final wide = context.screenWidth >= Breakpoints.tablet;
    final imageField = ImagePickerField(
      label: 'Painting photo',
      picked: _picked,
      existingUrl: widget.painting?.imageUrl,
      height: wide ? 460 : 280,
      errorText: _imageError,
      onPick: () async {
        final img = await pickImage(context);
        if (img != null && mounted) {
          setState(() {
            _picked = img;
            _imageError = null;
          });
        }
      },
    );

    final fields = Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        TextFormField(
          controller: _title,
          textCapitalization: TextCapitalization.words,
          decoration: const InputDecoration(labelText: 'Title'),
          validator: (v) => Validators.required(v, 'Title'),
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<PaintingCategory>(
          value: _category,
          dropdownColor: AppColors.paper,
          decoration: const InputDecoration(labelText: 'Category / medium'),
          items: [
            for (final c in PaintingCategory.values) DropdownMenuItem(value: c, child: Text(c.label)),
          ],
          onChanged: (v) => setState(() => _category = v ?? _category),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _dimensions,
          decoration: const InputDecoration(labelText: 'Dimensions', hintText: 'e.g. 24 x 36 inches'),
          validator: (v) => Validators.required(v, 'Dimensions'),
        ),
        const SizedBox(height: 16),
        Row(
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Expanded(
              child: TextFormField(
                controller: _price,
                keyboardType: TextInputType.number,
                inputFormatters: [FilteringTextInputFormatter.digitsOnly],
                decoration: const InputDecoration(labelText: 'Price', prefixText: '₹ '),
                validator: (v) => Validators.positiveInt(v, 'Price'),
              ),
            ),
            const SizedBox(width: 16),
            Expanded(
              child: TextFormField(
                controller: _year,
                keyboardType: TextInputType.number,
                inputFormatters: [
                  FilteringTextInputFormatter.digitsOnly,
                  LengthLimitingTextInputFormatter(4),
                ],
                decoration: const InputDecoration(labelText: 'Year (optional)'),
                validator: (v) {
                  if (v == null || v.trim().isEmpty) return null;
                  final y = int.tryParse(v.trim());
                  return (y == null || y < 1900 || y > 2100) ? 'Enter a valid year' : null;
                },
              ),
            ),
          ],
        ),
        const SizedBox(height: 16),
        DropdownButtonFormField<PaintingStatus>(
          value: _status,
          dropdownColor: AppColors.paper,
          decoration: const InputDecoration(labelText: 'Availability'),
          items: [
            for (final s in PaintingStatus.values) DropdownMenuItem(value: s, child: Text(s.label)),
          ],
          onChanged: (v) => setState(() => _status = v ?? _status),
        ),
        const SizedBox(height: 16),
        TextFormField(
          controller: _description,
          minLines: 5,
          maxLines: 10,
          maxLength: 5000,
          decoration: const InputDecoration(
            labelText: 'Description / story behind the painting',
            alignLabelWithHint: true,
          ),
        ),
      ],
    );

    return Scaffold(
      appBar: AppBar(
        title: Text(_isEdit ? 'Edit painting' : 'Add painting'),
        shape: const Border(bottom: BorderSide(color: AppColors.border)),
        actions: [
          Padding(
            padding: const EdgeInsets.only(right: 12),
            child: FilledButton(
              onPressed: _saving ? null : _save,
              style: FilledButton.styleFrom(padding: const EdgeInsets.symmetric(horizontal: 20, vertical: 12)),
              child: _saving
                  ? const SizedBox(
                      width: 18,
                      height: 18,
                      child: CircularProgressIndicator(strokeWidth: 2, color: AppColors.cream),
                    )
                  : const Text('Save'),
            ),
          ),
        ],
      ),
      body: Form(
        key: _formKey,
        child: SingleChildScrollView(
          child: ContentWidth(
            maxWidth: 1100,
            padVertical: 28,
            child: wide
                ? Row(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Expanded(flex: 5, child: imageField),
                      const SizedBox(width: 32),
                      Expanded(flex: 6, child: Panel(child: fields)),
                    ],
                  )
                : Column(children: [imageField, const SizedBox(height: 20), Panel(child: fields)]),
          ),
        ),
      ),
    );
  }
}
