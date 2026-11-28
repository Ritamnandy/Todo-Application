import 'package:client/app/theme/app_colors.dart';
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
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        gradient: AppColors.aiAgentGradient,
        borderRadius: circular ? null : BorderRadius.circular(size * 0.3),
        shape: circular ? BoxShape.circle : BoxShape.rectangle,
        boxShadow: [
          BoxShadow(
            color: AppColors.aiAgentGreen.withValues(alpha: 0.24),
            blurRadius: size * 0.45,
            offset: Offset(0, size * 0.15),
          ),
        ],
      ),
      alignment: Alignment.center,
      child: Icon(
        Icons.spa_rounded,
        color: Colors.white,
        size: iconSize ?? size * 0.52,
      ),
    );
  }
}
