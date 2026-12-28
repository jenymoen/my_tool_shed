import 'package:flutter/material.dart';
import 'package:my_tool_shed/l10n/app_localizations.dart';
import 'package:my_tool_shed/models/tool.dart';
import 'package:my_tool_shed/utils/date_formatter.dart';

class BorrowRequestDialog extends StatefulWidget {
  final Tool tool;
  final Function(DateTime startDate, DateTime endDate, String notes) onSubmit;

  const BorrowRequestDialog({
    super.key,
    required this.tool,
    required this.onSubmit,
  });

  @override
  State<BorrowRequestDialog> createState() => _BorrowRequestDialogState();
}

class _BorrowRequestDialogState extends State<BorrowRequestDialog> {
  DateTime? _startDate;
  DateTime? _endDate;
  final _notesController = TextEditingController();

  @override
  void dispose() {
    _notesController.dispose();
    super.dispose();
  }

  Future<void> _selectDate(BuildContext context, bool isStartDate) async {
    final now = DateTime.now();
    final today = DateTime(now.year, now.month, now.day);
    final minDate = isStartDate ? today : (_startDate ?? today);
    final currentSelected = isStartDate ? _startDate : _endDate;
    final initialDate =
        (currentSelected != null && !currentSelected.isBefore(minDate))
            ? currentSelected
            : minDate;

    final DateTime? picked = await showDatePicker(
      context: context,
      initialDate: initialDate,
      firstDate: minDate,
      lastDate: today.add(const Duration(days: 365)),
    );

    if (picked != null) {
      setState(() {
        if (isStartDate) {
          _startDate = picked;
          if (_endDate != null && _endDate!.isBefore(_startDate!)) {
            _endDate = null;
          }
        } else {
          _endDate = picked;
        }
      });
    }
  }

  @override
  Widget build(BuildContext context) {
    final l10n = AppLocalizations.of(context)!;

    return Dialog(
      child: SingleChildScrollView(
        padding: const EdgeInsets.all(16),
        child: Column(
          mainAxisSize: MainAxisSize.min,
          crossAxisAlignment: CrossAxisAlignment.start,
          children: [
            Text(
              l10n.requestToBorrowTitle(widget.tool.name),
              style: Theme.of(context).textTheme.titleLarge,
            ),
            const SizedBox(height: 16),
            Row(
              children: [
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.startDate,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      OutlinedButton(
                        onPressed: () => _selectDate(context, true),
                        child: Text(
                          _startDate == null
                              ? l10n.selectDate
                              : DateFormatter.format(_startDate!),
                        ),
                      ),
                    ],
                  ),
                ),
                const SizedBox(width: 16),
                Expanded(
                  child: Column(
                    crossAxisAlignment: CrossAxisAlignment.start,
                    children: [
                      Text(
                        l10n.endDate,
                        style: Theme.of(context).textTheme.titleSmall,
                      ),
                      const SizedBox(height: 4),
                      OutlinedButton(
                        onPressed: _startDate == null
                            ? null
                            : () => _selectDate(context, false),
                        child: Text(
                          _endDate == null
                              ? l10n.selectDate
                              : DateFormatter.format(_endDate!),
                        ),
                      ),
                    ],
                  ),
                ),
              ],
            ),
            const SizedBox(height: 16),
            TextField(
              controller: _notesController,
              decoration: InputDecoration(
                labelText: l10n.notesOptional,
                hintText: l10n.borrowRequestNotesHint,
                border: const OutlineInputBorder(),
              ),
              maxLines: 3,
            ),
            const SizedBox(height: 24),
            Row(
              mainAxisAlignment: MainAxisAlignment.end,
              children: [
                TextButton(
                  onPressed: () => Navigator.pop(context),
                  child: Text(l10n.cancel),
                ),
                const SizedBox(width: 8),
                ElevatedButton(
                  onPressed: _startDate == null || _endDate == null
                      ? null
                      : () {
                          widget.onSubmit(
                            _startDate!,
                            _endDate!,
                            _notesController.text,
                          );
                          Navigator.pop(context);
                        },
                  child: Text(l10n.submitRequest),
                ),
              ],
            ),
          ],
        ),
      ),
    );
  }
}
