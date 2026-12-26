import 'dart:convert';

const String _cafe =
    'Thank you for visiting the Quail Cafe! Show this '
    'code at the counter for a free coffee with your next breakfast. Valid '
    'until the end of March.';

const String _room =
    'Room 214 is on the second floor. Take the lift to '
    'the left of the reception desk, then follow the signs to the '
    'conference rooms.';

/// Payloads of the compression tests and of the ADR 0068 measurements,
/// written for the tests, not taken from the dictionaries.
final List<String> compressCorpus = [
  [
    'https://www.example.org/events/2027/spring-concert',
    '?utm_source=qr&utm_medium=poster',
  ].join(),
  'https://shop.example.com/products/olive-oil-500ml?ref=label&lang=en',
  'https://play.google.com/store/apps/details?id=com.example.birdwatch',
  jsonEncode({
    'id': 'T-20391',
    'type': 'ticket',
    'name': 'Ada Quail',
    'event': 'Spring Concert',
    'seat': 'B12',
    'price': {'amount': 45.5, 'currency': 'EUR'},
    'status': 'active',
  }),
  jsonEncode({
    'sku': 'OL-500',
    'name': 'Olive oil',
    'items': [
      {'sku': 'OL-500', 'qty': 2},
      {'sku': 'BR-01', 'qty': 1},
    ],
    'created': '2026-12-24T10:30:00Z',
  }),
  [
    'BEGIN:VCARD',
    'VERSION:3.0',
    'N:Quail;Ada;;;',
    'FN:Ada Quail',
    'ORG:Quail Labs',
    'TITLE:Engineer',
    'TEL;TYPE=CELL:+34 600 123 456',
    'EMAIL;TYPE=INTERNET:ada@quail.example',
    'URL:https://quail.example',
    'END:VCARD',
  ].join('\r\n'),
  [
    'BEGIN:VCARD',
    'VERSION:3.0',
    'N:Lovelace;Grace;;;',
    'FN:Grace Lovelace',
    'ORG:Analytical Engines Ltd',
    'TEL;TYPE=WORK,VOICE:+1 555 010 4477',
    'EMAIL:grace@engines.example',
    'ADR;TYPE=WORK:;;12 Market Street;London;;EC1A 1BB;UK',
    'END:VCARD',
  ].join('\r\n'),
  'WIFI:T:WPA;S:Quail Cafe Guest;P:sunflower-seeds-42;H:false;;',
  'WIFI:T:SAE;S:Home Office 5G;P:correct horse battery staple;;',
  _cafe,
  _room,
];
