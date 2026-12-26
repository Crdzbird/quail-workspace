/// Command line tools for quail QR codes: `quail sheet` lays out label
/// sheets from a CSV or a count as print-ready PDF or SVG (ADR 0058);
/// `quail backup` prints a file as pages of codes with parity and
/// `quail restore` rebuilds it from scans (ADR 0082).
library;

export 'src/backup_command.dart' show backupParser, runBackup;
export 'src/backup_pdf.dart' show backupPdf;
export 'src/csv.dart' show parseCsv;
export 'src/fill_template.dart' show fillTemplate;
export 'src/label_parts.dart' show SheetLabel;
export 'src/png_frame.dart' show pngFrame;
export 'src/restore_command.dart' show restoreParser, runRestore;
export 'src/sheet_command.dart' show runSheet, sheetParser;
export 'src/sheet_pdf.dart' show sheetPdf;
export 'src/sheet_svg.dart' show sheetSvg;
export 'src/sheet_template.dart' show SheetTemplate;
export 'src/templates.dart' show sheetTemplates;
