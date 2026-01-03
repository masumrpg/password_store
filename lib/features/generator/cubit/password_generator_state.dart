part of 'password_generator_cubit.dart';

/// Enum for password strength
enum PasswordStrength { weak, medium, strong, veryStrong }

class PasswordGeneratorState extends Equatable {
  final String generatedPassword;
  final int length;
  final bool includeUppercase;
  final bool includeLowercase;
  final bool includeNumbers;
  final bool includeSymbols;
  final PasswordStrength strength;

  const PasswordGeneratorState({
    this.generatedPassword = '',
    this.length = 12,
    this.includeUppercase = true,
    this.includeLowercase = true,
    this.includeNumbers = true,
    this.includeSymbols = true,
    this.strength = PasswordStrength.strong,
  });

  PasswordGeneratorState copyWith({
    String? generatedPassword,
    int? length,
    bool? includeUppercase,
    bool? includeLowercase,
    bool? includeNumbers,
    bool? includeSymbols,
    PasswordStrength? strength,
  }) {
    return PasswordGeneratorState(
      generatedPassword: generatedPassword ?? this.generatedPassword,
      length: length ?? this.length,
      includeUppercase: includeUppercase ?? this.includeUppercase,
      includeLowercase: includeLowercase ?? this.includeLowercase,
      includeNumbers: includeNumbers ?? this.includeNumbers,
      includeSymbols: includeSymbols ?? this.includeSymbols,
      strength: strength ?? this.strength,
    );
  }

  @override
  List<Object> get props => [
        generatedPassword,
        length,
        includeUppercase,
        includeLowercase,
        includeNumbers,
        includeSymbols,
        strength,
      ];
}
