import 'dart:convert';
import 'dart:typed_data';

/// One part of a Word document: a heading and its lines.
typedef Section = ({String title, List<String> lines, bool numbered});

/// A small Word (.docx) file. A .docx is a zip of a few XML files.
Uint8List wordFile({
  required String title,
  required String note,
  required List<Section> sections,
}) {
  String safe(String s) => const HtmlEscape(HtmlEscapeMode.element)
      .convert(s)
      .replaceAll(RegExp('[\u0000-\u0008\u000B\u000C\u000E-\u001F]'), '');
  String line(
    String text, {
    int half = 24,
    bool bold = false,
    int after = 120,
  }) =>
      '<w:p><w:pPr><w:spacing w:after="$after"/></w:pPr><w:r><w:rPr>'
      '<w:rFonts w:ascii="Nirmala UI" w:hAnsi="Nirmala UI" w:cs="Nirmala UI"/>'
      '${bold ? '<w:b/><w:bCs/>' : ''}<w:sz w:val="$half"/><w:szCs w:val="$half"/>'
      '</w:rPr><w:t xml:space="preserve">${safe(text)}</w:t></w:r></w:p>';

  final body = StringBuffer()
    ..write(line(title, half: 36, bold: true))
    ..write(note.isEmpty ? '' : line(note, half: 22, after: 240));
  for (final s in sections) {
    if (s.title.isNotEmpty) {
      body.write(line(s.title, half: 28, bold: true));
    }
    for (final (i, text) in s.lines.indexed) {
      body.write(line(s.numbered ? '${i + 1}. $text' : text));
    }
  }
  const xml = '<?xml version="1.0" encoding="UTF-8" standalone="yes"?>';
  const pkg = 'http://schemas.openxmlformats.org/package/2006';
  const office =
      'http://schemas.openxmlformats.org/officeDocument/2006/relationships';
  return _zip({
    '[Content_Types].xml':
        '$xml<Types xmlns="$pkg/content-types">'
        '<Default Extension="rels" ContentType="application/vnd.openxmlformats-package.relationships+xml"/>'
        '<Default Extension="xml" ContentType="application/xml"/>'
        '<Override PartName="/word/document.xml" ContentType="application/vnd.openxmlformats-officedocument.wordprocessingml.document.main+xml"/>'
        '</Types>',
    '_rels/.rels':
        '$xml<Relationships xmlns="$pkg/relationships">'
        '<Relationship Id="rId1" Type="$office/officeDocument" Target="word/document.xml"/>'
        '</Relationships>',
    'word/document.xml':
        '$xml<w:document xmlns:w="http://schemas.openxmlformats.org/wordprocessingml/2006/main">'
        '<w:body>$body<w:sectPr><w:pgSz w:w="11906" w:h="16838"/>'
        '<w:pgMar w:top="1200" w:right="1200" w:bottom="1200" w:left="1200" w:header="600" w:footer="600" w:gutter="0"/>'
        '</w:sectPr></w:body></w:document>',
  });
}

/// An uncompressed zip, which Word opens like any other.
Uint8List _zip(Map<String, String> files) {
  final out = BytesBuilder(), index = BytesBuilder();
  void put(BytesBuilder b, List<(int value, int size)> fields) {
    for (final (value, size) in fields) {
      for (var i = 0; i < size; i++) {
        b.addByte((value >> (8 * i)) & 0xFF);
      }
    }
  }

  files.forEach((name, text) {
    final path = ascii.encode(name), data = utf8.encode(text);
    final offset = out.length;
    // Version, flags, method, time, date (1 January 2026), checksum, sizes.
    final shared = [
      (20, 2), (0, 2), (0, 2), (0, 2), (0x5C21, 2), //
      (_crc(data), 4), (data.length, 4), (data.length, 4), //
      (path.length, 2), (0, 2),
    ];
    put(out, [(0x04034B50, 4), ...shared]);
    out
      ..add(path)
      ..add(data);
    put(index, [
      (0x02014B50, 4), (20, 2), ...shared, //
      (0, 2), (0, 2), (0, 2), (0, 4), (offset, 4),
    ]);
    index.add(path);
  });
  final start = out.length, size = index.length;
  out.add(index.takeBytes());
  put(out, [
    (0x06054B50, 4), (0, 2), (0, 2), (files.length, 2), (files.length, 2), //
    (size, 4), (start, 4), (0, 2),
  ]);
  return out.takeBytes();
}

int _crc(List<int> data) {
  var crc = 0xFFFFFFFF;
  for (final byte in data) {
    crc ^= byte;
    for (var i = 0; i < 8; i++) {
      crc = crc & 1 == 1 ? (crc >> 1) ^ 0xEDB88320 : crc >> 1;
    }
  }
  return crc ^ 0xFFFFFFFF;
}
