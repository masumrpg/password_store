import 'package:flutter/material.dart';
import '../../../../core/theme/app_colors.dart';
import '../../domain/entities/passwords_entity.dart';

/// Card widget for displaying a password account item.
class PasswordCard extends StatelessWidget {
  final PasswordEntity password;
  final VoidCallback? onTap;

  const PasswordCard({
    super.key,
    required this.password,
    this.onTap,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: InkWell(
        onTap: onTap,
        borderRadius: BorderRadius.circular(12),
        child: Container(
          padding: const EdgeInsets.all(16),
          decoration: BoxDecoration(
            color: AppColors.surface,
            borderRadius: BorderRadius.circular(12),
            border: Border.all(color: AppColors.cardBorder, width: 1),
          ),
          child: Row(
            children: [
              // Icon
              Container(
                width: 48,
                height: 48,
                decoration: BoxDecoration(
                  color: _getIconBackgroundColor(),
                  borderRadius: BorderRadius.circular(12),
                ),
                child: Icon(
                  _getIconData(),
                  color: AppColors.white,
                  size: 24,
                ),
              ),
              const SizedBox(width: 16),
              // Title and Username
              Expanded(
                child: Column(
                  crossAxisAlignment: CrossAxisAlignment.start,
                  children: [
                    Text(
                      password.title,
                      style: const TextStyle(
                        fontSize: 16,
                        fontWeight: FontWeight.w600,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    const SizedBox(height: 4),
                    Text(
                      password.username,
                      style: const TextStyle(
                        fontSize: 14,
                        color: AppColors.textSecondary,
                      ),
                    ),
                  ],
                ),
              ),
              // Arrow
              const Icon(
                Icons.chevron_right,
                color: AppColors.textSecondary,
              ),
            ],
          ),
        ),
      ),
    );
  }

  IconData _getIconData() {
    final iconName = password.iconName?.toLowerCase() ?? '';
    final title = password.title.toLowerCase();

    if (iconName.contains('google') || title.contains('google')) {
      return Icons.mail_outline;
    } else if (iconName.contains('twitter') || title.contains('twitter')) {
      return Icons.alternate_email;
    } else if (iconName.contains('facebook') || title.contains('facebook')) {
      return Icons.people_outline;
    } else if (iconName.contains('netflix') || title.contains('netflix')) {
      return Icons.play_circle_outline;
    } else if (iconName.contains('amazon') || title.contains('amazon')) {
      return Icons.shopping_cart_outlined;
    } else if (iconName.contains('github') || title.contains('github')) {
      return Icons.code;
    } else {
      return Icons.lock_outline;
    }
  }

  Color _getIconBackgroundColor() {
    final iconName = password.iconName?.toLowerCase() ?? '';
    final title = password.title.toLowerCase();

    if (iconName.contains('google') || title.contains('google')) {
      return const Color(0xFFEF4444); // Red
    } else if (iconName.contains('twitter') || title.contains('twitter')) {
      return const Color(0xFF8B5CF6); // Purple
    } else if (iconName.contains('facebook') || title.contains('facebook')) {
      return const Color(0xFF3B82F6); // Blue
    } else if (iconName.contains('netflix') || title.contains('netflix')) {
      return const Color(0xFFEF4444); // Red
    } else if (iconName.contains('amazon') || title.contains('amazon')) {
      return const Color(0xFFF59E0B); // Orange
    } else if (iconName.contains('github') || title.contains('github')) {
      return const Color(0xFF64748B); // Gray
    } else {
      return AppColors.primary;
    }
  }
}
