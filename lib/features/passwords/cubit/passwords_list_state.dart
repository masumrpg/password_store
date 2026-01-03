part of 'passwords_list_cubit.dart';

abstract class PasswordsListState extends Equatable {
  const PasswordsListState();

  @override
  List<Object?> get props => [];
}

class PasswordsListInitial extends PasswordsListState {}

class PasswordsListLoading extends PasswordsListState {}

class PasswordsListLoaded extends PasswordsListState {
  final List<PasswordEntity> passwords;
  final List<PasswordEntity> frequentlyUsed;
  final List<PasswordEntity> recent;
  final String searchQuery;

  const PasswordsListLoaded({
    required this.passwords,
    required this.frequentlyUsed,
    required this.recent,
    this.searchQuery = '',
  });

  List<PasswordEntity> get filtered {
    if (searchQuery.isEmpty) return passwords;
    final query = searchQuery.toLowerCase();
    return passwords.where((p) =>
      p.title.toLowerCase().contains(query) ||
      p.username.toLowerCase().contains(query)
    ).toList();
  }

  @override
  List<Object?> get props => [passwords, frequentlyUsed, recent, searchQuery];
}

class PasswordsListError extends PasswordsListState {
  final String message;
  const PasswordsListError(this.message);

  @override
  List<Object> get props => [message];
}
