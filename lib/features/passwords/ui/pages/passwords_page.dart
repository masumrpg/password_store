import 'package:flutter/material.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import '../../../../core/di/service_locator.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../routes/route_names.dart';
import '../../cubit/passwords_list_cubit.dart';
import '../widgets/password_card.dart';

class PasswordsPage extends StatefulWidget {
  const PasswordsPage({super.key});

  @override
  State<PasswordsPage> createState() => _PasswordsPageState();
}

class _PasswordsPageState extends State<PasswordsPage> {
  @override
  Widget build(BuildContext context) {
    return BlocProvider(
      create: (context) => sl<PasswordsListCubit>()..loadPasswords(),
      child: const _PasswordsPageContent(),
    );
  }
}

class _PasswordsPageContent extends StatefulWidget {
  const _PasswordsPageContent();

  @override
  State<_PasswordsPageContent> createState() => _PasswordsPageContentState();
}

class _PasswordsPageContentState extends State<_PasswordsPageContent> {
  @override
  void didChangeDependencies() {
    super.didChangeDependencies();
    // Reload passwords when page becomes visible again
    WidgetsBinding.instance.addPostFrameCallback((_) {
      if (mounted) {
        context.read<PasswordsListCubit>().loadPasswords();
      }
    });
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      body: SafeArea(
        child: Padding(
          padding: const EdgeInsets.symmetric(horizontal: 16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              const SizedBox(height: 16),
              // Header
              Row(
                mainAxisAlignment: MainAxisAlignment.spaceBetween,
                children: [
                  const Text(
                    'Sandi',
                    style: TextStyle(
                      fontSize: 32,
                      fontWeight: FontWeight.bold,
                      color: AppColors.textPrimary,
                    ),
                  ),
                  BlocBuilder<PasswordsListCubit, PasswordsListState>(
                    builder: (context, state) {
                      final count = state is PasswordsListLoaded
                          ? state.passwords.length
                          : 0;
                      return Text(
                        '$count Akun',
                        style: const TextStyle(
                          fontSize: 16,
                          color: AppColors.primary,
                          fontWeight: FontWeight.w500,
                        ),
                      );
                    },
                  ),
                ],
              ),
              const SizedBox(height: 8),
              Row(
                mainAxisAlignment: MainAxisAlignment.end,
                children: [
                  IconButton(
                    icon: const Icon(Icons.settings_outlined),
                    color: AppColors.textSecondary,
                    onPressed: () {},
                  ),
                ],
              ),
              const SizedBox(height: 8),
              // Search Bar
              TextField(
                onChanged: (value) {
                  context.read<PasswordsListCubit>().search(value);
                },
                decoration: InputDecoration(
                  hintText: 'Cari akun...',
                  prefixIcon: const Icon(
                    Icons.search,
                    color: AppColors.textSecondary,
                  ),
                  filled: true,
                  fillColor: AppColors.surface,
                  border: OutlineInputBorder(
                    borderRadius: BorderRadius.circular(12),
                    borderSide: BorderSide.none,
                  ),
                  contentPadding: const EdgeInsets.symmetric(
                    horizontal: 16,
                    vertical: 12,
                  ),
                ),
                style: const TextStyle(color: AppColors.textPrimary),
              ),
              const SizedBox(height: 24),
              // Main Content
              Expanded(
                child: BlocBuilder<PasswordsListCubit, PasswordsListState>(
                  builder: (context, state) {
                    if (state is PasswordsListLoading) {
                      return const Center(
                        child: CircularProgressIndicator(
                          color: AppColors.primary,
                        ),
                      );
                    }

                    if (state is PasswordsListError) {
                      return Center(
                        child: Text(
                          state.message,
                          style: const TextStyle(color: AppColors.error),
                        ),
                      );
                    }

                    if (state is PasswordsListLoaded) {
                      if (state.passwords.isEmpty) {
                        return const _EmptyState();
                      }

                      return ListView(
                        children: [
                          // Frequently Used Section
                          if (state.frequentlyUsed.isNotEmpty &&
                              state.searchQuery.isEmpty) ...[
                            const _SectionHeader(title: 'SERING DIGUNAKAN'),
                            const SizedBox(height: 8),
                            ...state.frequentlyUsed.map(
                              (password) => PasswordCard(
                                password: password,
                                onTap: () => _onPasswordTap(context, password),
                              ),
                            ),
                            const SizedBox(height: 24),
                          ],
                          // Recent/Filtered Section
                          _SectionHeader(
                            title: state.searchQuery.isEmpty
                                ? 'TERBARU'
                                : 'HASIL PENCARIAN',
                          ),
                          const SizedBox(height: 8),
                          ...(state.searchQuery.isEmpty
                                  ? state.recent
                                  : state.filtered)
                              .map(
                            (password) => PasswordCard(
                              password: password,
                              onTap: () => _onPasswordTap(context, password),
                            ),
                          ),
                          const SizedBox(height: 16),
                          // Footer
                          const Center(
                            child: Row(
                              mainAxisAlignment: MainAxisAlignment.center,
                              children: [
                                Icon(
                                  Icons.lock_outline,
                                  size: 14,
                                  color: AppColors.textSecondary,
                                ),
                                SizedBox(width: 4),
                                Text(
                                  'Tersimpan secara lokal & terenkripsi',
                                  style: TextStyle(
                                    fontSize: 12,
                                    color: AppColors.textSecondary,
                                  ),
                                ),
                              ],
                            ),
                          ),
                          const SizedBox(height: 16),
                        ],
                      );
                    }

                    return const SizedBox.shrink();
                  },
                ),
              ),
            ],
          ),
        ),
      ),
      floatingActionButton: FloatingActionButton(
        onPressed: () {
          context.push(RouteNames.addPassword);
        },
        backgroundColor: AppColors.primary,
        child: const Icon(Icons.add, color: AppColors.white),
      ),
    );
  }

  void _onPasswordTap(BuildContext context, dynamic password) {
    context.read<PasswordsListCubit>().incrementUsage(password.id);
    context.push(
      RouteNames.passwordDetail.replaceAll(':id', password.id),
      extra: password,
    );
  }
}

class _SectionHeader extends StatelessWidget {
  final String title;

  const _SectionHeader({required this.title});

  @override
  Widget build(BuildContext context) {
    return Text(
      title,
      style: const TextStyle(
        fontSize: 12,
        fontWeight: FontWeight.w500,
        color: AppColors.textSecondary,
        letterSpacing: 1.2,
      ),
    );
  }
}

class _EmptyState extends StatelessWidget {
  const _EmptyState();

  @override
  Widget build(BuildContext context) {
    return Center(
      child: Column(
        mainAxisAlignment: MainAxisAlignment.center,
        children: [
          Icon(
            Icons.lock_outline,
            size: 64,
            color: AppColors.textSecondary.withValues(alpha: 0.5),
          ),
          const SizedBox(height: 16),
          const Text(
            'Belum ada password tersimpan',
            style: TextStyle(
              fontSize: 16,
              color: AppColors.textSecondary,
            ),
          ),
          const SizedBox(height: 8),
          const Text(
            'Tap + untuk menambahkan password baru',
            style: TextStyle(
              fontSize: 14,
              color: AppColors.textDisabled,
            ),
          ),
        ],
      ),
    );
  }
}
