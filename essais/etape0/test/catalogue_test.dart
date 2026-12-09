// Vérifie sur le PC que la lecture au fil de l'eau retrouve tout le catalogue (nombres seulement, aucun nom affiché).
import 'package:essai_etape0/catalogue.dart';
import 'package:flutter_test/flutter_test.dart';

void main() {
  test('import puis recherche', () {
    const dossier = 'C:/Project-gitlab/tests/iptv/donnees-locales/xc';
    const base = 'C:/Users/LEANDR~1/AppData/Local/Temp/claude/s/896195772659/scratchpad/verif_catalogue.db';
    final r = importer(dossier, base);
    print(r);
    expect(r['films_titres'], 163709);
    expect(r['series_titres'], 65866);
    expect(r['direct_titres'], 28942);
    final s = rechercher(base);
    for (final q in s['requetes'] as List) {
      print(q);
    }
    print({for (final e in s.entries) if (e.key != 'requetes') e.key: e.value});
  }, timeout: const Timeout(Duration(minutes: 5)));
}
