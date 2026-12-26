import 'package:flutter/material.dart';

import 'catalog.dart';
import 'l10n.dart';
import 'theme.dart';
import 'training_log.dart';

Future<void> showRecordEditor(
  BuildContext context,
  Exercise exercise,
  TrainingLog log, {
  TrainingSet? set,
}) =>
    showModalBottomSheet<void>(
      context: context,
      isScrollControlled: true,
      useSafeArea: true,
      showDragHandle: true,
      builder: (context) =>
          _RecordEditor(exercise: exercise, log: log, set: set),
    );

class _RecordEditor extends StatefulWidget {
  const _RecordEditor({
    required this.exercise,
    required this.log,
    required this.set,
  });

  final Exercise exercise;
  final TrainingLog log;
  final TrainingSet? set;

  @override
  State<_RecordEditor> createState() => _RecordEditorState();
}

class _RecordEditorState extends State<_RecordEditor> {
  final _form = GlobalKey<FormState>();
  late final _total = _controller(widget.set?.values.total);
  late final _left = _controller(widget.set?.values.left);
  late final _right = _controller(widget.set?.values.right);
  bool _busy = false;
  String? _error;

  TextEditingController _controller(int? value) =>
      TextEditingController(text: value?.toString() ?? '');

  @override
  void dispose() {
    _total.dispose();
    _left.dispose();
    _right.dispose();
    super.dispose();
  }

  int? _read(TextEditingController controller) =>
      int.tryParse(controller.text.trim(), radix: 10);

  Future<void> _save() async {
    if (_busy || !_form.currentState!.validate()) return;
    final values = widget.exercise.perSide
        ? SetValues.sides(left: _read(_left), right: _read(_right))
        : SetValues.single(_read(_total)!);
    await _write(() {
      if (widget.set case final set?) return widget.log.edit(set, values);
      return widget.log.add(widget.exercise, values);
    });
  }

  Future<void> _confirmRemove() async {
    final l = L.of(context);
    final confirmed = await showDialog<bool>(
      context: context,
      builder: (context) => AlertDialog(
        title: Text(l.deleteConfirm),
        actions: [
          TextButton(
            onPressed: () => Navigator.of(context).pop(false),
            child: Text(l.cancel),
          ),
          TextButton(
            onPressed: () => Navigator.of(context).pop(true),
            child: Text(l.delete),
          ),
        ],
      ),
    );
    if (confirmed == true && mounted && !_busy) {
      await _write(() => widget.log.remove(widget.set!));
    }
  }

  Future<void> _write(Future<void> Function() action) async {
    setState(() {
      _busy = true;
      _error = null;
    });
    try {
      await action();
      if (mounted && ModalRoute.of(context)?.isCurrent == true) {
        Navigator.of(context).pop();
      }
    } catch (_) {
      if (mounted) {
        setState(() {
          _busy = false;
          _error = L.of(context).editorSaveError;
        });
      }
    }
  }

  @override
  Widget build(BuildContext context) {
    final l = L.of(context);
    final exercise = widget.exercise;
    final editing = widget.set != null;
    return PopScope(
      canPop: !_busy,
      child: Padding(
        padding:
            EdgeInsets.only(bottom: MediaQuery.viewInsetsOf(context).bottom),
        child: SafeArea(
          top: false,
          child: SingleChildScrollView(
            padding: const EdgeInsets.fromLTRB(24, 0, 24, 24),
            child: Form(
              key: _form,
              child: Column(
                mainAxisSize: MainAxisSize.min,
                crossAxisAlignment: CrossAxisAlignment.stretch,
                children: [
                  Text(
                    editing ? l.editRecord : l.recordOneSet,
                    style: Theme.of(context).textTheme.titleLarge,
                  ),
                  const SizedBox(height: 3),
                  Text(exercise.localizedName(l),
                      style: const TextStyle(color: muted)),
                  const SizedBox(height: 16),
                  if (exercise.perSide) ...[
                    _numberField(
                      controller: _left,
                      label: l.left,
                      unit: l.unit(exercise.measure),
                      autofocus: !editing,
                      next: true,
                    ),
                    const SizedBox(height: 10),
                    _numberField(
                      controller: _right,
                      label: l.right,
                      unit: l.unit(exercise.measure),
                      optional: true,
                    ),
                    const SizedBox(height: 6),
                    Text(
                      l.onlyOneSide,
                      style: const TextStyle(color: muted, fontSize: 12),
                    ),
                  ] else
                    _numberField(
                      controller: _total,
                      label: l.measureFieldLabel(exercise.measure),
                      unit: l.unit(exercise.measure),
                      autofocus: !editing,
                    ),
                  if (_error case final error?) ...[
                    const SizedBox(height: 8),
                    Text(
                      error,
                      style:
                          TextStyle(color: Theme.of(context).colorScheme.error),
                    ),
                  ],
                  const SizedBox(height: 16),
                  FilledButton(
                    onPressed: _busy ? null : _save,
                    child: Text(_busy ? l.saving : l.save),
                  ),
                  if (editing)
                    TextButton(
                      onPressed: _busy ? null : _confirmRemove,
                      child: Text(l.deleteSet),
                    ),
                ],
              ),
            ),
          ),
        ),
      ),
    );
  }

  Widget _numberField({
    required TextEditingController controller,
    required String label,
    required String unit,
    bool autofocus = false,
    bool next = false,
    bool optional = false,
  }) =>
      TextFormField(
        controller: controller,
        autofocus: autofocus,
        enabled: !_busy,
        keyboardType: TextInputType.number,
        textInputAction: next ? TextInputAction.next : TextInputAction.done,
        maxLength: 9,
        onFieldSubmitted: next ? null : (_) => _save(),
        validator: (text) {
          final l = L.of(context);
          final input = text?.trim() ?? '';
          if (input.isEmpty) {
            if (optional || next && _right.text.trim().isNotEmpty) return null;
            return next ? l.enterAtLeastOneSide : l.enterLabel(label);
          }
          final value = int.tryParse(input, radix: 10);
          if (value == null || value <= 0) return l.positiveInteger;
          return null;
        },
        decoration: InputDecoration(
            labelText: label, suffixText: unit, counterText: ''),
      );
}
