/// Portuguese date words shared by the cron editor and the timestamp
/// converter.
library;

String twoDigits(int value) => value.toString().padLeft(2, '0');

/// Month names, January first.
const monthNames = <String>[
  'janeiro',
  'fevereiro',
  'março',
  'abril',
  'maio',
  'junho',
  'julho',
  'agosto',
  'setembro',
  'outubro',
  'novembro',
  'dezembro',
];

/// Day names, Sunday first (cron's 0).
const weekdayNames = <String>[
  'domingo',
  'segunda-feira',
  'terça-feira',
  'quarta-feira',
  'quinta-feira',
  'sexta-feira',
  'sábado',
];
