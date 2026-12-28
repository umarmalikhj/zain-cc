import 'package:material_ui/material_ui.dart';

/// Stands in for a screen that a later milestone will build.
class PlaceholderPage extends StatelessWidget {
  const PlaceholderPage({
    required Widget this.title,
    required this.message,
    super.key,
  }) : titleText = null;

  const PlaceholderPage.named(
    String this.titleText, {
    required this.message,
    super.key,
  }) : title = null;

  final Widget? title;
  final String? titleText;
  final String message;

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      appBar: AppBar(title: title ?? Text(titleText!)),
      body: Center(
        child: Padding(
          padding: const EdgeInsets.all(24),
          child: Text(message, textAlign: TextAlign.center),
        ),
      ),
    );
  }
}
