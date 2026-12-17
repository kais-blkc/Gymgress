import '../l10n/l10n.dart';
import 'dart:async';

import 'package:material_ui/material_ui.dart';

import '../data/db/database.dart';
import 'labels.dart';
import 'theme.dart';
import 'widgets.dart';

/// Рисунки из одного кадра: в упражнении нет движения.
const singleFrameArt = {'plank'};

int framesOf(String slug) => singleFrameArt.contains(slug) ? 1 : 2;

String? artOf(Exercise e) => e.isCustom ? null : e.key;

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
      label: context.l10n.howTo(exercise.title(context.l10n)),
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
              builder: (_) => _ArtSheet(name: exercise.title(context.l10n), slug: slug),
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
              PillButton(label: context.l10n.close, accent: false, onPressed: () => Navigator.of(context).pop()),
            ],
          ),
        ),
      ),
    );
  }
}
