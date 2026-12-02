import '../../cpf/data/uf.dart';

/// A run of three-letter plate series (`AAA` to `BEZ`) that Denatran/Senatran
/// allocated to one unit of the federation. Mercosul plates keep the letters
/// of the series, so the first three letters still tell the state.
class PlateSeries {
  const PlateSeries(this.first, this.last, this.uf);

  /// First series of the run, inclusive.
  final String first;

  /// Last series of the run, inclusive.
  final String last;

  final Uf uf;

  /// How many series the run holds.
  int get size => indexOf(last) - indexOf(first) + 1;

  /// The [index]-th series of the run, from 0.
  String operator [](int index) => lettersAt(indexOf(first) + index);

  /// Whether [letters] belongs to the run.
  bool contains(String letters) {
    final index = indexOf(letters);
    return index >= indexOf(first) && index <= indexOf(last);
  }

  /// Position of [letters] (three uppercase letters) among all 17,576
  /// series: `AAA` is 0, `AAB` 1, `ZZZ` 17,575.
  static int indexOf(String letters) {
    var index = 0;
    for (final unit in letters.codeUnits) {
      index = index * 26 + unit - 65;
    }
    return index;
  }

  /// The series at [index] (see [indexOf]).
  static String lettersAt(int index) => String.fromCharCodes([
    65 + index ~/ 676,
    65 + index ~/ 26 % 26,
    65 + index % 26,
  ]);

  /// The runs [uf] was allocated, or every run when [uf] is `null`.
  static List<PlateSeries> of(Uf? uf) => [
    for (final series in all)
      if (uf == null || series.uf == uf) series,
  ];

  /// The unit of the federation [letters] was allocated to, or `null` when
  /// the series is not in [all].
  static Uf? ufOf(String letters) {
    for (final series in all) {
      if (series.contains(letters)) return series.uf;
    }
    return null;
  }

  /// The allocation table from `AAA` to `RKV`, in alphabetical order, as
  /// published on Wikipedia ("Vehicle registration plates of Brazil", list
  /// up to date as of January 2026). Later series are left out until they
  /// are checked against the source; plates from these runs are all real
  /// series of their state.
  static const all = [
    PlateSeries('AAA', 'BEZ', Uf.pr),
    PlateSeries('BFA', 'GKI', Uf.sp),
    PlateSeries('GKJ', 'HOK', Uf.mg),
    PlateSeries('HOL', 'HQE', Uf.ma),
    PlateSeries('HQF', 'HTW', Uf.ms),
    PlateSeries('HTX', 'HZA', Uf.ce),
    PlateSeries('HZB', 'IAP', Uf.se),
    PlateSeries('IAQ', 'JDO', Uf.rs),
    PlateSeries('JDP', 'JKR', Uf.df),
    PlateSeries('JKS', 'JSZ', Uf.ba),
    PlateSeries('JTA', 'JWE', Uf.pa),
    PlateSeries('JWF', 'JXY', Uf.am),
    PlateSeries('JXZ', 'KAU', Uf.mt),
    PlateSeries('KAV', 'KFC', Uf.go),
    PlateSeries('KFD', 'KME', Uf.pe),
    PlateSeries('KMF', 'LVE', Uf.rj),
    PlateSeries('LVF', 'LWQ', Uf.pi),
    PlateSeries('LWR', 'MMM', Uf.sc),
    PlateSeries('MMN', 'MOW', Uf.pb),
    PlateSeries('MOX', 'MTZ', Uf.es),
    PlateSeries('MUA', 'MVK', Uf.al),
    PlateSeries('MVL', 'MXG', Uf.to),
    PlateSeries('MXH', 'MZM', Uf.rn),
    PlateSeries('MZN', 'NAG', Uf.ac),
    PlateSeries('NAH', 'NBA', Uf.rr),
    PlateSeries('NBB', 'NEH', Uf.ro),
    PlateSeries('NEI', 'NFB', Uf.ap),
    PlateSeries('NFC', 'NGZ', Uf.go),
    PlateSeries('NHA', 'NHT', Uf.ma),
    PlateSeries('NHU', 'NIX', Uf.pi),
    PlateSeries('NIY', 'NJW', Uf.mt),
    PlateSeries('NJX', 'NLU', Uf.go),
    PlateSeries('NLV', 'NMO', Uf.al),
    PlateSeries('NMP', 'NNI', Uf.ma),
    PlateSeries('NNJ', 'NOH', Uf.rn),
    PlateSeries('NOI', 'NPB', Uf.am),
    PlateSeries('NPC', 'NPQ', Uf.mt),
    PlateSeries('NPR', 'NQK', Uf.pb),
    PlateSeries('NQL', 'NRE', Uf.ce),
    PlateSeries('NRF', 'NSD', Uf.ms),
    PlateSeries('NSE', 'NTC', Uf.pa),
    PlateSeries('NTD', 'NTW', Uf.ba),
    PlateSeries('NTX', 'NUG', Uf.mt),
    PlateSeries('NUH', 'NUL', Uf.rr),
    PlateSeries('NUM', 'NVF', Uf.ce),
    PlateSeries('NVG', 'NVN', Uf.se),
    PlateSeries('NVO', 'NWR', Uf.go),
    PlateSeries('NWS', 'NXQ', Uf.ma),
    PlateSeries('NXR', 'NXT', Uf.ac),
    PlateSeries('NXU', 'NXW', Uf.pe),
    PlateSeries('NXX', 'NYG', Uf.mg),
    PlateSeries('NYH', 'NZZ', Uf.ba),
    PlateSeries('OAA', 'OAO', Uf.am),
    PlateSeries('OAP', 'OBS', Uf.mt),
    PlateSeries('OBT', 'OCA', Uf.pa),
    PlateSeries('OCB', 'OCU', Uf.ce),
    PlateSeries('OCV', 'ODT', Uf.es),
    PlateSeries('ODU', 'OEI', Uf.pi),
    PlateSeries('OEJ', 'OES', Uf.se),
    PlateSeries('OET', 'OFH', Uf.pb),
    PlateSeries('OFI', 'OFW', Uf.pa),
    PlateSeries('OFX', 'OGG', Uf.pb),
    PlateSeries('OGH', 'OHA', Uf.go),
    PlateSeries('OHB', 'OHK', Uf.al),
    PlateSeries('OHL', 'OHW', Uf.ro),
    PlateSeries('OHX', 'OIQ', Uf.ce),
    PlateSeries('OIR', 'OJQ', Uf.ma),
    PlateSeries('OJR', 'OKC', Uf.rn),
    PlateSeries('OKD', 'OKH', Uf.sc),
    PlateSeries('OKI', 'OLG', Uf.ba),
    PlateSeries('OLH', 'OLN', Uf.to),
    PlateSeries('OLO', 'OMH', Uf.mg),
    PlateSeries('OMI', 'OOF', Uf.go),
    PlateSeries('OOG', 'OOU', Uf.ms),
    PlateSeries('OOV', 'ORC', Uf.mg),
    PlateSeries('ORD', 'ORM', Uf.al),
    PlateSeries('ORN', 'OSV', Uf.ce),
    PlateSeries('OSW', 'OTZ', Uf.pa),
    PlateSeries('OUA', 'OUE', Uf.pi),
    PlateSeries('OUF', 'OVD', Uf.ba),
    PlateSeries('OVE', 'OVF', Uf.es),
    PlateSeries('OVG', 'OVG', Uf.ac),
    PlateSeries('OVH', 'OVL', Uf.es),
    PlateSeries('OVM', 'OVV', Uf.df),
    PlateSeries('OVW', 'OVY', Uf.pi),
    PlateSeries('OVZ', 'OWG', Uf.rn),
    PlateSeries('OWH', 'OXK', Uf.mg),
    PlateSeries('OXL', 'OXL', Uf.ro),
    PlateSeries('OXM', 'OXM', Uf.am),
    PlateSeries('OXN', 'OXN', Uf.al),
    PlateSeries('OXO', 'OXO', Uf.pb),
    PlateSeries('OXP', 'OXP', Uf.ac),
    PlateSeries('OXQ', 'OXZ', Uf.ma),
    PlateSeries('OYA', 'OYC', Uf.to),
    PlateSeries('OYD', 'OYK', Uf.es),
    PlateSeries('OYL', 'OYZ', Uf.pe),
    PlateSeries('OZA', 'OZA', Uf.ce),
    PlateSeries('OZB', 'OZB', Uf.se),
    PlateSeries('OZC', 'OZV', Uf.ba),
    PlateSeries('OZW', 'PBZ', Uf.df),
    PlateSeries('PCA', 'PGZ', Uf.pe),
    PlateSeries('PHA', 'PHZ', Uf.am),
    PlateSeries('PIA', 'PIZ', Uf.pi),
    PlateSeries('PJA', 'PLZ', Uf.ba),
    PlateSeries('PMA', 'POZ', Uf.ce),
    PlateSeries('PPA', 'PPZ', Uf.es),
    PlateSeries('PQA', 'PRZ', Uf.go),
    PlateSeries('PSA', 'PTZ', Uf.ma),
    PlateSeries('PUA', 'PZZ', Uf.mg),
    PlateSeries('QAA', 'QAZ', Uf.ms),
    PlateSeries('QBA', 'QCZ', Uf.mt),
    PlateSeries('QDA', 'QEZ', Uf.pa),
    PlateSeries('QFA', 'QFZ', Uf.pb),
    PlateSeries('QGA', 'QGZ', Uf.rn),
    PlateSeries('QHA', 'QJZ', Uf.sc),
    PlateSeries('QKA', 'QKM', Uf.to),
    PlateSeries('QKN', 'QKZ', Uf.se),
    PlateSeries('QLA', 'QLM', Uf.al),
    PlateSeries('QLN', 'QLT', Uf.ap),
    PlateSeries('QLU', 'QLZ', Uf.ac),
    PlateSeries('QMA', 'QMP', Uf.se),
    PlateSeries('QMQ', 'QQZ', Uf.mg),
    PlateSeries('QRA', 'QRA', Uf.ro),
    PlateSeries('QRB', 'QRM', Uf.es),
    PlateSeries('QRN', 'QRZ', Uf.pi),
    PlateSeries('QSA', 'QSM', Uf.pb),
    PlateSeries('QSN', 'QSZ', Uf.sp),
    PlateSeries('QTA', 'QTJ', Uf.ro),
    PlateSeries('QTK', 'QTM', Uf.sc),
    PlateSeries('QTN', 'QTS', Uf.go),
    PlateSeries('QTT', 'QTT', Uf.al),
    PlateSeries('QTU', 'QTZ', Uf.ba),
    PlateSeries('QUA', 'QUZ', Uf.mg),
    PlateSeries('QVA', 'QVZ', Uf.pa),
    PlateSeries('QWA', 'QWF', Uf.to),
    PlateSeries('QWG', 'QWL', Uf.al),
    PlateSeries('QWM', 'QWQ', Uf.ac),
    PlateSeries('QWR', 'QXZ', Uf.mg),
    PlateSeries('QYA', 'QYZ', Uf.pe),
    PlateSeries('QZA', 'QZZ', Uf.am),
    PlateSeries('RAA', 'RAJ', Uf.sc),
    PlateSeries('RAK', 'RAZ', Uf.mt),
    PlateSeries('RBA', 'RBJ', Uf.es),
    PlateSeries('RBK', 'RCN', Uf.go),
    PlateSeries('RCO', 'RDR', Uf.ba),
    PlateSeries('RDS', 'REB', Uf.sc),
    PlateSeries('REC', 'REV', Uf.df),
    PlateSeries('REW', 'REZ', Uf.ms),
    PlateSeries('RFA', 'RGD', Uf.mg),
    PlateSeries('RGE', 'RGN', Uf.rn),
    PlateSeries('RGO', 'RGZ', Uf.al),
    PlateSeries('RHA', 'RHZ', Uf.pr),
    PlateSeries('RIA', 'RIL', Uf.ce),
    PlateSeries('RIM', 'RIN', Uf.to),
    PlateSeries('RIO', 'RKV', Uf.rj),
  ];
}
