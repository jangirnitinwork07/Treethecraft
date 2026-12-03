import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:share_plus/share_plus.dart';
import 'package:url_launcher/url_launcher.dart';

import '../../data/models/order.dart';
import '../../data/models/painting.dart';
import '../config/api_config.dart';
import '../widgets/common.dart';
import 'formatters.dart';

/// Opens a WhatsApp chat with the artist, pre-filled with [message].
Future<void> openArtistWhatsApp(BuildContext context, String message) async {
  final uri = ApiConfig.whatsAppUri(message);
  bool ok = false;
  try {
    ok = await launchUrl(uri, mode: LaunchMode.externalApplication);
  } catch (_) {
    ok = false;
  }
  if (!ok && context.mounted) {
    showMessage(context, 'Could not open WhatsApp. Please message the artist at +${ApiConfig.artistWhatsAppNumber}.',
        error: true);
  }
}

String paintingInquiryMessage(Painting p) {
  final price = p.isSold ? 'Sold' : formatInr(p.price);
  return 'Hi! I\'m interested in your painting "${p.title}" ($price, ${p.dimensions}).\n'
      '${ApiConfig.paintingUrl(p.id)}\n\n'
      'Could you tell me more about it?';
}

String orderDetailsMessage(Order o) {
  final items = o.items.map((i) => '• ${i.title} — ${formatInr(i.price)}').join('\n');
  return 'Hi! I just placed an order on TreeTheCraft.\n\n'
      'Order ID: ${o.id}\n'
      'Reference: #${shortId(o.id)}\n'
      'Name: ${o.buyerName}\n'
      'Phone: ${o.phone}\n\n'
      '$items\n'
      'Total: ${formatInr(o.total)}\n'
      'Payment: ${o.paymentMethod.label} (${o.isPaid ? 'Paid' : 'Pay on delivery'})\n\n'
      'Shipping to:\n${o.address.multiline}';
}

/// Shares a painting via the system share sheet; falls back to copying the
/// link when sharing isn't available (e.g. desktop browsers without Web Share).
Future<void> sharePainting(BuildContext context, Painting p) async {
  final link = ApiConfig.paintingUrl(p.id);
  final text = '"${p.title}" — an original painting on TreeTheCraft\n$link';
  final box = context.findRenderObject() as RenderBox?;
  try {
    await Share.share(
      text,
      subject: '${p.title} — TreeTheCraft',
      sharePositionOrigin: box == null ? null : box.localToGlobal(Offset.zero) & box.size,
    );
  } catch (_) {
    await Clipboard.setData(ClipboardData(text: link));
    if (context.mounted) showMessage(context, 'Link copied to clipboard');
  }
}
