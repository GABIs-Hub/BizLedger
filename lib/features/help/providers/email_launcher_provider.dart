// lib/features/help/providers/email_launcher_provider.dart
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:url_launcher/url_launcher.dart';

/// Opens a link (here, a `mailto:`) in the phone's own app. On Android that
/// is the mail app the owner picks (Gmail, Outlook, Samsung Email...), or the
/// chooser if they have several. Returns false when nothing could handle it.
///
/// A provider so tests can replace it: a test cannot open a real mail app.
///
/// It calls `launchUrl` directly and treats `false` as the failure case,
/// which is what url_launcher's own documentation recommends over checking
/// `canLaunchUrl` first. That check needs extra Android declarations and can
/// give a false "no" on newer Android versions.
final emailLauncherProvider = Provider<Future<bool> Function(Uri uri)>((ref) {
  return (uri) async {
    try {
      return await launchUrl(uri, mode: LaunchMode.externalApplication);
    } catch (_) {
      // No app registered for mailto: surfaces as an exception on some
      // devices and as `false` on others. Callers handle both the same way.
      return false;
    }
  };
});