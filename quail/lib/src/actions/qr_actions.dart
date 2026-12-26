import 'package:quail/src/actions/ics_file.dart';
import 'package:quail/src/actions/qr_action.dart';
import 'package:quail/src/actions/qr_action_kind.dart';
import 'package:quail/src/actions/qr_link_check.dart';
import 'package:quail/src/content/qr_content.dart';

QrAction _open(Uri uri) =>
    QrAction(QrActionKind.open, uri: uri, link: QrLinkCheck.of(uri));

QrAction _copy(String text) => QrAction(QrActionKind.copy, text: text);

QrAction _contact(ContactContent c) => QrAction(
  QrActionKind.addContact,
  fileName: 'contact.vcf',
  mimeType: 'text/vcard',
  fileText: ContactContent(
    c.name,
    phones: c.phones,
    emails: c.emails,
    organization: c.organization,
    url: c.url,
    address: c.address,
    note: c.note,
  ).toPayload(),
);

/// The actions to offer for [content], most useful first (ADR 0046).
/// [now] stamps calendar files.
List<QrAction> actionsFor(QrContent content, {DateTime? now}) =>
    switch (content) {
      UrlContent(:final uri) => [_open(uri), _copy('$uri')],
      DeepLinkContent(:final uri) => [_open(uri)],
      PhoneContent(:final number) => [
        QrAction(
          QrActionKind.call,
          uri: Uri(scheme: 'tel', path: number),
        ),
        QrAction(
          QrActionKind.message,
          uri: Uri(scheme: 'sms', path: number),
        ),
        _copy(number),
      ],
      SmsContent() => [
        QrAction(QrActionKind.message, uri: Uri.parse(content.toPayload())),
      ],
      EmailContent() => [
        QrAction(QrActionKind.email, uri: Uri.parse(content.toPayload())),
      ],
      WifiContent(:final password) => [
        QrAction(QrActionKind.joinWifi, text: content.toPayload()),
        if (password != null) _copy(password),
      ],
      ContactContent() => [_contact(content)],
      CalendarContent() => [
        QrAction(
          QrActionKind.addEvent,
          fileName: 'event.ics',
          mimeType: 'text/calendar',
          fileText: icsFile(content, now ?? DateTime.now()),
        ),
      ],
      GeoContent() => [
        QrAction(QrActionKind.showMap, uri: Uri.parse(content.toPayload())),
      ],
      TextContent(:final text) => [_copy(text)],
      _ => [_copy(content.toPayload())],
    };
