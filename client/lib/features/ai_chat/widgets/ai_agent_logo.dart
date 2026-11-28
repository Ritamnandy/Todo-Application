import 'package:material_ui/material_ui.dart';

class AiAgentLogo extends StatelessWidget {
  const AiAgentLogo({
    super.key,
    required this.size,
    this.iconSize,
    this.circular = true,
  });

  final double size;
  final double? iconSize;
  final bool circular;

  @override
  Widget build(BuildContext context) {
    final colorScheme = Theme.of(context).colorScheme;

    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: LinearGradient(
          begin: Alignment.topLeft,
          end: Alignment.bottomRight,
          colors: [colorScheme.primary, colorScheme.secondary],
        ),
        borderRadius: circular ? null : BorderRadius.circular(size * 0.3),
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        boxShadow: [
          BoxShadow(
            color: colorScheme.primary.withValues(alpha: 0.24),
            blurRadius: size * 0.45,
            offset: Offset(0, size * 0.15),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.auto_awesome_outlined,
        color: colorScheme.onPrimary,
        size: iconSize ?? size * 0.52,
      ),
    );
  }
}
