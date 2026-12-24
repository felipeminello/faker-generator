import '../../cpf/data/uf.dart';

/// The 67 area codes (DDDs) of Anatel's numbering plan, by unit of the
/// federation.
///
/// Each code belongs to a single unit here. 61, the Distrito Federal's, also
/// serves the towns of Goiás around it, but is only listed under the DF, so
/// that a code always tells one unit.
abstract final class AreaCodes {
  static const byUf = {
    Uf.ac: [68],
    Uf.al: [82],
    Uf.ap: [96],
    Uf.am: [92, 97],
    Uf.ba: [71, 73, 74, 75, 77],
    Uf.ce: [85, 88],
    Uf.df: [61],
    Uf.es: [27, 28],
    Uf.go: [62, 64],
    Uf.ma: [98, 99],
    Uf.mt: [65, 66],
    Uf.ms: [67],
    Uf.mg: [31, 32, 33, 34, 35, 37, 38],
    Uf.pa: [91, 93, 94],
    Uf.pb: [83],
    Uf.pr: [41, 42, 43, 44, 45, 46],
    Uf.pe: [81, 87],
    Uf.pi: [86, 89],
    Uf.rj: [21, 22, 24],
    Uf.rn: [84],
    Uf.rs: [51, 53, 54, 55],
    Uf.ro: [69],
    Uf.rr: [95],
    Uf.sc: [47, 48, 49],
    Uf.sp: [11, 12, 13, 14, 15, 16, 17, 18, 19],
    Uf.se: [79],
    Uf.to: [63],
  };

  /// Every code, unit by unit.
  static final all = [for (final codes in byUf.values) ...codes];

  /// The codes of [uf], in ascending order, or every code when it is `null`.
  static List<int> of(Uf? uf) => uf == null ? all : byUf[uf]!;
}
