import 'dart:typed_data';

import 'package:flutter/material.dart';
import 'package:image_picker/image_picker.dart';

import '../theme/app_theme.dart';
import 'art_image.dart';
import 'common.dart';

/// An image chosen on the device, kept as bytes so it works on web and mobile.
class PickedImage {
  const PickedImage(this.bytes, this.name);
  final Uint8List bytes;
  final String name;
}

Future<PickedImage?> pickImage(BuildContext context, {double maxDimension = 2400}) async {
  try {
    final file = await ImagePicker().pickImage(
      source: ImageSource.gallery,
      maxWidth: maxDimension,
      maxHeight: maxDimension,
      imageQuality: 90,
    );
    if (file == null) return null;
    final bytes = await file.readAsBytes();
    const maxBytes = 10 * 1024 * 1024;
    if (bytes.length > maxBytes) {
      if (context.mounted) showMessage(context, 'Please choose an image under 10 MB', error: true);
      return null;
    }
    return PickedImage(bytes, file.name.isEmpty ? 'image.jpg' : file.name);
  } catch (e) {
    if (context.mounted) showMessage(context, 'Could not open the image: $e', error: true);
    return null;
  }
}

/// Tap-to-choose image box with a preview. Shows [picked] if set, else [existingUrl].
class ImagePickerField extends StatelessWidget {
  const ImagePickerField({
    super.key,
    required this.label,
    required this.onPick,
    this.onClear,
    this.picked,
    this.existingUrl,
    this.height = 220,
    this.errorText,
  });

  final String label;
  final PickedImage? picked;
  final String? existingUrl;
  final VoidCallback onPick;
  final VoidCallback? onClear;
  final double height;
  final String? errorText;

  @override
  Widget build(BuildContext context) {
    final hasImage = picked != null || (existingUrl != null && existingUrl!.isNotEmpty);
    return Column(
      crossAxisAlignment: CrossAxisAlignment.start,
      children: [
        Text(label, style: AppText.label(color: AppColors.charcoal)),
        const SizedBox(height: 8),
        InkWell(
          onTap: onPick,
          borderRadius: BorderRadius.circular(12),
          child: Container(
            height: height,
            width: double.infinity,
            clipBehavior: Clip.antiAlias,
            decoration: BoxDecoration(
              color: AppColors.paper,
              borderRadius: BorderRadius.circular(12),
              border: Border.all(color: errorText != null ? AppColors.error : AppColors.border, width: 1.2),
            ),
            child: hasImage
                ? Stack(
                    fit: StackFit.expand,
                    children: [
                      Container(
                        color: AppColors.linen,
                        child: picked != null
                            ? Image.memory(picked!.bytes, fit: BoxFit.contain)
                            : ArtImage(existingUrl, fit: BoxFit.contain),
                      ),
                      Positioned(
                        right: 8,
                        top: 8,
                        child: Row(
                          children: [
                            _RoundIcon(icon: Icons.edit_outlined, tooltip: 'Change image', onTap: onPick),
                            if (onClear != null) ...[
                              const SizedBox(width: 6),
                              _RoundIcon(icon: Icons.close, tooltip: 'Remove image', onTap: onClear!),
                            ],
                          ],
                        ),
                      ),
                    ],
                  )
                : Column(
                    mainAxisAlignment: MainAxisAlignment.center,
                    children: [
                      const Icon(Icons.add_photo_alternate_outlined, size: 36, color: AppColors.muted),
                      const SizedBox(height: 10),
                      Text('Click to choose an image', style: AppText.label(color: AppColors.charcoal)),
                      const SizedBox(height: 4),
                      Text('JPEG, PNG or WebP · up to 10 MB', style: AppText.label(size: 12)),
                    ],
                  ),
          ),
        ),
        if (errorText != null) ...[
          const SizedBox(height: 6),
          Text(errorText!, style: AppText.label(size: 12, color: AppColors.error)),
        ],
      ],
    );
  }
}

class _RoundIcon extends StatelessWidget {
  const _RoundIcon({required this.icon, required this.tooltip, required this.onTap});
  final IconData icon;
  final String tooltip;
  final VoidCallback onTap;

  @override
  Widget build(BuildContext context) {
    return Material(
      color: AppColors.paper,
      shape: const CircleBorder(),
      elevation: 1,
      child: IconButton(
        tooltip: tooltip,
        onPressed: onTap,
        icon: Icon(icon, size: 18, color: AppColors.charcoal),
        constraints: const BoxConstraints.tightFor(width: 36, height: 36),
        padding: EdgeInsets.zero,
      ),
    );
  }
}
