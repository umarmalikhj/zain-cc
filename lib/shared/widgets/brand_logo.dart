import 'package:material_ui/material_ui.dart';

/// The official logo. Only its height is set, so its proportions are kept.
class BrandLogo extends StatelessWidget {
  const BrandLogo({this.height = 32, super.key});

  /// The original with its empty margins removed, and nothing else changed.
  static const asset = 'assets/brand/zain_logo.png';

  final double height;

  @override
  Widget build(BuildContext context) {
    return Image.asset(
      asset,
      height: height,
      filterQuality: FilterQuality.medium,
      semanticLabel: 'Zain Electricals',
    );
  }
}
