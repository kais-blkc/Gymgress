import 'package:material_ui/material_ui.dart';

import '../../app/theme.dart';
import '../../app/widgets.dart';

/// Временная заглушка: заменяется настоящим экраном на своём этапе.
class PlaceholderScreen extends StatelessWidget {
  const PlaceholderScreen({super.key, required this.title, required this.stage});

  final String title;
  final int stage;

  @override
  Widget build(BuildContext context) {
    return PageScaffold(
      title: title,
      child: Text(
        'Экран появится на шаге $stage',
        style: TextStyle(fontSize: 15, color: context.colors.mute),
      ),
    );
  }
}
