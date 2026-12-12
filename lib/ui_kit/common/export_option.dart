import 'package:flutter/widgets.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';

/// One extra way to export data, offered by a Module in the export menu of the
/// Settings page next to the complete backup.
class ExportOption {
  const ExportOption({required this.label, required this.icon, required this.run});

  /// Menu text; resolved at build time so it follows the language.
  final String Function(BuildContext context) label;

  /// An `IconAsset` name.
  final String icon;

  /// Runs the export. [origin] anchors the share sheet on iPad. The [context]
  /// may be unmounted after an await; check `context.mounted` before using it.
  final Future<void> Function(BuildContext context, WidgetRef ref, Rect? origin) run;
}
