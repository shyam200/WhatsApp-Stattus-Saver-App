import 'package:flutter/material.dart';

import '../../core/method_channels/ws_platform_channel.dart';
import '../../injection/injection_container.dart';
import '../../l10n/l10n.dart';

/// Opens WhatsApp, or tells the user it isn't installed.
Future<void> openWhatsAppOrNotify(BuildContext context) async {
  final opened = await di<WSPlatformChannel>().openWhatsApp();
  if (opened || !context.mounted) return;
  ScaffoldMessenger.of(context)
    ..hideCurrentSnackBar()
    ..showSnackBar(SnackBar(
      behavior: SnackBarBehavior.floating,
      shape: RoundedRectangleBorder(borderRadius: BorderRadius.circular(14)),
      content: Text(context.l10n.whatsAppNotInstalled),
    ));
}
