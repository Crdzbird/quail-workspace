import 'package:quail_cli/src/sheet_template.dart';

/// Built-in label sheets (ADR 0058). Check a test print against your
/// sheets before a large run; makers' tolerances vary.
const Map<String, SheetTemplate> sheetTemplates = {
  'avery-l7160': SheetTemplate(
    pageWidth: 210,
    pageHeight: 297,
    columns: 3,
    rows: 7,
    labelWidth: 63.5,
    labelHeight: 38.1,
    left: 7.25,
    top: 15.15,
    pitchX: 66.04,
    pitchY: 38.1,
  ),
  'avery-l7163': SheetTemplate(
    pageWidth: 210,
    pageHeight: 297,
    columns: 2,
    rows: 7,
    labelWidth: 99.1,
    labelHeight: 38.1,
    left: 4.65,
    top: 15.15,
    pitchX: 101.6,
    pitchY: 38.1,
  ),
  'avery-l7651': SheetTemplate(
    pageWidth: 210,
    pageHeight: 297,
    columns: 5,
    rows: 13,
    labelWidth: 38.1,
    labelHeight: 21.2,
    left: 4.7,
    top: 10.7,
    pitchX: 40.6,
    pitchY: 21.2,
  ),
  'avery-5160': SheetTemplate(
    pageWidth: 215.9,
    pageHeight: 279.4,
    columns: 3,
    rows: 10,
    labelWidth: 66.675,
    labelHeight: 25.4,
    left: 4.7625,
    top: 12.7,
    pitchX: 69.85,
    pitchY: 25.4,
  ),
};
