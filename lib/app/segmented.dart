import 'package:material_ui/material_ui.dart';

import 'theme.dart';

/// Переключатель из нескольких вариантов: плашка скользит под выбранный.
class Segmented<T> extends StatelessWidget {
  const Segmented({
    super.key,
    required this.options,
    required this.value,
    required this.onChanged,
    this.accent = false,
    this.height = 48,
  });

  final List<(T, String)> options;
  final T value;
  final void Function(T) onChanged;

  /// Плашка акцентного цвета вместо цвета фона.
  final bool accent;
  final double height;

  @override
  Widget build(BuildContext context) {
    final c = context.colors;
    final index = options.indexWhere((o) => o.$1 == value);
    final duration = motion(context, 280);
    final radius = BorderRadius.circular(height / 2);
    return Container(
      padding: const EdgeInsets.all(4),
      decoration: BoxDecoration(
        color: c.tile,
        borderRadius: BorderRadius.circular(height / 2 + 4),
      ),
      child: SizedBox(
        height: height,
        child: LayoutBuilder(
          builder: (context, constraints) {
            final width = constraints.maxWidth / options.length;
            return Stack(
              children: [
                if (index >= 0)
                  AnimatedPositioned(
                    key: const ValueKey('segmented-thumb'),
                    duration: duration,
                    curve: Curves.easeInOutCubic,
                    left: index * width,
                    top: 0,
                    bottom: 0,
                    width: width,
                    child: DecoratedBox(
                      decoration: BoxDecoration(
                        color: accent ? c.accent : c.bg,
                        borderRadius: radius,
                      ),
                    ),
                  ),
                Row(
                  crossAxisAlignment: CrossAxisAlignment.stretch,
                  children: [
                    for (final (i, (option, label)) in options.indexed)
                      Expanded(
                        child: Semantics(
                          selected: i == index,
                          child: TextButton(
                            onPressed: () => onChanged(option),
                            style: TextButton.styleFrom(
                              padding: EdgeInsets.zero,
                              minimumSize: Size.zero,
                              tapTargetSize: MaterialTapTargetSize.shrinkWrap,
                              shape: RoundedRectangleBorder(borderRadius: radius),
                              splashFactory: NoSplash.splashFactory,
                            ).copyWith(
                              overlayColor: const WidgetStatePropertyAll(Colors.transparent),
                            ),
                            child: AnimatedDefaultTextStyle(
                              duration: duration,
                              curve: Curves.easeInOutCubic,
                              style: TextStyle(
                                fontFamily: 'Onest',
                                fontSize: 14,
                                fontWeight: FontWeight.w500,
                                color: i != index ? c.mute : (accent ? c.onAccent : c.ink),
                              ),
                              child: Text(label, maxLines: 1, overflow: TextOverflow.ellipsis),
                            ),
                          ),
                        ),
                      ),
                  ],
                ),
              ],
            );
          },
        ),
      ),
    );
  }
}
