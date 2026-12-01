import 'package:material_ui/material_ui.dart';

import '../theme/app_theme.dart';

/// Simple circular badge with a chili-style icon used as the app's logo.
class AppLogo extends StatelessWidget {
  const AppLogo({super.key, this.size = 36});

  final double size;

  @override
  Widget build(BuildContext context) {
    return Container(
      width: size,
      height: size,
      decoration: BoxDecoration(
        shape: BoxShape.circle,
        color: AppColors.chiliRed,
        border: Border.all(color: AppColors.kraft, width: size * 0.06),
      ),
      child: Icon(
        Icons.local_fire_department,
        color: Colors.white,
        size: size * 0.6,
      ),
    );
  }
}
