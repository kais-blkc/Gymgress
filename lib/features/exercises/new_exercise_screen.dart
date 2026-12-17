import '../../l10n/l10n.dart';
import 'package:flutter_riverpod/flutter_riverpod.dart';
import 'package:go_router/go_router.dart';
import 'package:material_ui/material_ui.dart';

import '../../app/labels.dart';
import '../../app/theme.dart';
import '../../app/widgets.dart';
import '../../data/db/database.dart';
import '../../data/providers.dart';

/// Возвращает через pop id созданного упражнения.
class NewExerciseScreen extends ConsumerStatefulWidget {
  const NewExerciseScreen({super.key});

  @override
  ConsumerState<NewExerciseScreen> createState() => _NewExerciseScreenState();
}

class _NewExerciseScreenState extends ConsumerState<NewExerciseScreen> {
  final _name = TextEditingController();
  var _group = MuscleGroup.back;
  var _equipment = Equipment.machine;
  var _tracking = TrackingType.weightReps;
  bool _saving = false;

  @override
  void dispose() {
    _name.dispose();
    super.dispose();
  }

  Future<void> _save() async {
    if (_saving) return;
    setState(() => _saving = true);
    final id = await ref.read(repositoryProvider)
        .createExercise(_name.text, _group, _equipment, _tracking);
    if (mounted) context.pop(id);
  }

  Widget _section<T>(String title, List<T> values, T current, String Function(T) label, void Function(T) pick) {
    return Padding(
      padding: const EdgeInsets.only(top: 18),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          Text(title, style: TextStyle(fontSize: 13, color: context.colors.mute)),
          const SizedBox(height: 6),
          Wrap(
            spacing: 6,
            children: [
              for (final v in values)
                SelectChip(label: label(v), selected: v == current, onTap: () => setState(() => pick(v))),
            ],
          ),
        ],
      ),
    );
  }

  @override
  Widget build(BuildContext context) {
    final valid = _name.text.trim().isNotEmpty;
    return PageScaffold(
      title: context.l10n.customExercise,
      child: Column(
        children: [
          Expanded(
            child: ListView(
              padding: const EdgeInsets.only(top: 6),
              children: [
                TextField(
                  controller: _name,
                  maxLength: 120,
                  textCapitalization: TextCapitalization.sentences,
                  onChanged: (_) => setState(() {}),
                  decoration: InputDecoration(
                    labelText: context.l10n.fieldName,
                    hintText: context.l10n.fieldNameHint,
                    counterText: '',
                    border: OutlineInputBorder(borderRadius: BorderRadius.circular(16)),
                  ),
                ),
                _section(context.l10n.muscleGroup, MuscleGroup.values, _group, (v) => v.label(context.l10n), (v) => _group = v),
                _section(context.l10n.equipment, Equipment.values, _equipment, (v) => v.label(context.l10n), (v) => _equipment = v),
                _section(context.l10n.whatToLog, TrackingType.values, _tracking, (v) => v.label(context.l10n), (v) => _tracking = v),
              ],
            ),
          ),
          Padding(
            padding: const EdgeInsets.symmetric(vertical: 16),
            child: PillButton(
              label: context.l10n.saveExercise,
              icon: Icons.check,
              onPressed: valid && !_saving ? _save : null,
            ),
          ),
        ],
      ),
    );
  }
}
