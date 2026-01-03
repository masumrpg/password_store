import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../../core/theme/app_colors.dart';
import '../../cubit/password_generator_cubit.dart';

class GeneratorPage extends StatelessWidget {
  const GeneratorPage({super.key});

  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => PasswordGeneratorCubit(),
      child: const _GeneratorPageContent(),
    );
  }
}

class _GeneratorPageContent extends StatelessWidget {
  const _GeneratorPageContent();

  String _getStrengthText(PasswordStrength strength) {
    switch (strength) {
      case PasswordStrength.weak:
        return 'LEMAH';
      case PasswordStrength.medium:
        return 'SEDANG';
      case PasswordStrength.strong:
        return 'KUAT';
      case PasswordStrength.veryStrong:
        return 'SANGAT KUAT';
    }
  }

  Color _getStrengthColor(PasswordStrength strength) {
    switch (strength) {
      case PasswordStrength.weak:
        return AppColors.error;
      case PasswordStrength.medium:
        return AppColors.warning;
      case PasswordStrength.strong:
      case PasswordStrength.veryStrong:
        return AppColors.success;
    }
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Generator',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  IconButton(
                    icon: const Icon(Icons.history),
                    color: AppColors.textSecondary,
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 24),
              // Password Display Card
              BlocBuilder<PasswordGeneratorCubit, PasswordGeneratorState>(
                builder: (context, state) {
                  return Container(
                    padding: const EdgeInsets.all(20),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      children: [
                        // Strength Badge
                        Container(
                          padding: const EdgeInsets.symmetric(
                            horizontal: 12,
                            vertical: 6,
                          ),
                          decoration: BoxDecoration(
                            color: _getStrengthColor(state.strength)
                                .withValues(alpha: 0.2),
                            borderRadius: BorderRadius.circular(20),
                          ),
                          child: Row(
                            mainAxisSize: MainAxisSize.min,
                            children: [
                              Icon(
                                Icons.shield,
                                size: 14,
                                color: _getStrengthColor(state.strength),
                              ),
                              const SizedBox(width: 4),
                              Text(
                                _getStrengthText(state.strength),
                                style: TextStyle(
                                  fontSize: 12,
                                  fontWeight: FontWeight.w600,
                                  color: _getStrengthColor(state.strength),
                                ),
                              ),
                            ],
                          ),
                        ),
                        const SizedBox(height: 16),
                        // Password Text
                        Text(
                          state.generatedPassword,
                          style: const TextStyle(
                            fontSize: 22,
                            fontWeight: FontWeight.w600,
                            color: AppColors.textPrimary,
                            letterSpacing: 1,
                          ),
                          textAlign: TextAlign.center,
                        ),
                        const SizedBox(height: 16),
                        // Action Buttons
                        Row(
                          children: [
                            Expanded(
                              child: OutlinedButton.icon(
                                onPressed: () => context
                                    .read<PasswordGeneratorCubit>()
                                    .generatePassword(),
                                icon: const Icon(Icons.refresh, size: 18),
                                label: const Text('Acak'),
                                style: OutlinedButton.styleFrom(
                                  foregroundColor: AppColors.textPrimary,
                                  side: const BorderSide(
                                    color: AppColors.cardBorder,
                                  ),
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                            const SizedBox(width: 12),
                            Expanded(
                              child: ElevatedButton.icon(
                                onPressed: () {
                                  Clipboard.setData(
                                    ClipboardData(
                                      text: state.generatedPassword,
                                    ),
                                  );
                                  ScaffoldMessenger.of(context).showSnackBar(
                                    const SnackBar(
                                      content: Text('Password disalin!'),
                                      duration: Duration(seconds: 1),
                                    ),
                                  );
                                },
                                icon: const Icon(Icons.copy, size: 18),
                                label: const Text('Salin'),
                                style: ElevatedButton.styleFrom(
                                  backgroundColor: AppColors.primary,
                                  foregroundColor: AppColors.white,
                                  padding: const EdgeInsets.symmetric(
                                    vertical: 12,
                                  ),
                                  shape: RoundedRectangleBorder(
                                    borderRadius: BorderRadius.circular(12),
                                  ),
                                ),
                              ),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 24),
              // Customization Section
              const Text(
                'KUSTOMISASI',
                style: TextStyle(
                  fontSize: 12,
                  fontWeight: FontWeight.w500,
                  color: AppColors.textSecondary,
                  letterSpacing: 1.2,
                ),
              ),
              const SizedBox(height: 12),
              // Length Slider
              BlocBuilder<PasswordGeneratorCubit, PasswordGeneratorState>(
                builder: (context, state) {
                  return Container(
                    padding: const EdgeInsets.all(16),
                    decoration: BoxDecoration(
                      color: AppColors.surface,
                      borderRadius: BorderRadius.circular(16),
                      border: Border.all(color: AppColors.cardBorder),
                    ),
                    child: Column(
                      children: [
                        Row(
                          mainAxisAlignment: MainAxisAlignment.spaceBetween,
                          children: [
                            const Text(
                              'Panjang Karakter',
                              style: TextStyle(
                                fontSize: 16,
                                color: AppColors.textPrimary,
                              ),
                            ),
                            Text(
                              '${state.length}',
                              style: const TextStyle(
                                fontSize: 16,
                                fontWeight: FontWeight.w600,
                                color: AppColors.primary,
                              ),
                            ),
                          ],
                        ),
                        const SizedBox(height: 8),
                        Row(
                          children: [
                            const Text(
                              '6',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                            Expanded(
                              child: Slider(
                                value: state.length.toDouble(),
                                min: 6,
                                max: 32,
                                divisions: 26,
                                activeColor: AppColors.primary,
                                inactiveColor: AppColors.cardBorder,
                                onChanged: (value) => context
                                    .read<PasswordGeneratorCubit>()
                                    .updateLength(value.toInt()),
                              ),
                            ),
                            const Text(
                              '32',
                              style: TextStyle(color: AppColors.textSecondary),
                            ),
                          ],
                        ),
                      ],
                    ),
                  );
                },
              ),
              const SizedBox(height: 12),
              // Toggle Options
              Expanded(
                child: BlocBuilder<PasswordGeneratorCubit, PasswordGeneratorState>(
                  builder: (context, state) {
                    return ListView(
                      children: [
                        _ToggleOption(
                          icon: Icons.text_fields,
                          title: 'Huruf Besar',
                          subtitle: 'A - Z',
                          value: state.includeUppercase,
                          onChanged: () => context
                              .read<PasswordGeneratorCubit>()
                              .toggleUppercase(),
                        ),
                        _ToggleOption(
                          icon: Icons.text_fields,
                          title: 'Huruf Kecil',
                          subtitle: 'a - z',
                          value: state.includeLowercase,
                          onChanged: () => context
                              .read<PasswordGeneratorCubit>()
                              .toggleLowercase(),
                        ),
                        _ToggleOption(
                          icon: Icons.pin,
                          title: 'Angka',
                          subtitle: '0 - 9',
                          value: state.includeNumbers,
                          onChanged: () => context
                              .read<PasswordGeneratorCubit>()
                              .toggleNumbers(),
                        ),
                        _ToggleOption(
                          icon: Icons.alternate_email,
                          title: 'Simbol',
                          subtitle: '! @ # \$ %',
                          value: state.includeSymbols,
                          onChanged: () => context
                              .read<PasswordGeneratorCubit>()
                              .toggleSymbols(),
                        ),
                      ],
                    );
                  },
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }
}

class _ToggleOption extends StatelessWidget {
  final IconData icon;
  final String title;
  final String subtitle;
  final bool value;
  final VoidCallback onChanged;

  const _ToggleOption({
    required this.icon,
    required this.title,
    required this.subtitle,
    required this.value,
    required this.onChanged,
  });

  @override
  Widget build(BuildContext context) {
    return Padding(
      padding: const EdgeInsets.only(bottom: 8),
      child: Container(
        padding: const EdgeInsets.all(16),
        decoration: BoxDecoration(
          color: AppColors.surface,
          borderRadius: BorderRadius.circular(12),
          border: Border.all(color: AppColors.cardBorder),
        ),
        child: Row(
          children: [
            Container(
              width: 40,
              height: 40,
              decoration: BoxDecoration(
                color: AppColors.primary.withValues(alpha: 0.2),
                borderRadius: BorderRadius.circular(8),
              ),
              child: Icon(icon, color: AppColors.primary, size: 20),
            ),
            const SizedBox(width: 12),
            Expanded(
              child: Column(
                crossAxisAlignment: CrossAxisAlignment.start,
                children: [
                  Text(
                    title,
                    style: const TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w500,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  Text(
                    subtitle,
                    style: const TextStyle(
                      fontSize: 12,
                      color: AppColors.textSecondary,
                    ),
                  ),
                ],
              ),
            ),
            Switch(
              value: value,
              onChanged: (_) => onChanged(),
              thumbColor: WidgetStateProperty.all(AppColors.primary),
              trackColor: WidgetStateProperty.resolveWith((states) {
                if (states.contains(WidgetState.selected)) {
                  return AppColors.primary.withValues(alpha: 0.5);
                }
                return AppColors.cardBorder;
              }),
            ),
          ],
        ),
      ),
    );
  }
}
