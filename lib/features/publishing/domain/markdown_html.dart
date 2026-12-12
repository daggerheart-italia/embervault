import 'dart:convert';

import '../../notes/domain/wikilink.dart';

const _escape = HtmlEscape(HtmlEscapeMode.unknown);

/// HTML-escapes [text] for element content and attribute values.
String escapeHtml(String text) => _escape.convert(text);

/// Renders the markdown subset the app itself previews (headings, bullets,
/// checkboxes, bold, italic, inline code, wikilinks) to HTML.
///
/// Everything is escaped *before* any markup is added, so raw HTML typed into a
/// note can never reach the output (ADR-016). [wikilink] maps a wikilink title
/// (raw, unescaped) to its replacement HTML, which must already be escaped.
String markdownToHtml(String markdown, String Function(String title) wikilink) {
  String format(String escaped) => escaped
      .replaceAllMapped(
        RegExp(r'`([^`]+)`'),
        (m) => '<code>${m.group(1)}</code>',
      )
      .replaceAllMapped(
        RegExp(r'\*\*([^*]+)\*\*'),
        (m) => '<strong>${m.group(1)}</strong>',
      )
      .replaceAllMapped(
        RegExp(r'(?<![*\w])\*([^*\s][^*]*)\*(?!\*)'),
        (m) => '<em>${m.group(1)}</em>',
      );

  // Plain segments are escaped here; wikilink titles are handed over raw and
  // the callback returns already-safe HTML.
  String inline(String raw) {
    final buf = StringBuffer();
    var last = 0;
    for (final m in wikilinkPattern.allMatches(raw)) {
      buf.write(format(escapeHtml(raw.substring(last, m.start))));
      buf.write(wikilink(m.group(1)!));
      last = m.end;
    }
    buf.write(format(escapeHtml(raw.substring(last))));
    return buf.toString();
  }

  final out = StringBuffer();
  var inList = false;
  void closeList() {
    if (inList) out.writeln('</ul>');
    inList = false;
  }

  for (final line in const LineSplitter().convert(markdown)) {
    final checkbox = RegExp(r'^- \[( |x|X)\] (.*)$').firstMatch(line);
    if (checkbox != null || line.startsWith('- ')) {
      if (!inList) out.writeln('<ul>');
      inList = true;
      final box = checkbox == null
          ? ''
          : (checkbox.group(1)!.toLowerCase() == 'x' ? '☑ ' : '☐ ');
      out.writeln(
        '<li>$box${inline(checkbox?.group(2) ?? line.substring(2))}</li>',
      );
      continue;
    }
    closeList();
    if (line.trim().isEmpty) continue;
    final heading = RegExp(r'^(#{1,3}) (.*)$').firstMatch(line);
    if (heading != null) {
      final level = heading.group(1)!.length + 1; // page title is the h1
      out.writeln('<h$level>${inline(heading.group(2)!)}</h$level>');
    } else {
      out.writeln('<p>${inline(line)}</p>');
    }
  }
  closeList();
  return out.toString();
}
