import 'package:flutter/widgets.dart';

/// A selectable chip of the designer: [label] on a pill, filled when
/// [selected], announced as a selectable button.
final class DesignerChoice extends StatelessWidget {
  /// Creates a chip.
  const factory({
    required String label,
    required bool selected,
    required VoidCallback onTap,
    Color? swatch,
    Key? key,
  }) = DesignerChoice._;

  const new _({
    required this.label,
    required this.selected,
    required this.onTap,
    this.swatch,
    super.key,
  });

  /// The text.
  final String label;

  /// Whether it is the current choice.
  final bool selected;

  /// Called when tapped.
  final VoidCallback onTap;

  /// A colour dot before the text.
  final Color? swatch;

  @override
  Widget build(BuildContext context) {
    final ink = selected ? const Color(0xFFFFFFFF) : const Color(0xFF1B1F24);
    return Semantics(
      button: true,
      selected: selected,
      label: label,
      excludeSemantics: true,
      child: GestureDetector(
        onTap: onTap,
        child: Container(
          constraints: const BoxConstraints(minHeight: 44),
          padding: const EdgeInsets.symmetric(horizontal: 14),
          decoration: BoxDecoration(
            color: selected ? const Color(0xFF1B1F24) : const Color(0xFFF1F3F5),
            borderRadius: BorderRadius.circular(22),
          ),
          child: Row(
            mainAxisSize: MainAxisSize.min,
            children: [
              if (swatch case final c?)
                Container(
                  width: 14,
                  height: 14,
                  margin: const EdgeInsets.only(right: 8),
                  decoration: BoxDecoration(color: c, shape: BoxShape.circle),
                ),
              Text(label, style: TextStyle(color: ink, fontSize: 14)),
            ],
          ),
        ),
      ),
    );
  }
}
