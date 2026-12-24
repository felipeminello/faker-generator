import 'package:flutter/foundation.dart';

/// Immutable representation of a generated email address.
@immutable
class EmailModel {
  const EmailModel(this.localPart, this.domain);

  /// What comes before the `@` (`joao.silva87`).
  final String localPart;

  /// What comes after the `@` (`example.com`).
  final String domain;

  /// The whole address: `joao.silva87@example.com`.
  String get address => '$localPart@$domain';

  @override
  bool operator ==(Object other) =>
      identical(this, other) ||
      (other is EmailModel &&
          other.localPart == localPart &&
          other.domain == domain);

  @override
  int get hashCode => Object.hash(localPart, domain);

  @override
  String toString() => 'EmailModel($address)';
}
