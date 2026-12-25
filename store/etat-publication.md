# État de la publication — ARC Academy (mis à jour le 25 décembre 2026)

Aucun secret dans ce fichier : les clés et le code de démonstration sont dans les secrets GitHub et les stores.

## Comptes
- **Google Play** : compte d'organisation « TAAGG le nid » (TAAGG prestataire d'ARC), appli `org.africaresourcecentre.academy`.
- **Apple** : équipe TAAG (D3QG9VH489), Apple ID de l'appli 6829747955, SKU `arc-academy-mobile`.
- Contrat Apple Developer Program mis à jour accepté le 27 nov. 2026 (son absence bloquait la signature).

## Google Play
| | |
|---|---|
| En ligne | **1.0.0 (35)** depuis le 28 nov. 2026 (nouvelle icône, captures, Sécurité des données à jour) ; 1re version 0.1.0 publiée le 3 nov. |
| Pays | 6 : Sénégal, Bénin, Togo, Guinée, Niger, RD Congo |
| Envoi des AAB | à la main (pas de compte de service Play dans les secrets) : artefact `android-aab-…` du workflow « Publication » |
| À faire (Babacar) | déclarer le **statut de professionnel** avant février 2027 ; décider de la protection automatique |

## App Store
| | |
|---|---|
| 28 nov. | 1.0.0 (build 35) envoyée, **refusée le jour même** (Guideline 2.1, informations demandées ; aucun e-mail reçu, vu le 17 déc.) |
| 25 déc. | Réponse envoyée (Remarques : vidéo simulateur iPhone 17 Pro de 1 min 20 sur Google Drive, but, mode d'emploi, services externes dont SMTP2GO, régions, autorisations) et **renvoyée en vérification** ; publication automatique après validation |
| Pays | Sénégal, Bénin, Niger, RD Congo (Togo et Guinée absents de l'App Store) ; pas la France |
| Fiche | catégorie Éducation, 16+, gratuite, captures 1206×2622 (`store/ios/fr-FR/captures-1206x2622/`) |
| Déclarations faites | confidentialité publiée (5 types de données dont identifiant d'appareil), chiffrement standard (pas de France), dispositif médical : non, droits sur le contenu tiers (MSD), questions d'âge 2026 |
| Envoi des builds | workflow « Publication », case `envoyer_testflight` ; clé d'API d'équipe **Admin** (secrets `APP_STORE_CONNECT_*`) ; Push Notifications coché sur l'identifiant |
| À savoir | à partir d'avril 2027, compiler avec le SDK iOS 27 (Xcode 27) ; lignes « Chine continentale » de Conformité sans objet |

## Compte de démonstration
`demo.store@academy.africaresourcecentre.org`, cohorte à part DEMO-STORES (cours 225 et 229), code fixe dans le
paramètre système Odoo `arc_mobile_api.comptes_demo`. Saisi par Babacar dans les deux stores. Pays (Sénégal) et
métier (pharmacien) remplis le 25 déc. : l'écran « Ton profil » ne s'affiche plus pour les vérificateurs.

## Pages web (site ARC Academy)
/confidentialite, /suppression-compte, /aide — publiées.

## Ménage conseillé (Babacar)
Révoquer les clés d'API Apple inutilisées « GitHub ARC Academy » (XC88CU9KF2) et « github-publication » (88G4P94836),
si rien d'autre ne s'en sert.
