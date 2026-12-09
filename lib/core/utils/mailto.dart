// lib/core/utils/mailto.dart

/// Builds a `mailto:` link that mail apps (Gmail, Outlook, Samsung Email...)
/// read correctly.
///
/// Why not `Uri(queryParameters: {...})`: that encodes a space as `+`, which
/// is right for web forms but wrong for `mailto:`, so a subject of "Hi there"
/// would arrive as "Hi+there". `Uri.encodeComponent` writes `%20` instead.
///
/// Line breaks in [body] are written as CRLF (`%0D%0A`), which is what RFC 6068
/// asks for and what stricter mail apps need to show separate lines.
Uri buildMailtoUri({required String to, String? subject, String? body}) {
  if (to.trim().isEmpty) {
    throw ArgumentError.value(to, 'to', 'A recipient is required.');
  }

  final parts = <String>[
    if (subject != null) 'subject=${Uri.encodeComponent(subject)}',
    if (body != null) 'body=${Uri.encodeComponent(_withCrlf(body))}',
  ];

  return Uri(
    scheme: 'mailto',
    path: to.trim(),
    query: parts.isEmpty ? null : parts.join('&'),
  );
}

/// Normalises every kind of line break to CRLF.
String _withCrlf(String text) {
  return text.replaceAll('\r\n', '\n').replaceAll('\n', '\r\n');
}