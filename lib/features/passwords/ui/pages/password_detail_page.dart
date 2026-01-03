import 'package:flutter/material.dart';
import 'package:flutter/services.dart';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:go_router/go_router.dart';
import 'package:url_launcher/url_launcher.dart';
import '../../../../core/theme/app_colors.dart';
import '../../../../routes/route_names.dart';
import '../../domain/entities/passwords_entity.dart';
import '../../cubit/passwords_list_cubit.dart';

class PasswordDetailPage extends StatefulWidget {
  final PasswordEntity password;

  const PasswordDetailPage({
    super.key,
    required this.password,
  });

  @override
  State<PasswordDetailPage> createState() => _PasswordDetailPageState();
}

class _PasswordDetailPageState extends State<PasswordDetailPage> {
  bool _obscurePassword = true;
  late PasswordEntity _password;

  @override
  void initState() {
    super.initState();
    _password = widget.password;
  }

  @override
  Widget build(BuildContext context) {
    return Scaffold(
      backgroundColor: AppColors.background,
      appBar: AppBar(
        backgroundColor: AppColors.background,
        leading: IconButton(
          icon: const Icon(Icons.arrow_back, color: AppColors.textPrimary),
          onPressed: () => context.pop(),
        ),
        actions: [
          IconButton(
            icon: const Icon(Icons.edit_outlined, color: AppColors.textPrimary),
            onPressed: () {
              context.push(
                RouteNames.addPassword,
                extra: {'password': _password, 'isEdit': true},
              );
            },
          ),
          IconButton(
            icon: const Icon(Icons.delete_outline, color: AppColors.error),
            onPressed: () => _showDeleteDialog(context),
          ),
        ],
      ),
      body: SafeArea(
        child: SingleChildScrollView(
          padding: const EdgeInsets.all(16),
          child: Column(
            crossAxisAlignment: CrossAxisAlignment.start,
            children: [
              // Icon and Title
              Center(
                child: Column(
                  children: [
                    Container(
                      width: 80,
                      height: 80,
                      decoration: BoxDecoration(
                        color: _getCategoryColor().withValues(alpha: 0.2),
                        borderRadius: BorderRadius.circular(20),
                      ),
                      child: Icon(
                        _getCategoryIcon(),
                        size: 40,
                        color: _getCategoryColor(),
                      ),
                    ),
                    const SizedBox(height: 16),
                    Text(
                      _password.title,
                      style: const TextStyle(
                        fontSize: 24,
                        fontWeight: FontWeight.bold,
                        color: AppColors.textPrimary,
                      ),
                    ),
                    if (_password.url != null) ...[
                      const SizedBox(height: 8),
                      InkWell(
                        onTap: () => _launchUrl(_password.url!),
                        child: Text(
                          _password.url!,
                          style: const TextStyle(
                            fontSize: 14,
                            color: AppColors.primary,
                            decoration: TextDecoration.underline,
                          ),
                        ),
                      ),
                    ],
                  ],
                ),
              ),
              const SizedBox(height: 32),
              // Username / Email
              _buildDetailField(
                icon: Icons.person_outline,
                label: 'Username / Email',
                value: _password.username,
                canCopy: true,
              ),
              const SizedBox(height: 16),
              // Password
              _buildPasswordField(),
              const SizedBox(height: 16),
              // Notes
              if (_password.notes != null && _password.notes!.isNotEmpty) ...[
                _buildNotesField(),
                const SizedBox(height: 16),
              ],
              // Metadata
              _buildMetadataSection(),
              const SizedBox(height: 32),
              // Update Button
              SizedBox(
                width: double.infinity,
                height: 56,
                child: ElevatedButton.icon(
                  onPressed: () {
                    context.push(
                      RouteNames.addPassword,
                      extra: {'password': _password, 'isEdit': true},
                    );
                  },
                  icon: const Icon(Icons.edit, color: AppColors.white),
                  label: const Text(
                    'Edit Password',
                    style: TextStyle(
                      fontSize: 16,
                      fontWeight: FontWeight.w600,
                      color: AppColors.white,
                    ),
                  ),
                  style: ElevatedButton.styleFrom(
                    backgroundColor: AppColors.primary,
                    shape: RoundedRectangleBorder(
                      borderRadius: BorderRadius.circular(16),
                    ),
                  ),
                ),
              ),
            ],
          ),
        ),
      ),
    );
  }

  Widget _buildDetailField({
    required IconData icon,
    required String label,
    required String value,
    bool canCopy = false,
  }) {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          Icon(icon, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                Text(
                  label,
                  style: const TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  value,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          if (canCopy)
            IconButton(
              icon: const Icon(Icons.copy, color: AppColors.textSecondary),
              onPressed: () {
                Clipboard.setData(ClipboardData(text: value));
                ScaffoldMessenger.of(context).showSnackBar(
                  SnackBar(
                    content: Text('$label disalin!'),
                    duration: const Duration(seconds: 1),
                  ),
                );
              },
            ),
        ],
      ),
    );
  }

  Widget _buildPasswordField() {
    // Decrypt password for display
    final cubit = context.read<PasswordsListCubit>();
    final decryptedPassword = cubit.decryptPassword(_password.encryptedPassword);

    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Row(
        children: [
          const Icon(Icons.lock_outline, color: AppColors.textSecondary, size: 20),
          const SizedBox(width: 12),
          Expanded(
            child: Column(
              crossAxisAlignment: CrossAxisAlignment.start,
              children: [
                const Text(
                  'Password',
                  style: TextStyle(
                    fontSize: 12,
                    color: AppColors.textSecondary,
                  ),
                ),
                const SizedBox(height: 4),
                Text(
                  _obscurePassword ? '••••••••' : decryptedPassword,
                  style: const TextStyle(
                    fontSize: 16,
                    color: AppColors.textPrimary,
                    fontWeight: FontWeight.w500,
                  ),
                ),
              ],
            ),
          ),
          IconButton(
            icon: Icon(
              _obscurePassword ? Icons.visibility_outlined : Icons.visibility_off_outlined,
              color: AppColors.textSecondary,
            ),
            onPressed: () {
              setState(() {
                _obscurePassword = !_obscurePassword;
              });
            },
          ),
          IconButton(
            icon: const Icon(Icons.copy, color: AppColors.textSecondary),
            onPressed: () {
              Clipboard.setData(ClipboardData(text: decryptedPassword));
              ScaffoldMessenger.of(context).showSnackBar(
                const SnackBar(
                  content: Text('Password disalin!'),
                  duration: Duration(seconds: 1),
                ),
              );
            },
          ),
        ],
      ),
    );
  }

  Widget _buildNotesField() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Row(
            children: [
              Icon(Icons.note_outlined, color: AppColors.textSecondary, size: 20),
              SizedBox(width: 12),
              Text(
                'Catatan',
                style: TextStyle(
                  fontSize: 12,
                  color: AppColors.textSecondary,
                ),
              ),
            ],
          ),
          const SizedBox(height: 12),
          Text(
            _password.notes!,
            style: const TextStyle(
              fontSize: 14,
              color: AppColors.textPrimary,
              height: 1.5,
            ),
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataSection() {
    return Container(
      padding: const EdgeInsets.all(16),
      decoration: BoxDecoration(
        color: AppColors.surface,
        borderRadius: BorderRadius.circular(12),
        border: Border.all(color: AppColors.cardBorder),
      ),
      child: Column(
        crossAxisAlignment: CrossAxisAlignment.start,
        children: [
          const Text(
            'Informasi',
            style: TextStyle(
              fontSize: 12,
              color: AppColors.textSecondary,
              fontWeight: FontWeight.w500,
            ),
          ),
          const SizedBox(height: 12),
          _buildMetadataRow(
            'Dibuat',
            _formatDate(_password.createdAt),
          ),
          const SizedBox(height: 8),
          _buildMetadataRow(
            'Diperbarui',
            _formatDate(_password.updatedAt),
          ),
          const SizedBox(height: 8),
          _buildMetadataRow(
            'Digunakan',
            '${_password.usageCount} kali',
          ),
        ],
      ),
    );
  }

  Widget _buildMetadataRow(String label, String value) {
    return Row(
      mainAxisAlignment: MainAxisAlignment.spaceBetween,
      children: [
        Text(
          label,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textSecondary,
          ),
        ),
        Text(
          value,
          style: const TextStyle(
            fontSize: 14,
            color: AppColors.textPrimary,
            fontWeight: FontWeight.w500,
          ),
        ),
      ],
    );
  }

  Color _getCategoryColor() {
    if (_password.category != null) {
      switch (_password.category!.toLowerCase()) {
        case 'social':
          return const Color(0xFFE91E63);
        case 'work':
          return const Color(0xFF2196F3);
        case 'finance':
          return const Color(0xFF4CAF50);
        case 'shopping':
          return const Color(0xFFFF9800);
        default:
          return AppColors.primary;
      }
    }
    return AppColors.primary;
  }

  IconData _getCategoryIcon() {
    if (_password.iconName != null) {
      switch (_password.iconName) {
        case 'facebook':
          return Icons.facebook;
        case 'google':
          return Icons.search;
        case 'twitter':
          return Icons.alternate_email;
        case 'instagram':
          return Icons.camera_alt;
        case 'linkedin':
          return Icons.work;
        case 'github':
          return Icons.code;
        default:
          return Icons.lock;
      }
    }

    // Auto-detect icon from URL
    if (_password.url != null) {
      final url = _password.url!.toLowerCase();
      if (url.contains('facebook')) return Icons.facebook;
      if (url.contains('google')) return Icons.search;
      if (url.contains('twitter')) return Icons.alternate_email;
      if (url.contains('instagram')) return Icons.camera_alt;
      if (url.contains('linkedin')) return Icons.work;
      if (url.contains('github')) return Icons.code;
    }

    return Icons.lock;
  }

  String _formatDate(DateTime date) {
    return '${date.day}/${date.month}/${date.year}';
  }

  void _showDeleteDialog(BuildContext context) {
    showDialog(
      context: context,
      builder: (context) => AlertDialog(
        backgroundColor: AppColors.surface,
        title: const Text(
          'Hapus Password?',
          style: TextStyle(color: AppColors.textPrimary),
        ),
        content: const Text(
          'Password yang dihapus tidak dapat dikembalikan. Lanjutkan?',
          style: TextStyle(color: AppColors.textSecondary),
        ),
        actions: [
          TextButton(
            onPressed: () => context.pop(),
            child: const Text(
              'Batal',
              style: TextStyle(color: AppColors.textSecondary),
            ),
          ),
          TextButton(
            onPressed: () {
              context.pop(); // Close dialog
              _deletePassword();
            },
            child: const Text(
              'Hapus',
              style: TextStyle(color: AppColors.error),
            ),
          ),
        ],
      ),
    );
  }

  void _deletePassword() {
    context.read<PasswordsListCubit>().deletePassword(_password.id);
    context.pop(); // Close detail page
    ScaffoldMessenger.of(context).showSnackBar(
      const SnackBar(
        content: Text('Password berhasil dihapus'),
        backgroundColor: AppColors.success,
      ),
    );
  }

  Future<void> _launchUrl(String url) async {
    final uri = Uri.parse(url);
    if (await canLaunchUrl(uri)) {
      await launchUrl(uri, mode: LaunchMode.externalApplication);
    } else {
      if (mounted) {
        ScaffoldMessenger.of(context).showSnackBar(
          const SnackBar(
            content: Text('Tidak dapat membuka URL'),
            backgroundColor: AppColors.error,
          ),
        );
      }
    }
  }
}
