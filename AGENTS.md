# PallTracker API — Instructions de développement

## 1. Instructions à consulter

Avant toute intervention, lire explicitement :

- `~/.codex/AGENTS.md`
- `/Users/yann/Developer/PallTracker/AGENTS.md`

Ne pas supposer que le fichier commun est automatiquement
chargé depuis le dossier parent.

Si la tâche concerne également le front-end, consulter :

`/Users/yann/Developer/PallTracker/palette-tracker-frontend/AGENTS.md`

## 2. Environnement technique

Ce dépôt contient l'API Ruby on Rails de PallTracker.

Technologies principales :

- Ruby.
- Ruby on Rails en mode API.
- Active Record.
- PostgreSQL.
- RSpec.
- Minitest.

Déterminer les versions de référence à partir de :

- `.ruby-version`
- `Gemfile`
- `Gemfile.lock`

Distinguer les versions déclarées, les versions verrouillées
et les versions réellement disponibles dans l'environnement.

Ne pas mettre à jour les dépendances, les fichiers de verrouillage
ou la version de Ruby sans nécessité liée à la mission.

## 3. Organisation du code

Respecter les responsabilités et conventions existantes.

### Modèles — app/models

Examiner les associations, validations, scopes, enums,
callbacks et méthodes métier avant de modifier un modèle.

Vérifier les conséquences sur les autres modèles,
les services, les contrôleurs et les données existantes.

### Contrôleurs — app/controllers

Examiner les actions, filtres, paramètres autorisés,
contrôles d'accès, recherches de ressources et réponses JSON.

Vérifier les comportements hérités d'ApplicationController
et les éventuelles exceptions déclarées dans les contrôleurs.

### Services — app/services

Examiner les services existants avant d'ajouter un traitement.

Les services identifiés comprennent notamment :

- DebtDashboardService
- NotifyDirectoryService
- PaletteRecordValidator

Vérifier leurs appelants réels et leurs effets de bord.

Ne pas supposer qu'un service est utilisé par le workflow
principal du seul fait de son existence.

Respecter les conventions d'appel existantes.

### Autres composants

Examiner selon les besoins :

- Les mailers.
- Les jobs.
- Les concerns.
- Les initializers.
- Les configurations applicatives.
- Les tâches et scripts existants.

Ne pas introduire de nouvelle couche architecturale
ou de nouvelle dépendance structurante sans validation.

## 4. Routes et contrats API

Utiliser `config/routes.rb` pour identifier les routes déclarées.

Pour chaque route concernée, vérifier également :

- L'existence du contrôleur et de l'action.
- Les filtres appliqués.
- Les paramètres attendus.
- Les paramètres effectivement autorisés.
- Les recherches de ressources.
- Les réponses et codes HTTP.
- Les appels correspondants dans le front-end.

La déclaration d'une route ne garantit pas son fonctionnement.

Porter une attention particulière aux contrats concernant :

- Les sessions.
- Les utilisateurs et les entreprises.
- Les relations et les annuaires.
- Les invitations.
- Les mouvements et leurs validations.
- Les dettes.
- Les notifications.
- Les espaces administratifs.

Vérifier les différences éventuelles entre les réponses
des actions index, show, create, update et validate.

Préserver les contrats existants sauf évolution explicitement
autorisée.

## 5. Authentification et autorisations

Commencer l'analyse par :

- `app/controllers/application_controller.rb`
- `app/controllers/sessions_controller.rb`
- `app/models/current.rb`
- Les configurations de session, cookies et CORS pertinentes.

Le mécanisme observé utilise notamment `session[:user_id]`,
`Current.user` et `current_user`.

Vérifier le mécanisme réellement exécuté avant toute évolution.

La présence de bibliothèques d'authentification dans le Gemfile
ne permet pas de déduire le mécanisme actif.

Distinguer :

- L'utilisateur authentifié.
- L'entreprise approuvée ou en attente.
- Le rôle de l'utilisateur.
- Le rôle métier de l'entreprise.
- Les privilèges d'administration.
- Les privilèges de super-administration.

Examiner les `before_action` et `skip_before_action`.

Pour toute recherche par identifiant, vérifier que l'utilisateur
peut effectivement consulter ou modifier la ressource.

Vérifier les accès aux ressources d'autres entreprises,
y compris pour les actions show, update, destroy et validate.

Ne pas faire confiance aux identifiants, rôles ou droits
transmis par le client sans contrôle côté serveur.

## 6. Validations et intégrité des données

Examiner conjointement :

- Les validations Active Record.
- Les paramètres autorisés.
- Les contraintes PostgreSQL.
- Les clés étrangères et les index.
- Les contraintes d'unicité.
- Les associations et suppressions dépendantes.
- Les callbacks et les effets de bord.

Vérifier les valeurs absentes, nulles, invalides, incohérentes
ou dupliquées selon les règles métier confirmées.

Ne pas confondre une validation de modèle avec une garantie
d'intégrité au niveau de la base.

Examiner les conséquences des méthodes contournant
les validations ou les callbacks avant de les utiliser.

## 7. Transactions et concurrence

Lorsqu'une opération métier implique plusieurs écritures
interdépendantes, déterminer les garanties d'atomicité requises.

Examiner notamment :

- La création d'un mouvement et de ses validations.
- La validation et le verrouillage d'un mouvement.
- Les invitations et leur acceptation.
- La création ou la suppression de relations.
- Les notifications associées.

Utiliser une transaction Active Record lorsque l'opération
doit réussir ou échouer dans son ensemble.

Vérifier le comportement en cas d'échec intermédiaire,
de requête répétée ou d'accès concurrent.

Identifier les effets externes qui ne peuvent pas être annulés
par une transaction de base de données.

Vérifier le moment approprié pour déclencher ces effets,
en tenant compte de la confirmation de la transaction.

## 8. Relations entre entreprises

Examiner les usages de UserConnection, CompanyDirectory,
DirectoryEntry et DirectoryInvitation lorsqu'ils sont présents.

Vérifier :

- Les modèles et associations.
- Les routes et contrôleurs.
- Les références dans les services et mailers.
- Les migrations et le schéma.
- Les tests et données de test.
- Les consommateurs dans le front-end.

Ne pas supprimer ou rétablir un ancien mécanisme sans avoir
analysé son historique, ses dépendances et la stratégie métier
validée.

## 9. Mouvements de palettes

Pour les évolutions de PaletteRecord, examiner notamment :

- PaletteRecordsController.
- PaletteRecord.
- PaletteRecordValidation.
- PaletteRecordValidator.
- NotifyDirectoryService.
- Les associations avec les entreprises et l'annuaire.

Vérifier la cohérence entre les acteurs sélectionnés,
les paramètres reçus et les associations enregistrées.

Distinguer :

- L'entreprise créatrice.
- L'utilisateur créateur.
- Les entreprises participantes.
- Les entrées d'annuaire.
- Les utilisateurs autorisés à valider.

Examiner les transitions de statut, les conditions d'édition,
les validations déjà réalisées et le verrouillage.

Ne pas déduire le workflow métier définitif des seules valeurs
d'un enum ou de l'ordre des méthodes existantes.

## 10. Dettes de palettes

Examiner conjointement :

- Les méthodes de calcul de PaletteRecord.
- DebtDashboardService.
- Les contrôleurs exposant des dettes.
- Les consommateurs et affichages du front-end.

Pour chaque calcul, identifier :

- La formule.
- Le rôle concerné.
- La contrepartie.
- Le sens de la dette.
- Les critères d'inclusion des mouvements.
- Le traitement des valeurs nulles, négatives ou nulles
  au sens numérique.
- Le regroupement et les totaux.

Toute évolution validée d'une formule doit être accompagnée
de cas de référence chiffrés et de tests adaptés.

## 11. Migrations et schéma PostgreSQL

Examiner les migrations pertinentes, le schéma versionné
et l'historique Git avant toute évolution structurelle.

Ne jamais modifier, supprimer, renommer, restaurer ou réécrire
une migration existante sans :

1. Analyser son historique Git.
2. Identifier ses dépendances.
3. Évaluer son éventuelle application dans les environnements.
4. Examiner les conséquences sur les données existantes.
5. Obtenir une autorisation explicite.

Lorsque l'état d'application d'une migration est inconnu,
le signaler sans faire d'hypothèse.

Pour une évolution d'un schéma déjà utilisé, privilégier
une nouvelle migration compatible et réversible lorsque
cela est possible.

Examiner les besoins de reprise de données, les contraintes,
les risques de perte de données et les possibilités de retour
arrière.

Ne pas modifier manuellement le schéma généré pour masquer
une incohérence avec les migrations.

Ne pas utiliser les opérations de réinitialisation de base
comme solution automatique à un problème de migration.

Vérifier l'environnement et l'autorisation avant toute
commande susceptible de modifier une base de données.

## 12. Tests

Deux structures de tests sont présentes dans le dépôt.

### RSpec

Examiner notamment :

- `spec/models/`
- `spec/requests/`
- `spec/mailers/`
- `spec/factories/`
- `spec/support/`
- `spec/rails_helper.rb`

### Minitest

Examiner notamment :

- `test/models/`
- `test/controllers/`
- `test/integration/`
- `test/mailers/`
- `test/fixtures/`
- `test/test_helper.rb`

Respecter le framework et les conventions des tests concernés.

Ne pas convertir globalement une suite vers l'autre.

Vérifier la pertinence des tests existants avant de considérer
qu'ils décrivent le comportement attendu.

Pour une évolution métier, couvrir selon le périmètre :

- Les cas valides et invalides.
- Les permissions.
- L'isolation entre entreprises.
- Les transitions de statut.
- Les calculs.
- Les échecs intermédiaires.
- Les risques de duplication et de régression.

Avant d'exécuter des tests Rails, vérifier l'environnement,
la base de test et les éventuelles préparations automatiques
du schéma.

## 13. Commandes de référence

Les commandes suivantes constituent des points de repère
issus des fichiers du dépôt ou des conventions des outils.

Leur présence ici ne certifie pas leur fonctionnement local.

### Développement

- `bin/dev` — démarrage du serveur Rails.
- `bin/rails routes` — inspection des routes après chargement
  de l'application.

### Tests

- `bundle exec rspec` — suite RSpec.
- `bundle exec rspec spec/requests/` — requêtes RSpec.
- `bin/rails test` — suite Minitest.

### Analyse statique

- `bin/rubocop -f github` — commande déclarée dans la CI.
- `bin/brakeman --no-pager` — commande déclarée dans la CI.

### Intégration continue

- `bin/rails db:test:prepare test` — commande déclarée
  dans la CI, susceptible de modifier la base de test.

Avant toute exécution, vérifier les dépendances, l'environnement,
les effets de bord et le périmètre autorisé.

Privilégier les contrôles ciblés avant les suites complètes.

Ne pas exécuter automatiquement un script de préparation
de l'environnement sans avoir examiné son contenu.

## 14. Configurations sensibles

Protéger notamment :

- Les fichiers `.env`.
- Les credentials Rails.
- Les clés de chiffrement.
- Les configurations de base de données.
- Les paramètres de session et de cookies.
- Les configurations de messagerie.
- Les secrets de déploiement.

Privilégier l'examen des noms de paramètres et des mécanismes
de configuration sans consulter les valeurs sensibles.

Ne pas journaliser de mots de passe, jetons, cookies,
identifiants de session ou données personnelles inutiles.