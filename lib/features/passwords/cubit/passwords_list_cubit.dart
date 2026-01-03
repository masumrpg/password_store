import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';
import '../domain/entities/passwords_entity.dart';
import '../domain/repositories/passwords_repository.dart';
import '../../../core/utils/encryption_service.dart';

part 'passwords_list_state.dart';

class PasswordsListCubit extends Cubit<PasswordsListState> {
  final PasswordsRepository _repository;
  final EncryptionService _encryptionService;

  PasswordsListCubit({
    required PasswordsRepository repository,
    required EncryptionService encryptionService,
  })  : _repository = repository,
        _encryptionService = encryptionService,
        super(PasswordsListInitial());

  Future<void> loadPasswords() async {
    emit(PasswordsListLoading());

    final result = await _repository.getAllPasswords();

    result.fold(
      (failure) => emit(PasswordsListError(failure.message)),
      (passwords) {
        // Sort by usage count for frequently used
        final frequentlyUsed = List<PasswordEntity>.from(passwords)
          ..sort((a, b) => b.usageCount.compareTo(a.usageCount));

        // Sort by updated date for recent
        final recent = List<PasswordEntity>.from(passwords)
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

        emit(PasswordsListLoaded(
          passwords: passwords,
          frequentlyUsed: frequentlyUsed.take(5).toList(),
          recent: recent.take(10).toList(),
        ));
      },
    );
  }

  void search(String query) {
    final currentState = state;
    if (currentState is PasswordsListLoaded) {
      emit(PasswordsListLoaded(
        passwords: currentState.passwords,
        frequentlyUsed: currentState.frequentlyUsed,
        recent: currentState.recent,
        searchQuery: query,
      ));
    }
  }

  Future<void> savePassword({
    required String title,
    required String username,
    required String plainPassword,
    String? category,
    String? iconName,
    String? url,
    String? notes,
    String? existingId,
  }) async {
    final encryptedPassword = _encryptionService.encryptPassword(plainPassword);
    final now = DateTime.now();

    final password = PasswordEntity(
      id: existingId ?? DateTime.now().millisecondsSinceEpoch.toString(),
      title: title,
      username: username,
      encryptedPassword: encryptedPassword,
      category: category,
      iconName: iconName,
      url: url,
      notes: notes,
      createdAt: existingId != null ? now : now,
      updatedAt: now,
    );

    await _repository.savePassword(password);

    // Reload passwords without showing loading state
    final result = await _repository.getAllPasswords();
    result.fold(
      (failure) => emit(PasswordsListError(failure.message)),
      (passwords) {
        // Sort by usage count for frequently used
        final frequentlyUsed = List<PasswordEntity>.from(passwords)
          ..sort((a, b) => b.usageCount.compareTo(a.usageCount));

        // Sort by updated date for recent
        final recent = List<PasswordEntity>.from(passwords)
          ..sort((a, b) => b.updatedAt.compareTo(a.updatedAt));

        emit(PasswordsListLoaded(
          passwords: passwords,
          frequentlyUsed: frequentlyUsed.take(5).toList(),
          recent: recent.take(10).toList(),
        ));
      },
    );
  }

  Future<void> deletePassword(String id) async {
    await _repository.deletePassword(id);
    await loadPasswords();
  }

  Future<void> incrementUsage(String id) async {
    await _repository.incrementUsageCount(id);
  }

  String decryptPassword(String encryptedPassword) {
    return _encryptionService.decryptPassword(encryptedPassword);
  }
}
