import 'package:arc_academy/main.dart' as appli;
import 'package:flutter/material.dart';
import 'package:flutter_test/flutter_test.dart';
import 'package:integration_test/integration_test.dart';

/// Parcours filmé pour la vérification d'Apple (refus 2.1), sur un simulateur iPhone, contre la production.
/// Lancé par le workflow « Vidéo iOS » : il commence à filmer quand il lit « VIDEO:DEBUT » et s'arrête à « VIDEO:FIN ».
/// L'adresse et le code du compte de démonstration arrivent par --dart-define (secret GitHub), jamais dans le dépôt.
/// Rien n'est supprimé : l'écran « Supprimer mon compte » est montré, pas confirmé.
const _email = String.fromEnvironment('DEMO_EMAIL');
const _code = String.fromEnvironment('DEMO_CODE');
const _cours = int.fromEnvironment('DEMO_COURS', defaultValue: 225);

void main() {
  final binding = IntegrationTestWidgetsFlutterBinding.ensureInitialized();
  binding.framePolicy = LiveTestWidgetsFlutterBindingFramePolicy.fullyLive;

  /// Laisse le temps de lire l'écran (la vidéo doit rester lisible).
  Future<void> pause(WidgetTester tester, [double secondes = 2]) async {
    final fin = DateTime.now().add(Duration(milliseconds: (secondes * 1000).round()));
    while (DateTime.now().isBefore(fin)) {
      await tester.pump(const Duration(milliseconds: 50));
    }
  }

  /// Attend qu'un élément apparaisse (sans pumpAndSettle : les indicateurs tournent sans fin).
  Future<void> attendre(WidgetTester tester, Finder f, {int secondes = 60}) async {
    final fin = DateTime.now().add(Duration(seconds: secondes));
    while (DateTime.now().isBefore(fin)) {
      await tester.pump(const Duration(milliseconds: 100));
      if (f.evaluate().isNotEmpty) return;
    }
    throw TestFailure('Introuvable après $secondes s : $f');
  }

  bool present(Finder f) => f.evaluate().isNotEmpty;

  Future<void> toucher(WidgetTester tester, Finder f, {double pauseApres = 1.5}) async {
    // Élément plus bas dans une liste, pas encore construit : on fait défiler jusqu'à lui.
    if (f.evaluate().isEmpty && find.byType(Scrollable).evaluate().isNotEmpty) {
      await tester.scrollUntilVisible(
        f,
        250,
        scrollable: find.byType(Scrollable).first,
        duration: const Duration(milliseconds: 300),
      );
      await pause(tester, 1);
    }
    await tester.ensureVisible(f.first);
    await tester.pump(const Duration(milliseconds: 300));
    await tester.tap(f.first);
    await pause(tester, pauseApres);
  }

  /// Tape un texte lettre par lettre, comme une personne.
  Future<void> taper(WidgetTester tester, Finder champ, String texte) async {
    await tester.tap(champ);
    for (var i = 1; i <= texte.length; i++) {
      await tester.enterText(champ, texte.substring(0, i));
      await tester.pump(const Duration(milliseconds: 60));
    }
    await pause(tester, 1);
  }

  Future<void> retour(WidgetTester tester) async {
    final bouton = find.byType(BackButton);
    await toucher(tester, present(bouton) ? bouton : find.byType(CloseButton));
  }

  Future<void> faireDefiler(WidgetTester tester) async {
    final liste = find.byType(Scrollable);
    if (!present(liste)) return;
    await tester.drag(liste.first, const Offset(0, -350));
    await pause(tester, 1.5);
    await tester.drag(liste.first, const Offset(0, 350));
    await pause(tester, 1);
  }

  /// Les cartes facultatives de « Mes formations » (téléphone, sexe, institution) : « plus tard ».
  Future<void> passerLesCartes(WidgetTester tester) async {
    for (final cle in ['bouton_push_non', 'bouton_sexe_passer', 'bouton_institution_plus_tard']) {
      if (present(find.byKey(Key(cle)))) await toucher(tester, find.byKey(Key(cle)));
    }
  }

  testWidgets('vidéo pour Apple : connexion, cours, notifications, suppression du compte', (tester) async {
    expect(_email, isNotEmpty, reason: 'DEMO_EMAIL manquant');
    expect(_code, isNotEmpty, reason: 'DEMO_CODE manquant (secret GitHub ARC_DEMO_CODE)');
    binding.platformDispatcher.localeTestValue = const Locale('fr', 'SN');
    binding.platformDispatcher.localesTestValue = const [Locale('fr', 'SN')];

    debugPrint('ETAPE: lancement');
    // 1. Lancement de l'appli.
    debugPrint('VIDEO:DEBUT');
    await Future<void>.delayed(const Duration(seconds: 3));
    appli.main();
    await attendre(tester, find.byKey(const Key('champ_email')));
    await pause(tester, 2.5);

    debugPrint('ETAPE: connexion');
    // 2. Connexion avec le compte de démonstration : e-mail, code reçu, code secret du profil.
    await taper(tester, find.byKey(const Key('champ_email')), _email);
    await toucher(tester, find.byKey(const Key('bouton_recevoir_code')));
    await attendre(tester, find.byKey(const Key('champ_code')));
    await pause(tester, 2);
    await taper(tester, find.byKey(const Key('champ_code')), _code);
    if (present(find.byKey(const Key('bouton_valider_code')))) {
      await toucher(tester, find.byKey(const Key('bouton_valider_code')));
    }
    debugPrint('ETAPE: code secret');
    await attendre(tester, find.text('Choisis ton code secret'));
    await pause(tester, 2);
    for (var fois = 0; fois < 2; fois++) {
      for (final c in '2580'.split('')) {
        await tester.ensureVisible(find.text(c).last);
        await tester.tap(find.text(c).last);
        await pause(tester, 0.4);
      }
      await toucher(tester, find.byIcon(Icons.check_rounded));
    }

    debugPrint('ETAPE: ton profil');
    // « Ton profil » : pays et métier, demandés une seule fois.
    final fin = DateTime.now().add(const Duration(seconds: 60));
    while (!present(find.byKey(const Key('bouton_profil_continuer'))) &&
        !present(find.byKey(const Key('formation_$_cours'))) &&
        DateTime.now().isBefore(fin)) {
      await tester.pump(const Duration(milliseconds: 100));
    }
    if (present(find.byKey(const Key('bouton_profil_continuer')))) {
      await pause(tester, 2);
      if (present(find.byKey(const Key('champ_pays')))) {
        await toucher(tester, find.byKey(const Key('champ_pays')));
        await taper(tester, find.byKey(const Key('recherche_pays')), 'sene');
        await toucher(tester, find.byKey(const Key('pays_SN')));
      }
      if (present(find.byKey(const Key('champ_metier')))) {
        await toucher(tester, find.byKey(const Key('champ_metier')));
        final metier = find.textContaining('Pharmacien');
        await toucher(tester, present(metier) ? metier.last : find.byType(DropdownMenuItem<String>).last);
      }
      await toucher(tester, find.byKey(const Key('bouton_profil_continuer')));
    }

    debugPrint('ETAPE: mes formations');
    // 3. Mes formations, puis le cours : téléchargement et une leçon.
    final carte = find.byKey(const Key('formation_$_cours'));
    await attendre(tester, carte);
    await pause(tester, 2);
    await passerLesCartes(tester);
    await toucher(tester, carte, pauseApres: 2.5);
    if (present(find.byKey(const Key('bouton_telecharger')))) {
      await toucher(tester, find.byKey(const Key('bouton_telecharger')), pauseApres: 1);
      // Téléchargement : on attend « Prêt : cette formation marche sans réseau. » (90 s au plus).
      final pret = find.textContaining('marche sans réseau');
      final fin = DateTime.now().add(const Duration(seconds: 90));
      while (!present(pret) && DateTime.now().isBefore(fin)) {
        await tester.pump(const Duration(milliseconds: 100));
      }
      await pause(tester, 2.5);
    }
    debugPrint('ETAPE: lecon');
    final lecon = find.byWidgetPredicate(
      (w) => w.key is ValueKey<String> && '${(w.key! as ValueKey).value}'.startsWith('lecon_'),
    );
    await attendre(tester, lecon);
    await toucher(tester, lecon, pauseApres: 4);
    await faireDefiler(tester);
    await retour(tester);
    await retour(tester);

    debugPrint('ETAPE: notifications');
    // 4. Réglages › Notifications : les choix de l'apprenant.
    await attendre(tester, find.byKey(const Key('bouton_reglages')));
    await toucher(tester, find.byKey(const Key('bouton_reglages')), pauseApres: 2.5);
    await toucher(tester, find.byKey(const Key('lien_notifications')), pauseApres: 3);
    await faireDefiler(tester);
    await retour(tester);

    debugPrint('ETAPE: suppression');
    // 5. Réglages › Supprimer mon compte : l'écran et ses explications, sans confirmer.
    await toucher(tester, find.byKey(const Key('bouton_supprimer_mon_compte')), pauseApres: 3);
    await faireDefiler(tester);
    await pause(tester, 1.5);
    await retour(tester);
    await pause(tester, 2);
    debugPrint('VIDEO:FIN');
    await pause(tester, 1);
  });
}
