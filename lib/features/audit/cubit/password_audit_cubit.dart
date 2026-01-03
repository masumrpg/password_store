import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../../passwords/domain/repositories/passwords_repository.dart';
import '../../passwords/domain/entities/passwords_entity.dart';
import '../../../core/utils/encryption_service.dart';

part 'password_audit_state.dart';

class PasswordAuditCubit extends Cubit<PasswordAuditState> {
  final PasswordsRepository _repository;
  final EncryptionService _encryptionService;

  PasswordAuditCubit({
    required PasswordsRepository repository,
    required EncryptionService encryptionService,
  })  : _repository = repository,
        _encryptionService = encryptionService,
        super(PasswordAuditInitial());

  Future<void> runAudit() async {
    emit(PasswordAuditLoading());

    final result = await _repository.getAllPasswords();

    result.fold(
      (failure) => emit(PasswordAuditError(failure.message)),
      (passwords) {
        final weakPasswords = <AuditIssue>[];
        final reusedPasswords = <AuditIssue>[];
        final oldPasswords = <AuditIssue>[];

        // Check for weak passwords
        for (final password in passwords) {
          final decrypted = _encryptionService.decryptPassword(
            password.encryptedPassword,
          );
          if (_isWeakPassword(decrypted)) {
            weakPasswords.add(AuditIssue(
              passwordId: password.id,
              title: password.title,
              username: password.username,
              issueType: AuditIssueType.weak,
              description: 'Sangat mudah ditebak',
            ));
          }
        }

        // Check for reused passwords
        final passwordMap = <String, List<PasswordEntity>>{};
        for (final password in passwords) {
          final decrypted = _encryptionService.decryptPassword(
            password.encryptedPassword,
          );
          passwordMap.putIfAbsent(decrypted, () => []).add(password);
        }
        for (final entry in passwordMap.entries) {
          if (entry.value.length > 1) {
            for (final password in entry.value) {
              reusedPasswords.add(AuditIssue(
                passwordId: password.id,
                title: password.title,
                username: password.username,
                issueType: AuditIssueType.reused,
                description: 'Digunakan di beberapa akun',
              ));
            }
          }
        }

        // Check for old passwords (> 6 months)
        final sixMonthsAgo = DateTime.now().subtract(const Duration(days: 180));
        for (final password in passwords) {
          if (password.updatedAt.isBefore(sixMonthsAgo)) {
            oldPasswords.add(AuditIssue(
              passwordId: password.id,
              title: password.title,
              username: password.username,
              issueType: AuditIssueType.old,
              description: 'Tidak diubah > 6 bulan',
            ));
          }
        }

        // Calculate score
        final totalIssues = weakPasswords.length +
            reusedPasswords.length +
            oldPasswords.length;
        final totalPasswords = passwords.length;
        int score = 100;
        if (totalPasswords > 0) {
          score = ((totalPasswords - totalIssues) / totalPasswords * 100)
              .clamp(0, 100)
              .toInt();
        }

        emit(PasswordAuditLoaded(
          totalScore: score,
          weakCount: weakPasswords.length,
          reusedCount: (reusedPasswords.length / 2).ceil(),
          oldCount: oldPasswords.length,
          totalPasswordsWithIssues: totalIssues,
          highPriorityIssues: [...weakPasswords, ...reusedPasswords],
          warningIssues: oldPasswords,
        ));
      },
    );
  }

  bool _isWeakPassword(String password) {
    if (password.length < 8) return true;
    if (!RegExp(r'[A-Z]').hasMatch(password)) return true;
    if (!RegExp(r'[a-z]').hasMatch(password)) return true;
    if (!RegExp(r'[0-9]').hasMatch(password)) return true;

    // Check for common weak patterns
    final commonPatterns = ['123456', 'password', 'qwerty', 'abc123'];
    for (final pattern in commonPatterns) {
      if (password.toLowerCase().contains(pattern)) return true;
    }
    return false;
  }
}
