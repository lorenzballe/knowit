/// The one way a time of day is chosen in Astute: the shared sheet with the
/// phone's own wheel on it, set in the page's ink, instead of the Android
/// dial Flutter raises by default.
library;

import 'package:flutter/cupertino.dart';
import 'package:flutter/material.dart';
import 'package:flutter/services.dart';

import '../l10n/l10n.dart';
import '../theme.dart';
import 'astute_sheet.dart';
import 'sheet_actions.dart';

/// Raises the time sheet at [initialTime]. Resolves to the chosen time, or
/// null when the reader leaves without setting one: the same answer
/// showTimePicker gave its callers.
Future<TimeOfDay?> showAstuteTimePicker({
  required BuildContext context,
  required TimeOfDay initialTime,
  String? title,
}) {
  HapticFeedback.selectionClick();
  return showAstuteSheet<TimeOfDay>(
    context,
    builder: dressed(
      'sheet time',
      (_) => TimeSheet(initialTime: initialTime, title: title),
    ),
  );
}

class TimeSheet extends StatefulWidget {
  const TimeSheet({super.key, required this.initialTime, this.title});

  final TimeOfDay initialTime;
  final String? title;

  @override
  State<TimeSheet> createState() => _TimeSheetState();
}

class _TimeSheetState extends State<TimeSheet> {
  late TimeOfDay _at = widget.initialTime;

  void _changed(DateTime d) {
    final TimeOfDay t = TimeOfDay(hour: d.hour, minute: d.minute);
    if (t == _at) return;
    HapticFeedback.selectionClick();
    _at = t;
  }

  @override
  Widget build(BuildContext context) {
    final l = context.l10n;
    final Palette p = context.p;
    final DateTime now = DateTime.now();
    final bool h24 = MediaQuery.alwaysUse24HourFormatOf(context);
    return AstuteSheet(
      child: SingleChildScrollView(
        padding: margins(context, const EdgeInsets.fromLTRB(24, 18, 24, 16)),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.stretch,
          children: [
            Text(
              widget.title ?? l.dailyNudge,
              textAlign: TextAlign.center,
              style: AppText.display(size: 24, height: 1.15, color: p.ink),
            ),
            const Gap(8),
            SizedBox(
              height: 200,
              child: CupertinoTheme(
                data: CupertinoThemeData(
                  brightness: p.isDark ? Brightness.dark : Brightness.light,
                  primaryColor: p.ink,
                  textTheme: CupertinoTextThemeData(
                    dateTimePickerTextStyle: AppText.body(
                      size: 22,
                      weight: FontWeight.w500,
                      color: p.ink,
                    ),
                  ),
                ),
                child: CupertinoDatePicker(
                  key: const ValueKey('time-sheet-wheel'),
                  mode: CupertinoDatePickerMode.time,
                  use24hFormat: h24,
                  backgroundColor: Colors.transparent,
                  initialDateTime: DateTime(
                    now.year,
                    now.month,
                    now.day,
                    widget.initialTime.hour,
                    widget.initialTime.minute,
                  ),
                  onDateTimeChanged: _changed,
                ),
              ),
            ),
            const Gap(14),
            SheetPrimary(
              key: const ValueKey('time-sheet-set'),
              label: l.skillsDone,
              onTap: () {
                HapticFeedback.lightImpact();
                Navigator.of(context).pop(_at);
              },
            ),
            const Gap(4),
            SheetSecondary(
              key: const ValueKey('time-sheet-cancel'),
              label: l.cancel,
              onTap: () => Navigator.of(context).pop(),
            ),
          ],
        ),
      ),
    );
  }
}
