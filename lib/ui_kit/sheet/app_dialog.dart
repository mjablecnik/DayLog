import 'package:flutter/material.dart';

import '../../l10n/app_localizations.dart';
import '../../theme/app_theme.dart';

/// Shows a dialog over the app with the scrim of the theme. Feature code opens
/// every dialog through this function (or [confirmDestructive]); the dialog
/// widget itself is built by the caller.
Future<T?> showAppDialog<T>(BuildContext context, {required WidgetBuilder builder}) => showDialog<T>(
  context: context,
  barrierColor: context.palette.scrim,
  barrierLabel: AppLocalizations.of(context).common_close,
  builder: builder,
);
