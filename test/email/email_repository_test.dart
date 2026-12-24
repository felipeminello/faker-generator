import 'dart:math';

import 'package:fake_generator/email/data/email_domain.dart';
import 'package:fake_generator/email/data/email_model.dart';
import 'package:fake_generator/email/data/email_repository.dart';
import 'package:fake_generator/name/data/brazilian_names.dart';
import 'package:flutter_test/flutter_test.dart';

/// Lowercase letters, then maybe one separator and more letters, then maybe
/// a number.
final _reservedLocal = RegExp(r'^[a-z]+([._-][a-z]+)?\d{0,4}$');

/// The same with the only separator Gmail allows.
final _providerLocal = RegExp(r'^[a-z]+(\.[a-z]+)?\d{0,4}$');

void main() {
  test('EmailModel joins the local part and the domain', () {
    expect(
      const EmailModel('joao.silva87', 'example.com').address,
      'joao.silva87@example.com',
    );
  });

  test('the reserved domains are the ones of RFC 2606', () {
    expect(EmailDomain.reserved.domains, [
      'example.com',
      'example.net',
      'example.org',
    ]);
  });

  group('EmailRepository.plain', () {
    test('drops accents, spaces and particles', () {
      expect(EmailRepository.plain('João Pedro'), 'joaopedro');
      expect(EmailRepository.plain('Maria das Graças'), 'mariagracas');
      expect(EmailRepository.plain('do Espírito Santo'), 'espiritosanto');
      expect(EmailRepository.plain('Müller'), 'muller');
      expect(EmailRepository.plain('Álvaro'), 'alvaro');
    });

    test('leaves only plain letters of every listed name', () {
      for (final name in [
        ...BrazilianNames.male,
        ...BrazilianNames.female,
        ...BrazilianNames.surnames,
      ]) {
        expect(
          EmailRepository.plain(name),
          matches(RegExp(r'^[a-z]+$')),
          reason: name,
        );
      }
    });
  });

  group('EmailRepository', () {
    for (final (domain, local) in [
      (EmailDomain.reserved, _reservedLocal),
      (EmailDomain.providers, _providerLocal),
    ]) {
      test('writes valid addresses at every ${domain.name} domain', () {
        final repository = EmailRepository(random: Random(1));
        final emails = [
          for (var i = 0; i < 3000; i++) repository.generate(domain),
        ];

        for (final email in emails) {
          expect(email.localPart, matches(local));
          expect(
            email.localPart.length,
            inInclusiveRange(
              EmailRepository.minLocalLength,
              EmailRepository.maxLocalLength,
            ),
            reason: email.address,
          );
        }
        expect(
          emails.map((email) => email.domain).toSet(),
          domain.domains.toSet(),
        );
        // Every separator comes up, and so do addresses with and without a
        // number.
        for (final separator in domain.separators) {
          expect(
            emails.where((email) => email.localPart.contains(separator)),
            isNotEmpty,
            reason: separator,
          );
        }
        final numbered = emails.where(
          (email) => email.localPart.contains(RegExp(r'\d$')),
        );
        expect(numbered.length, inExclusiveRange(900, 1500));
      });
    }

    test('generateMany returns the amount asked for, all distinct', () {
      final emails = EmailRepository(
        random: Random(3),
      ).generateMany(EmailRepository.maxCount, EmailDomain.reserved);

      expect(emails, hasLength(EmailRepository.maxCount));
      expect(
        emails.map((email) => email.address).toSet(),
        hasLength(EmailRepository.maxCount),
      );
    });
  });
}
