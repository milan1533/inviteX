import 'package:flutter/material.dart';

import '../../core/theme/app_colors.dart';
import '../neumorphic/neumorphic_input.dart';

class InviteXSearchBar extends StatelessWidget {
  const InviteXSearchBar({
    super.key,
    required this.onChanged,
    this.hintText = 'Search',
  });

  final ValueChanged<String> onChanged;
  final String hintText;

  @override
  Widget build(BuildContext context) {
    return NeumorphicInput(
      hintText: hintText,
      onChanged: onChanged,
      prefixIcon: const Icon(
        Icons.search_rounded,
        color: AppColors.textSecondary,
        size: 22,
      ),
    );
  }
}
