import 'package:flutter/widgets.dart';
import 'package:flutter_svg/flutter_svg.dart';

/// Reusable vector mark for Kyro (`assets/images/kyro_logo.svg`).
class KyroLogo extends StatelessWidget {
  const KyroLogo({
    super.key,
    this.size = 24,
    this.semanticLabel = 'Kyro',
  });

  final double size;
  final String semanticLabel;

  @override
  Widget build(BuildContext context) {
    return SvgPicture.asset(
      'assets/images/kyro_logo.svg',
      width: size,
      height: size,
      semanticsLabel: semanticLabel,
    );
  }
}
