# LE BULBE — TODO MVP

> Suivi d'avancement du développement. Source de vérité fonctionnelle : [SPECIFICATIONS.md](SPECIFICATIONS.md).
> Cocher les cases au fil de l'eau ; ne pas commencer un milestone tant que ses dépendances ne sont pas terminées.
>
> Ordre de dépendance : **M0 → M1 → M2 → (M3 ∥ M4) → M5 → M6 → M7**

## M0 — Setup projet

- [x] Générer l'app : importmap, Hotwire (Turbo + Stimulus), tailwindcss, sqlite
- [x] installer et configurer les gems :
    rspec, rspec-its, rubocop, simple_form (+ devise-i18n, slim-rails, factory_bot_rails, faker)
- [x] Installer Devise + générer les vues, tout traduire en français (locale par défaut `fr`, fuseau Europe/Paris)
- [x] CI GitHub Actions : RuboCop + tests + brakeman
- [x] Layout de base : entête (logo provisoire, menu, recherche, popup compte), pied de page (réseaux sociaux Le Bulbe configurables, liens légaux)
- [x] Pages statiques placeholder : Concept, Événements, mentions légales, politique de confidentialité

## M1 — Modèle de données & rôles

- [x] Migration + modèle `User` : Devise, `username` (slug unique), `role` enum (`user`/`creator`/`admin`), avatar + bannière (Active Storage)
- [x] Migration + modèle `Creation` : 1:1 avec User créateur, titre, descriptif, slug, `published_at`, bannière/logo/avatar, coloris, liens sociaux (bluesky/linkedin/mastodon/instagram/facebook)
- [x] Migration + modèle `SocialLink` (websites/autres liens 0-n sur Creation)
- [x] Migration + modèle `DonationWidget` (label, url, position)
- [x] Migration + modèle `Content` : `api_video_id`, titre, descriptif, slug, durée, vignette, `status` enum (`uploading`/`processing`/`ready`/`published`/`disabled`), `published_at`, `views_count`
- [x] Migration + modèle `Thematique` + association n-n avec Content (héritage des thématiques par défaut de la Création à la création du contenu)
- [x] Migrations + modèles `Playlist` / `PlaylistItem` (visibilité publique/privée, position)
- [x] Migration + modèle `WatchProgress` (unique par user+content, position en secondes)
- [x] Migrations + modèles `Rail` / `RailItem` (référence polymorphe Content/Playlist, positions)
- [x] Migration + modèle `AdminActionLog` (admin, action, cible polymorphe)
- [x] Routing : `/:username`, `/c/:slug`, `/c/:slug/:content_slug` ; redirection profil créateur → page Création
- [x] Seeds : 9 thématiques initiales (Alimentation, Énergie, Habitat, Mobilité, Nature & biodiversité, Économie & travail, Société, Cuisine, Voyages) + données de démo (admin, créateurs, contenus factices, rails)
- [x] Tests modèles (validations, workflow de statut, unicités, héritage thématiques)

## M2 — Intégration api.video

- [x] Clé API + secret de signature webhook dans les credentials Rails (`api_video.api_key`, `api_video.webhook_signature_secret`) — placeholders à remplacer par les vraies valeurs du compte sandbox (cf. § « À fournir »)
- [x] Service `VideoProvider` : création vidéo, génération de delegated upload token, lecture métadonnées (durée, vignette), suppression
- [x] Endpoint webhook (signature HMAC vérifiée) : encodage terminé → statut `ready` + récupération durée/vignette
- [x] Job de polling en fallback du webhook (`PollVideoStatusJob`)
- [x] Partial player : vignette → clic → chargement du player api.video (pas d'autoplay), reprise à la position sauvegardée
- [x] Tests : transitions de statut, webhook, VideoProvider et job de polling (client mocké via WebMock)

## M3 — Espace créateur

- [x] Formulaire d'upload : métadonnées (titre, descriptif, vignette, thématiques) + upload direct navigateur → api.video (Stimulus + uploader JS, barre de progression)
- [x] Liste « mes contenus » avec statuts + bouton **publier/dépublier** (statut `ready` ↔ `published`)
- [x] Édition des métadonnées et de la vignette d'un contenu
- [x] Personnalisation de l'univers : bannière, logo, coloris, liens sociaux, sites web, autres liens
- [x] Gestion des widgets de dons (CRUD, ordre)
- [x] Gestion des playlists publiques de la Création (création, ordre des contenus)
- [x] Tableau de bord basique : vues par contenu, nombre de contenus publiés

## M4 — Front public

- [x] Home : rails éditoriaux (vignettes avec indicateur de progression si connecté), liste des créateurs
- [x] Bouton « Surprends-moi » : contenu publié au hasard (non vu si connecté)
- [x] Page Création : univers personnalisé (coloris, bannière, logo, liens sociaux, dons, contenus par playlists — playlist unique non matérialisée)
- [x] Page Contenu : entête/pied de la Création, vignette → player, durée, descriptif
- [x] Partage : Bluesky, Mastodon (instance saisie), copie de lien, email
- [x] Recherche full-text (contenus + créations) + page de résultats
- [x] Responsive desktop + mobile ; lazy-loading et variants d'images

## M5 — Comptes, historique & playlists

- [x] Profil public `/:username` : bannière, identifiant, image de profil, statut, playlists publiques
- [x] Profil privé : édition (images, identifiant, email, mot de passe)
- [x] Historique de visionnage + liste « en cours de lecture » (clic → reprise au timecode)
- [x] WatchProgress : enregistrement throttlé depuis le player, indicateurs de progression sur toutes les vignettes
- [x] Playlists utilisateur : CRUD, réordonner, publique/privée (déjà livré en M3 via `/mes-playlists`)
- [x] Popup « ajouter à une playlist » sur la page Contenu (Turbo frame, création à la volée)
- [x] Suppression de compte (RGPD) : suppression définitive pour les comptes non-créateurs (cascade playlists/historique déjà en place) ; les comptes créateurs ne peuvent pas s'auto-supprimer (doivent contacter l'équipe), pour éviter la suppression accidentelle d'une Création publique et de ses vidéos api.video

## M6 — Backoffice admin

- [x] Namespace `/admin` + contrôle d'accès (rôle admin)
- [x] Gestion des créateurs : promotion d'un utilisateur (création de sa Creation), désactivation
- [x] Attribution des rôles user/creator/admin
- [x] Modération a posteriori : contenus récemment publiés, désactivation/réactivation avec motif
- [x] CRUD thématiques
- [x] Gestion des rails de la home (création, ordre, contenu des rails)
- [x] Tableau de bord : utilisateurs, contenus publiés, vues totales, derniers contenus
- [x] « Se connecter en tant que » : usurpation d'identité par un admin (bandeau + retour à son compte, journalisée)
- [x] `AdminActionLog` sur toutes les actions sensibles

## M7 — Finitions & mise en production

- [ ] Pages RGPD/légales finalisées
- [ ] Revue sobriété : poids des pages, lazy-loading, variants images, JS minimal
- [ ] Config Kamal + déploiement VPS OVHcloud stockage Active Storage, sauvegardes)
- [ ] Passage api.video en plan production + webhook en HTTPS public
- [ ] Documentation d'exploitation (déploiement, credentials, webhook, sauvegardes/restauration)
- [ ] Recette complète des 4 parcours : visiteur, utilisateur, créateur, admin

## À fournir par le porteur de projet (non bloquant)

- [ ] URLs exactes des réseaux sociaux Le Bulbe (pied de page)
- [ ] Nom de domaine définitif
- [ ] Compte sandbox api.video : remplacer les placeholders `api_video.api_key` et `api_video.webhook_signature_secret` dans les credentials Rails par les vraies valeurs (clé API + secret du webhook créé sur le compte sandbox, événements d'encodage)
- [ ] Plan api.video de production
- [ ] Charte graphique définitive (remplace le thème sobre provisoire)
