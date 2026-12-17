import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/db/database.dart';
import 'labels.dart';
import 'theme.dart';
import 'widgets.dart';

/// Имя встроенного упражнения → файлы `assets/exercises/<slug>_{1,2}.webp`.
const exerciseArt = <String, String>{
  'Тяга верхнего блока': 'lat_pulldown',
  'Тяга горизонтального блока': 'seated_row',
  'Тяга гантели в наклоне': 'dumbbell_row',
  'Шраги с гантелями': 'dumbbell_shrug',
  'Пуловер с гантелью': 'dumbbell_pullover',
  'Тяга штанги в наклоне': 'barbell_row',
  'Становая тяга': 'deadlift',
  'Подтягивания': 'pull_up',
  'Гиперэкстензия': 'hyperextension',
  'Австралийские подтягивания': 'inverted_row',
  'Жим в тренажёре сидя': 'machine_chest_press',
  'Бабочка (пек-дек)': 'butterfly',
  'Кроссовер': 'cable_crossover',
  'Жим гантелей лёжа': 'dumbbell_bench_press',
  'Жим гантелей на наклонной': 'incline_dumbbell_press',
  'Разводка гантелей': 'dumbbell_fly',
  'Жим штанги лёжа': 'bench_press',
  'Жим штанги на наклонной': 'incline_bench_press',
  'Отжимания': 'push_up',
  'Отжимания на брусьях': 'dip',
  'Жим ногами': 'leg_press',
  'Разгибание ног': 'leg_extension',
  'Сгибание ног лёжа': 'leg_curl',
  'Гакк-присед': 'hack_squat',
  'Выпады с гантелями': 'dumbbell_lunge',
  'Румынская тяга с гантелями': 'romanian_deadlift',
  'Гоблет-присед': 'goblet_squat',
  'Присед со штангой': 'squat',
  'Подъём на носки': 'calf_raise',
  'Разгибание рук на блоке': 'triceps_pushdown',
  'Сгибание рук на блоке': 'cable_curl',
  'Скамья Скотта в тренажёре': 'machine_preacher_curl',
  'Сгибание рук с гантелями': 'dumbbell_curl',
  'Молотки': 'hammer_curl',
  'Французский жим с гантелью': 'french_press',
  'Подъём штанги на бицепс': 'barbell_curl',
  'Обратные отжимания от скамьи': 'bench_dip',
  'Узкие отжимания': 'close_push_up',
  'Жим в тренажёре на плечи': 'machine_shoulder_press',
  'Жим гантелей сидя': 'dumbbell_shoulder_press',
  'Махи гантелями в стороны': 'lateral_raise',
  'Армейский жим': 'military_press',
  'Скручивания в тренажёре': 'cable_crunch',
  'Скручивания': 'crunch',
  'Рычажная тяга (Хаммер)': 'lever_row',
  'Приседания': 'bodyweight_squat',
  'Болгарские выпады': 'bulgarian_split_squat',
  'Обратная бабочка': 'reverse_pec_deck',
  'Подъём ног в висе': 'hanging_leg_raise',
  'Планка': 'plank',
};

/// Рисунки из одного кадра: в упражнении нет движения.
const singleFrameArt = {'plank'};

int framesOf(String slug) => singleFrameArt.contains(slug) ? 1 : 2;

String? artOf(Exercise e) => e.isCustom ? null : exerciseArt[e.name];

String artAsset(String slug, int frame) => 'assets/exercises/${slug}_$frame.webp';

/// Картинка упражнения для списков; по нажатию открывает технику.
/// Если рисунка нет, показывает иконку оборудования.
class ExerciseTile extends StatelessWidget {
  const ExerciseTile(this.exercise, {super.key});

  final Exercise exercise;

  @override
  Widget build(BuildContext context) {
    final slug = artOf(exercise);
    if (slug == null) return IconTile(exercise.equipment.icon);
    final c = context.colors;
    final radius = BorderRadius.circular(14);
    return Semantics(
      container: true,
      button: true,
      label: 'Как делать: ${exercise.name}',
      child: Material(
        color: c.tile,
        borderRadius: radius,
        clipBehavior: Clip.antiAlias,
        child: InkWell(
          onTap: () {
            FocusManager.instance.primaryFocus?.unfocus();
            showModalBottomSheet<void>(
              context: context,
              isScrollControlled: true,
              backgroundColor: c.sheet,
              builder: (_) => _ArtSheet(name: exercise.name, slug: slug),
            );
          },
          child: SizedBox.square(
            dimension: 52,
            child: Padding(
              padding: const EdgeInsets.all(2),
              child: Image.asset(
                artAsset(slug, framesOf(slug)),
                color: c.ink,
                colorBlendMode: BlendMode.srcIn,
                cacheWidth: (48 * MediaQuery.devicePixelRatioOf(context)).round(),
                filterQuality: FilterQuality.medium,
                excludeFromSemantics: true,
              ),
            ),
          ),
        ),
      ),
    );
  }
}

/// Две фазы движения, сменяют друг друга.
class _ArtSheet extends StatefulWidget {
  const _ArtSheet({required this.name, required this.slug});

  final String name, slug;

  @override
  State<_ArtSheet> createState() => _ArtSheetState();
}

class _ArtSheetState extends State<_ArtSheet> {
  int _frame = 1;
  Timer? _timer;

  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    _timer?.cancel();
    // С отключёнными анимациями фазы переключаются только по нажатию.
    if (framesOf(widget.slug) > 1 && !MediaQuery.disableAnimationsOf(context)) {
      _timer = Timer.periodic(const Duration(milliseconds: 1200), (_) => _flip());
    }
  }

  void _flip() => setState(() => _frame = _frame % framesOf(widget.slug) + 1);

  @override
  void dispose() {
    _timer?.cancel();
    super.dispose();
  }

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    return SafeArea(
      child: Padding(
        padding: const EdgeInsets.fromLTRB(28, 24, 28, 20),
        child: SingleChildScrollView(
          child: Column(
            mainAxisSize: MainAxisSize.min,
            crossAxisAlignment: CrossAxisAlignment.stretch,
            children: [
              Text(widget.name, style: const TextStyle(fontSize: 20, fontWeight: FontWeight.w600)),
              const SizedBox(height: 16),
              GestureDetector(
                onTap: _flip,
                child: Container(
                  decoration: BoxDecoration(color: c.tile, borderRadius: BorderRadius.circular(24)),
                  padding: const EdgeInsets.all(12),
                  child: AspectRatio(
                    aspectRatio: 1,
                    child: Stack(
                      fit: StackFit.expand,
                      children: [
                        for (var frame = 1; frame <= framesOf(widget.slug); frame++)
                          AnimatedOpacity(
                            opacity: frame == _frame ? 1 : 0,
                            duration: motion(context, 320),
                            curve: Curves.easeInOut,
                            child: Image.asset(
                              artAsset(widget.slug, frame),
                              color: c.ink,
                              colorBlendMode: BlendMode.srcIn,
                              filterQuality: FilterQuality.medium,
                            ),
                          ),
                      ],
                    ),
                  ),
                ),
              ),
              const SizedBox(height: 16),
              PillButton(label: 'Закрыть', accent: false, onPressed: () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ),
    );
  }
}
