import 'package:material_ui/material_ui.dart';
import 'package:flutter/services.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:bizledger/core/utils/mailto.dart';
import 'package:bizledger/features/help/models/support_contact.dart';
import 'package:bizledger/features/help/providers/email_launcher_provider.dart';
import 'package:bizledger/features/help/screens/help_support_screen.dart';

void main() {
  group('buildMailtoUri', () {
    test('writes a space as %20, not +', () {
      final uri = buildMailtoUri(to: 'a@b.com', subject: 'Hi there');
      expect(uri.toString(), 'mailto:a@b.com?subject=Hi%20there');
    });

    test('escapes characters that would break the link', () {
      final uri = buildMailtoUri(to: 'a@b.com', subject: 'Q&A: 50% off? #1');
      expect(
        uri.toString(),
        'mailto:a@b.com?subject=Q%26A%3A%2050%25%20off%3F%20%231',
      );
      expect(
        buildMailtoUri(to: 'a@b.com', subject: '1+1').toString(),
        'mailto:a@b.com?subject=1%2B1',
      );
    });

    test('writes line breaks as CRLF, and never doubles them', () {
      expect(
        buildMailtoUri(to: 'a@b.com', body: 'Line 1\nLine 2').toString(),
        'mailto:a@b.com?body=Line%201%0D%0ALine%202',
      );
      expect(
        buildMailtoUri(to: 'a@b.com', body: 'A\r\nB').toString(),
        'mailto:a@b.com?body=A%0D%0AB',
      );
    });

    test('leaves the query off when there is no subject or body', () {
      expect(buildMailtoUri(to: 'a@b.com').toString(), 'mailto:a@b.com');
    });

    test('refuses a blank recipient', () {
      expect(() => buildMailtoUri(to: '  '), throwsArgumentError);
    });
  });

  group('SupportContact', () {
    test('goes to the support address', () {
      expect(SupportContact.email, 'gabisworkspace@outlook.com');
      expect(SupportContact.supportUri().path, SupportContact.email);
      expect(SupportContact.feedbackUri().path, SupportContact.email);
    });

    test('support and feedback each have their own subject', () {
      expect(
        SupportContact.supportUri().queryParameters['subject'],
        'BizLedger support request',
      );
      expect(
        SupportContact.feedbackUri().queryParameters['subject'],
        'BizLedger feedback',
      );
    });

    test('a mail app reads back exactly the template that was written', () {
      for (final (uri, body) in [
        (SupportContact.supportUri(), SupportContact.supportBody),
        (SupportContact.feedbackUri(), SupportContact.feedbackBody),
      ]) {
        expect(
          uri.queryParameters['body'],
          body.replaceAll('\n', '\r\n'),
          reason: 'body must round-trip',
        );
        // Nothing a mail app could misread: no raw spaces, plus signs or
        // line breaks anywhere in the link.
        expect(RegExp(r'[ +\r\n]').hasMatch(uri.toString()), isFalse);
      }
    });

    test('the templates give the reader something to fill in', () {
      expect(SupportContact.supportBody, contains('I need help with'));
      expect(SupportContact.feedbackBody, contains('What could be better'));
    });
  });

  group('HelpSupportScreen contact tiles', () {
    final launched = <Uri>[];
    String? copied;

    setUp(() {
      launched.clear();
      copied = null;
    });

    Future<void> pumpHelp(
      WidgetTester tester, {
      required bool mailAppAvailable,
    }) async {
      // Records what the clipboard is asked to hold, instead of using it.
      tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
        SystemChannels.platform,
        (call) async {
          if (call.method == 'Clipboard.setData') {
            copied = (call.arguments as Map)['text'] as String?;
          }
          return null;
        },
      );
      addTearDown(
        () => tester.binding.defaultBinaryMessenger.setMockMethodCallHandler(
          SystemChannels.platform,
          null,
        ),
      );

      await tester.pumpWidget(
        ProviderScope(
          overrides: [
            emailLauncherProvider.overrideWithValue((uri) async {
              launched.add(uri);
              return mailAppAvailable;
            }),
          ],
          child: const MaterialApp(home: HelpSupportScreen()),
        ),
      );
    }

    Future<void> scrollTo(WidgetTester tester, String text) async {
      await tester.scrollUntilVisible(
        find.text(text),
        300,
        scrollable: find.byType(Scrollable).first,
      );
    }

    testWidgets('Email support opens the support template', (tester) async {
      await pumpHelp(tester, mailAppAvailable: true);
      await scrollTo(tester, 'Email support');

      await tester.tap(find.text('Email support'));
      await tester.pumpAndSettle();

      expect(launched.single, SupportContact.supportUri());
      expect(find.textContaining('No email app found'), findsNothing);
    });

    testWidgets('Send feedback opens the feedback template', (tester) async {
      await pumpHelp(tester, mailAppAvailable: true);
      await scrollTo(tester, 'Send feedback');

      await tester.tap(find.text('Send feedback'));
      await tester.pumpAndSettle();

      expect(launched.single, SupportContact.feedbackUri());
    });

    testWidgets('with no mail app, the address is copied and explained', (
      tester,
    ) async {
      await pumpHelp(tester, mailAppAvailable: false);
      await scrollTo(tester, 'Email support');

      await tester.tap(find.text('Email support'));
      await tester.pumpAndSettle();

      expect(copied, SupportContact.email);
      expect(find.textContaining('No email app found'), findsOneWidget);
    });

    testWidgets('the copy button copies the address without opening mail', (
      tester,
    ) async {
      await pumpHelp(tester, mailAppAvailable: true);
      await scrollTo(tester, 'Email support');

      await tester.tap(find.byTooltip('Copy email address'));
      await tester.pumpAndSettle();

      expect(copied, SupportContact.email);
      expect(launched, isEmpty);
      expect(find.text('Email address copied'), findsOneWidget);
    });
  });
}