// lib/features/help/models/support_contact.dart
import 'package:bizledger/core/utils/mailto.dart';

/// Where support and feedback email goes, and the templates it starts from.
///
/// Plain data and plain Dart on purpose: to change the address or reword a
/// template, edit this file and nothing else.
abstract final class SupportContact {
  static const String email = 'gabisworkspace@outlook.com';

  static const String supportSubject = 'BizLedger support request';
  static const String feedbackSubject = 'BizLedger feedback';

  /// Opens in the owner's mail app with this text already filled in. The
  /// prompts are there so the message arrives with the details needed to
  /// help, instead of "it doesn't work".
  static const String supportBody = '''Hi BizLedger team,

I need help with:
(Describe what happened, or what you were trying to do)


What I expected to happen:


Thank you!
(Tip: you can attach a screenshot to this email.)
''';

  static const String feedbackBody = '''Hi BizLedger team,

Here is my feedback on the app.

What I like:


What could be better:


An idea for a new feature:


Thank you!
''';

  static Uri supportUri() =>
      buildMailtoUri(to: email, subject: supportSubject, body: supportBody);

  static Uri feedbackUri() =>
      buildMailtoUri(to: email, subject: feedbackSubject, body: feedbackBody);
}