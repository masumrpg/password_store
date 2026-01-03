part of 'password_audit_cubit.dart';

/// Password audit issue types
enum AuditIssueType { weak, reused, old }

/// Represents a password with an issue
class AuditIssue {
  final String passwordId;
  final String title;
  final String username;
  final AuditIssueType issueType;
  final String description;

  const AuditIssue({
    required this.passwordId,
    required this.title,
    required this.username,
    required this.issueType,
    required this.description,
  });
}

abstract class PasswordAuditState extends Equatable {
  const PasswordAuditState();

  @override
  List<Object?> get props => [];
}

class PasswordAuditInitial extends PasswordAuditState {}

class PasswordAuditLoading extends PasswordAuditState {}

class PasswordAuditLoaded extends PasswordAuditState {
  final int totalScore;
  final int weakCount;
  final int reusedCount;
  final int oldCount;
  final int totalPasswordsWithIssues;
  final List<AuditIssue> highPriorityIssues;
  final List<AuditIssue> warningIssues;

  const PasswordAuditLoaded({
    required this.totalScore,
    required this.weakCount,
    required this.reusedCount,
    required this.oldCount,
    required this.totalPasswordsWithIssues,
    required this.highPriorityIssues,
    required this.warningIssues,
  });

  String get statusText {
    if (totalScore >= 80) return 'Aman';
    if (totalScore >= 60) return 'Cukup Aman';
    return 'Perlu Perhatian';
  }

  @override
  List<Object?> get props => [
        totalScore,
        weakCount,
        reusedCount,
        oldCount,
        totalPasswordsWithIssues,
        highPriorityIssues,
        warningIssues,
      ];
}

class PasswordAuditError extends PasswordAuditState {
  final String message;
  const PasswordAuditError(this.message);

  @override
  List<Object> get props => [message];
}
