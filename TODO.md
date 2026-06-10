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

- [ ] Migration + modèle `User` : Devise, `username` (slug unique), `role` enum (`user`/`creator`/`admin`), avatar + bannière (Active Storage)
- [ ] Migration + modèle `Creation` : 1:1 avec User créateur, titre, descriptif, slug, `published_at`, bannière/logo/avatar, coloris, liens sociaux (bluesky/linkedin/mastodon/instagram/facebook)
- [ ] Migration + modèle `SocialLink` (websites/autres liens 0-n sur Creation)
- [ ] Migration + modèle `DonationWidget` (label, url, position)
- [ ] Migration + modèle `Content` : `api_video_id`, titre, descriptif, slug, durée, vignette, `status` enum (`uploading`/`processing`/`ready`/`published`/`disabled`), `published_at`, `views_count`
- [ ] Migration + modèle `Thematique` + association n-n avec Content (héritage des thématiques par défaut de la Création à la création du contenu)
- [ ] Migrations + modèles `Playlist` / `PlaylistItem` (visibilité publique/privée, position)
- [ ] Migration + modèle `WatchProgress` (unique par user+content, position en secondes)
- [ ] Migrations + modèles `Rail` / `RailItem` (référence polymorphe Content/Playlist, positions)
- [ ] Migration + modèle `AdminActionLog` (admin, action, cible polymorphe)
- [ ] Routing : `/:username`, `/c/:slug`, `/c/:slug/:content_slug` ; redirection profil créateur → page Création
- [ ] Seeds : 9 thématiques initiales (Alimentation, Énergie, Habitat, Mobilité, Nature & biodiversité, Économie & travail, Société, Cuisine, Voyages) + données de démo (admin, créateurs, contenus factices, rails)
- [ ] Tests modèles (validations, workflow de statut, unicités, héritage thématiques)

## M2 — Intégration api.video

- [ ] Compte sandbox api.video + clé API dans les credentials Rails (sandbox dev/staging, production en prod)
- [ ] Service `VideoProvider` : création vidéo, génération de delegated upload token, lecture métadonnées (durée, vignette), suppression
- [ ] Endpoint webhook (signature vérifiée) : `video.encoded` → statut `ready` + récupération durée/vignette
- [ ] Job de polling en fallback du webhook
- [ ] Partial player : vignette → clic → chargement du player api.video (pas d'autoplay), reprise à la position sauvegardée
- [ ] Tests : transitions de statut, webhook, VideoProvider (client mocké)

## M3 — Espace créateur

- [ ] Formulaire d'upload : métadonnées (titre, descriptif, vignette, thématiques) + upload direct navigateur → api.video (Stimulus + uploader JS, barre de progression)
- [ ] Liste « mes contenus » avec statuts + bouton **publier/dépublier** (statut `ready` ↔ `published`)
- [ ] Édition des métadonnées et de la vignette d'un contenu
- [ ] Personnalisation de l'univers : bannière, logo, coloris, liens sociaux, sites web, autres liens
- [ ] Gestion des widgets de dons (CRUD, ordre)
- [ ] Gestion des playlists publiques de la Création (création, ordre des contenus)
- [ ] Tableau de bord basique : vues par contenu, nombre de contenus publiés

## M4 — Front public

- [ ] Home : rails éditoriaux (vignettes avec indicateur de progression si connecté), liste des créateurs
- [ ] Bouton « Surprends-moi » : contenu publié au hasard (non vu si connecté)
- [ ] Page Création : univers personnalisé (coloris, bannière, logo, liens sociaux, dons, contenus par playlists — playlist unique non matérialisée)
- [ ] Page Contenu : entête/pied de la Création, vignette → player, durée, descriptif
- [ ] Partage : Bluesky, Mastodon (instance saisie), copie de lien, email
- [ ] Recherche full-text (contenus + créations) + page de résultats
- [ ] Responsive desktop + mobile ; lazy-loading et variants d'images

## M5 — Comptes, historique & playlists

- [ ] Profil public `/:username` : bannière, identifiant, image de profil, statut, playlists publiques
- [ ] Profil privé : édition (images, identifiant, email, mot de passe)
- [ ] Historique de visionnage + liste « en cours de lecture » (clic → reprise au timecode)
- [ ] WatchProgress : enregistrement throttlé depuis le player, indicateurs de progression sur toutes les vignettes
- [ ] Playlists utilisateur : CRUD, réordonner, publique/privée
- [ ] Popup « ajouter à une playlist » sur la page Contenu (Turbo frame, création à la volée)
- [ ] Suppression de compte (RGPD : purge WatchProgress, anonymisation)

## M6 — Backoffice admin

- [ ] Namespace `/admin` + contrôle d'accès (rôle admin)
- [ ] Gestion des créateurs : promotion d'un utilisateur (création de sa Creation), désactivation
- [ ] Attribution des rôles user/creator/admin
- [ ] Modération a posteriori : contenus récemment publiés, désactivation/réactivation avec motif
- [ ] CRUD thématiques
- [ ] Gestion des rails de la home (création, ordre, contenu des rails)
- [ ] Tableau de bord : utilisateurs, contenus publiés, vues totales, derniers contenus
- [ ] `AdminActionLog` sur toutes les actions sensibles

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
- [ ] Plan api.video de production
- [ ] Charte graphique définitive (remplace le thème sobre provisoire)
