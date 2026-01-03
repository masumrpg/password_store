import 'dart:math';
import 'package:flutter_bloc/flutter_bloc.dart';
import 'package:equatable/equatable.dart';

part 'password_generator_state.dart';

class PasswordGeneratorCubit extends Cubit<PasswordGeneratorState> {
  final Random _random = Random.secure();

  PasswordGeneratorCubit() : super(const PasswordGeneratorState()) {
    generatePassword();
  }

  void generatePassword() {
    final chars = StringBuffer();

    if (state.includeUppercase) chars.write('ABCDEFGHIJKLMNOPQRSTUVWXYZ');
    if (state.includeLowercase) chars.write('abcdefghijklmnopqrstuvwxyz');
    if (state.includeNumbers) chars.write('0123456789');
    if (state.includeSymbols) chars.write('!@#\$%^&*()_+-=[]{}|;:,.<>?');

    if (chars.isEmpty) {
      chars.write('abcdefghijklmnopqrstuvwxyz');
    }

    final charList = chars.toString();
    final password = StringBuffer();

    for (int i = 0; i < state.length; i++) {
      password.write(charList[_random.nextInt(charList.length)]);
    }

    final strength = _calculateStrength(password.toString());

    emit(state.copyWith(
      generatedPassword: password.toString(),
      strength: strength,
    ));
  }

  void updateLength(int length) {
    emit(state.copyWith(length: length));
    generatePassword();
  }

  void toggleUppercase() {
    emit(state.copyWith(includeUppercase: !state.includeUppercase));
    generatePassword();
  }

  void toggleLowercase() {
    emit(state.copyWith(includeLowercase: !state.includeLowercase));
    generatePassword();
  }

  void toggleNumbers() {
    emit(state.copyWith(includeNumbers: !state.includeNumbers));
    generatePassword();
  }

  void toggleSymbols() {
    emit(state.copyWith(includeSymbols: !state.includeSymbols));
    generatePassword();
  }

  PasswordStrength _calculateStrength(String password) {
    int score = 0;

    if (password.length >= 8) score++;
    if (password.length >= 12) score++;
    if (password.length >= 16) score++;
    if (RegExp(r'[A-Z]').hasMatch(password)) score++;
    if (RegExp(r'[a-z]').hasMatch(password)) score++;
    if (RegExp(r'[0-9]').hasMatch(password)) score++;
    if (RegExp(r'[!@#$%^&*()_+\-=\[\]{}|;:,.<>?]').hasMatch(password)) score++;

    if (score < 3) return PasswordStrength.weak;
    if (score < 5) return PasswordStrength.medium;
    if (score < 7) return PasswordStrength.strong;
    return PasswordStrength.veryStrong;
  }
}
