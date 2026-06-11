# LE BULBE — Spécifications MVP

> Spécifications affinées à partir de `LE BULBE - Scope of Work.docx.md`.
> Stack retenue : **Ruby on Rails 8.x (monolithe)** + **sqlite** + **api.video** pour la vidéo.
> Ce document décrit le périmètre MVP strict ; tout le reste est listé en section [Hors périmètre MVP](#10-hors-périmètre-mvp-v2).

---

## 1. Objet & vision (résumé)

LE BULBE est une plateforme française de diffusion de contenus vidéo consacrés à la bifurcation écologique :

- éditorialisée, **sans publicité** ;
- **sobre** techniquement et environnementalement ;
- hébergée en France (OVHcloud visé) ;
- relation directe entre public, créateurs et structure porteuse.

Ce que LE BULBE **n'est pas** : un réseau social. Pas de likes, pas de recommandation algorithmique, pas de gamification de l'engagement, pas de maximisation du temps d'écran.

## 2. Décisions structurantes

| Sujet | Décision | Statut |
|---|---|---|
| Framework | Rails 8.x, monolithe, Hotwire (Turbo + Stimulus), importmap, vues server-rendered | Validé |
| Base de données | sqlite | Validé |
| Authentification | Devise | Validé |
| Vidéo (upload, transcodage, player) | api.video | Validé |
| Langue | Français uniquement (pas de couche i18n) | Validé |
| CSS | Tailwind via `tailwindcss-rails` | Hypothèse (facile à changer) |
| Backoffice admin | Contrôleurs/vues Rails « maison » sous `/admin` (pas d'Avo/Administrate — sobriété, pas de dépendance superflue) | Hypothèse |
| Recherche | `LIKE` sur titres/descriptifs (contenus + créations), pas de FTS5 | Validé (MVP, remplaçable) |
| Analytics | Compteur de vues interne minimal ; Matomo en v2 | Hypothèse |
| Reprise de lecture | Utilisateurs connectés uniquement (anonymes en v2) | Hypothèse |
| Déploiement | Kamal sur VPS OVHcloud | Hypothèse |
| Modération | **Publication directe** : le créateur publie lui-même ; modération a posteriori par les admins (désactivation possible) | Validé |
| Thématiques initiales | Alimentation, Énergie, Habitat, Mobilité, Nature & biodiversité, Économie & travail, Société, Cuisine, Voyages (ajustables en admin) | Validé |
| Identité visuelle | Pas de charte existante : design sobre provisoire (palette verte/neutre, polices système) en attendant un designer | Validé |
| Compte api.video | Sandbox (gratuit) pour le développement ; plan payant à choisir avant la mise en production | Validé |
| Nom de domaine | Pas encore décidé — l'app reste agnostique au domaine, configuration au déploiement (M7) | Validé |
| Bande passante créateur | Retirée du MVP — le tableau de bord créateur se limite aux vues et contenus publiés | Validé |
| Réseaux sociaux pied de page | Bluesky, Mastodon, Instagram + LinkedIn/Facebook/YouTube (URLs à fournir, configurables) | Validé |

## 3. Glossaire

- **Création** : équivalent d'une « chaîne » YouTube / d'une émission. Une Création = un compte utilisateur de type Créateur (relation 1:1). Sa page publique est l'univers personnalisé du créateur.
- **Contenu** : une vidéo (extensible plus tard à d'autres formes : son, article…).
- **Playlist** : ensemble **éditorialisé** (créé à la main) de contenus, ordonné. Publique ou privée. Tout utilisateur enregistré peut en créer.
- **Rail** : rangée éditoriale sur la page d'accueil, curatée par les admins.
- **Thématique** : catégorie de contenu gérée par les admins (cuisine, voyages…).
- *(v2)* **Collection** : ensemble de contenus généré dynamiquement par combinaison de filtres.
- *(v2)* **Coopté** : statut de confiance obtenu par cooptation d'autres utilisateurs cooptés (conditionne les commentaires).
- *(v2)* **Tranche** : segment timecodé à l'intérieur d'un contenu.

## 4. Rôles & permissions

| Action | Visiteur | Utilisateur enregistré | Créateur | Admin |
|---|:-:|:-:|:-:|:-:|
| Regarder les contenus publiés | ✅ | ✅ | ✅ | ✅ |
| Rechercher, « Surprends-moi », partager | ✅ | ✅ | ✅ | ✅ |
| Voir pages Création et profils publics | ✅ | ✅ | ✅ | ✅ |
| Créer un compte (facultatif) | ✅ | — | — | — |
| Historique + reprise de lecture | ❌ | ✅ | ✅ | ✅ |
| Créer/gérer ses playlists (publiques/privées) | ❌ | ✅ | ✅ | ✅ |
| Éditer son profil (avatar, bannière, identifiant) | ❌ | ✅ | ✅ | ✅ |
| Uploader des contenus + métadonnées | ❌ | ❌ | ✅ | ✅ |
| Personnaliser sa page Création (univers) | ❌ | ❌ | ✅ | ✅ |
| Widgets de dons / liens de financement externe | ❌ | ❌ | ✅ | ✅ |
| Tableau de bord créateur (vues, contenus) | ❌ | ❌ | ✅ | ✅ |
| Gérer créateurs, rôles, modération | ❌ | ❌ | ❌ | ✅ |
| Curater la home (rails), gérer thématiques | ❌ | ❌ | ❌ | ✅ |
| Consulter les indicateurs d'usage | ❌ | ❌ | tableau de bord propre | ✅ |

Le statut Créateur est **attribué par un admin** (pas d'auto-inscription créateur). Une personne menant plusieurs projets créatifs a autant de comptes Créateur que de projets.

## 5. Modèle de données

```
User 1──1 Creation 1──* Content *──* Thematique
User 1──* Playlist 1──* PlaylistItem *──1 Content
User 1──* WatchProgress *──1 Content
Rail 1──* RailItem (→ Content ou Playlist)
Creation 1──* SocialLink / DonationWidget
```

### User
- Devise : `email`, `encrypted_password`, recoverable, rememberable, validatable.
- `username` (slug unique, URL `lebulbe.media/:username`), `role` enum (`user` / `creator` / `admin`).
- Active Storage : `avatar`, `banner` (image d'illustration).
- Un User `creator` **a une** Creation (1:1, obligatoire).

### Creation
- `belongs_to :user` (rôle creator), unique.
- `title`, `description`, `slug` (URL `lebulbe.media/c/:slug`), `published_at` (peut être dans le futur → désactivation programmée).
- Active Storage : `banner` (image d'illustration), `logo`, `avatar`.
- Personnalisation d'univers : `primary_color`, `secondary_color` (coloris de page).
- Liens sociaux : `bluesky_url`, `linkedin_url`, `mastodon_url`, `instagram_url`, `facebook_url` (0/1 chacun) + `SocialLink` (type `website` / `other`, 0/n).
- Métadonnées « non étanches » (héritées par défaut par les contenus) : thématiques par défaut.

### Content
- `belongs_to :creation`.
- `api_video_id` (référence vidéo chez api.video), `title`, `description`, `duration_seconds`, `slug`.
- `thumbnail` : Active Storage (sinon vignette api.video par défaut).
- Workflow : `status` enum (`uploading` → `processing` → `ready` → `published` / `disabled`). Une fois l'encodage terminé (`ready`), le créateur publie lui-même (= le « activé/pas activé » du scope) ; un admin peut désactiver un contenu a posteriori.
- `published_at`, `views_count` (compteur interne simple).
- `has_and_belongs_to_many :thematiques` (1/n requis à la publication). À la création, pré-rempli avec les thématiques par défaut de la Création (héritage « non étanche » simplifié : copie à la création, surchargeable).

### Thematique
- `name`, `slug`. CRUD admin uniquement.

### Playlist / PlaylistItem
- Playlist : `belongs_to :user`, `title`, `visibility` enum (`public` / `private`).
- PlaylistItem : `belongs_to :playlist`, `belongs_to :content`, `position` (ordonnée).
- Les playlists publiques d'un créateur structurent sa page Création (si une seule playlist, elle n'est pas matérialisée visuellement).
- Les playlists publiques d'un utilisateur non-créateur sont visibles sur son profil public (partage de « pépites »).

### WatchProgress
- `user`, `content`, `position_seconds`, `duration_seconds`, `updated_at`. Unique par (user, content).
- Sert : historique de visionnage, reprise de lecture, indicateur « là où on en était » sur toutes les vignettes, liste « en cours de lecture » du profil privé, exclusion du « Surprends-moi ».

### Rail / RailItem
- Rail : `title`, `position`, `published` — rangées de la home, gérées par les admins.
- RailItem : `position` + référence polymorphe vers `Content` ou `Playlist`.

### DonationWidget
- `belongs_to :creation`, `label`, `url`, `position` (0/n). MVP = simples liens/boutons vers un financement externe (uTip, Tipeee, HelloAsso…) ; pas d'embed tiers (sobriété).

### AdminActionLog
- `admin (User)`, `action`, `target` (polymorphe), `created_at`. Journalisation des actions sensibles (attribution de rôle, modération, suppression).

## 6. Pages (MVP)

### 6.1 Home `/`
- **Entête** (commune à tout le site hors pages Création) : logo, menu — lien Événements (page statique placeholder), lien Concept (page statique), **moteur de recherche**, popup Compte (connexion si déconnecté / lien Profil si connecté), bouton **« Surprends-moi »** (ouvre un contenu publié au hasard, non encore vu si connecté).
- **Corps** : rails éditoriaux (curatés en admin) — vignettes de contenus avec indicateur de progression de lecture (si connecté) ; **liste des créateurs** (lien vers chaque page Création).
- **Pied de page** : liens réseaux sociaux Le Bulbe, liens légaux (mentions, confidentialité).

### 6.2 Page Création `/c/:slug` (univers personnalisé)
- Entête spécifique : bouton retour home Le Bulbe ; pied de page : réseaux sociaux de la Création.
- Corps customisé (coloris de la Création) : bannière, logo/avatar, descriptif, liens sociaux (0/1 par réseau), sites web et autres liens (0/n), widgets de dons (0/n).
- Liste des contenus organisés par playlists publiques du créateur (playlist unique non matérialisée) : vignette, titre, durée, descriptif au survol, indicateur de reprise de lecture.

### 6.3 Page Contenu `/c/:slug/:content_slug`
- Entête/pied de page : ceux de la Création parente.
- Vignette avec titre + descriptif → clic : le **player api.video** se charge en lieu et place de la vignette (pas d'autoplay, pas de chargement du player avant le clic — sobriété).
- Reprise à la position sauvegardée (si connecté) ; sauvegarde de la position via les événements du player (throttlée, ~10 s).
- **Partage** : Bluesky, Mastodon (saisie d'instance), copie de lien, email (`mailto:`).
- **Ajouter à une playlist** : popup (Turbo frame) listant les playlists de l'utilisateur + création d'une playlist à la volée. Connecté uniquement.

### 6.4 Page Profil `/:username`
- **Vue publique** (tout internet) : bannière, identifiant, image de profil, statut (utilisateur / créateur / admin), playlists publiques avec vignettes. Pour un créateur, `/:username` redirige vers sa page Création (la vue publique du profil d'un créateur **est** sa Création).
- **Vue privée** (l'utilisateur connecté sur son propre profil) :
  - liste des contenus **en cours de lecture** → clic : reprise au timecode ;
  - historique de visionnage ;
  - édition : image d'illustration, photo de profil, identifiant, email, mot de passe ;
  - gestion des playlists : créer, supprimer, réordonner, rendre publique/privée ;
  - suppression de compte (RGPD) : suppression définitive du compte (cascade sur playlists et historique de visionnage). Réservée aux comptes non-créateurs ; un compte créateur doit contacter l'équipe pour fermer son compte (évite la suppression accidentelle d'une Création publique et de ses vidéos api.video).
- **Blocs créateur supplémentaires** (espace créateur) :
  - **upload de contenu** + saisie des métadonnées (titre, descriptif, vignette, thématiques) ;
  - liste de ses contenus avec statut (en traitement / prêt / publié / désactivé) et **bouton publier/dépublier** ;
  - personnalisation de l'univers : bannière, logo, coloris, liens sociaux, sites web ;
  - gestion des widgets de dons ;
  - **tableau de bord basique** : nombre de vues par contenu, nombre de contenus publiés.

### 6.5 Authentification (Devise, en français)
- Inscription (email, mot de passe, username), connexion, déconnexion, mot de passe oublié. La création de compte est **facultative** pour regarder les contenus.

### 6.6 Backoffice admin `/admin`
- Tableau de bord : indicateurs essentiels (utilisateurs, contenus publiés, vues totales, derniers contenus publiés).
- **Créateurs** : promouvoir un utilisateur en créateur (crée sa Création), désactiver.
- **Rôles** : attribution user/creator/admin.
- **Modération a posteriori** : liste des contenus récemment publiés → **désactiver** un contenu (avec motif) ; réactiver.
- **Thématiques** : CRUD.
- **Home** : gestion des rails et de leur contenu (mise en avant).
- Toutes les actions sensibles journalisées (`AdminActionLog`).

> **Implémenté (M6)** — décisions de mise en œuvre :
> - Pas de colonne dédiée pour la « désactivation » d'un créateur : la
>   dépromotion (rôle `creator` → `user`/`admin`) dépublie sa Création
>   (`published_at = nil`), ce qui la masque du site public sans perdre de
>   données. Une re-promotion republie la Création existante (ou en crée une
>   si elle n'en avait pas).
> - Un admin ne peut pas changer son propre rôle (évite le verrouillage).
> - Le motif de désactivation d'un contenu n'est pas stocké sur `Content`
>   (pas de colonne dédiée) : il est conservé dans `AdminActionLog.metadata`
>   (JSON `{"reason": "..."}`).
> - La désactivation par un admin pose en revanche `Content.moderated_at` :
>   tant que ce marqueur est présent, le créateur ne peut pas republier le
>   contenu (seule la réactivation par un admin l'efface). Sans ce marqueur,
>   le statut `disabled` correspond à une dépublication volontaire du
>   créateur, librement réversible.
> - « Se connecter en tant que » : depuis la liste des utilisateurs, un admin
>   peut emprunter l'identité d'un utilisateur non-admin pour voir le site
>   comme lui (bandeau permanent + bouton « Revenir à mon compte »).
>   L'identité réelle reste en session ; début et fin d'usurpation sont
>   journalisés dans `AdminActionLog`. Impossible d'usurper un autre admin.
> - Les rails de la home acceptent des éléments `Content` (publié) ou
>   `Playlist` (visibilité publique), réordonnables indépendamment du rail
>   lui-même (↑/↓ sur les rails et sur leurs éléments).

## 7. Intégration api.video

- Gem `api.video` Ruby (`api_video`) côté serveur ; clé API en credentials Rails (`Rails.application.credentials.api_video`), environnement **sandbox** en dev/staging, **production** en prod.
- **Upload (espace créateur)** :
  1. le serveur crée l'objet vidéo chez api.video et génère un **delegated upload token** ;
  2. le navigateur uploade **directement** vers api.video (uploader JS progressif, gros fichiers sans transiter par notre serveur) ;
  3. statut local `uploading` → `processing` ;
  4. **webhook** api.video `video.encoding.quality.completed` / `video.encoded` → passage en `ready` + récupération durée et vignette par défaut ; le créateur publie ensuite lui-même. Fallback : job de polling.
- **Lecture** : player api.video (`player.api.video` embed ou SDK JS) chargé au clic sur la vignette. HLS adaptatif fourni par api.video (délivrance adaptée au device = case sobriété cochée).
- **Reprise** : `player.on('timeupdate')` throttlé → `POST /watch_progresses` ; `seek(position)` au chargement.
- **Vues** : incrément interne au premier `play` (pas de tracking tiers).
- **Vignette** : celle d'api.video par défaut, remplaçable par upload du créateur (poussée à api.video ou servie localement).
- **Abstraction** : un service `VideoProvider` (wrapper unique autour du client api.video) pour isoler le prestataire — l'abstraction multi-prestataires complète reste en v2.

## 8. Contraintes non fonctionnelles

### Sobriété
- Pas d'autoplay ; player chargé uniquement au clic.
- Pages server-rendered, JS minimal (Stimulus ciblé), pas de framework front.
- Images optimisées (variants Active Storage, lazy-loading), polices système.
- Pas de tracker tiers ; métriques internes minimales.
- Dépendances gems limitées au strict nécessaire.

### Sécurité & conformité
- Devise + politique de mots de passe par défaut ; autorisation par `role` vérifiée contrôleur + vue (before_action, pas de gem d'autorisation lourde pour 3 rôles).
- Journalisation des actions admin (`AdminActionLog`).
- RGPD : minimisation (email + username seulement), page de confidentialité, **suppression de compte** (purge des WatchProgress, anonymisation), pas de cookies tiers.
- Webhook api.video vérifié (signature/secret).

### Maintenabilité
- Code conventionnel Rails (« the Rails way »), testé sur les chemins critiques (modèles, workflow de publication, upload, reprise de lecture) avec Minitest ou RSpec.
- CI (lint RuboCop + tests) dès M0 ; déploiement reproductible via Kamal.

## 9. Découpage en tâches (MVP)

### M0 — Setup projet
- [ ] `rails new ...` (Rails 8.x), Tailwind, importmap, Hotwire.
- [ ] Devise installé + vues traduites en français ; locale par défaut `fr`.
- [ ] CI GitHub Actions : RuboCop + tests.
- [ ] Layout de base : entête (logo, menu, recherche, compte), pied de page.
- [ ] Pages statiques placeholder : Concept, Événements, mentions légales, confidentialité.

### M1 — Modèle & rôles
- [ ] Migrations + modèles : User (username, role), Creation, Content, Thematique, Playlist/PlaylistItem, WatchProgress, Rail/RailItem, SocialLink, DonationWidget, AdminActionLog.
- [ ] Routing : `/:username`, `/c/:slug`, `/c/:slug/:content_slug` (slugs, contraintes, redirection créateur → Création).
- [ ] Validations, workflow de statut Content, héritage des thématiques par défaut.
- [ ] Seeds : thématiques initiales (Alimentation, Énergie, Habitat, Mobilité, Nature & biodiversité, Économie & travail, Société, Cuisine, Voyages) + données de démo (créateurs, contenus factices, rails).
- [ ] Tests modèles.

### M2 — Intégration api.video
- [ ] Service `VideoProvider` (création vidéo, delegated token, lecture des métadonnées, suppression).
- [ ] Endpoint webhook (vérification de signature) → transitions `processing` → `pending_review`, récupération durée/vignette ; job de polling en fallback.
- [ ] Partial player (chargement au clic, reprise à la position).
- [ ] Credentials sandbox/production.
- [ ] Tests du workflow (webhook, transitions).

### M3 — Espace créateur
- [ ] Upload : formulaire métadonnées + upload direct navigateur → api.video (Stimulus + uploader api.video), barre de progression.
- [ ] Liste « mes contenus » avec statuts ; édition métadonnées et vignette.
- [ ] Personnalisation de l'univers : bannière, logo, coloris, liens sociaux, sites web, autres liens.
- [ ] Gestion des widgets de dons.
- [ ] Gestion des playlists publiques de la Création (création, ordre).
- [ ] Tableau de bord basique (vues par contenu, total contenus).

### M4 — Front public
- [ ] Home : rails éditoriaux, liste des créateurs, bouton « Surprends-moi ».
- [ ] Page Création : univers personnalisé complet (coloris, liens, dons, playlists de contenus).
- [ ] Page Contenu : vignette → player, partage (Bluesky, Mastodon, copie, email).
- [ ] Recherche : full-text sur titres/descriptifs des contenus et créations, page de résultats.
- [ ] Responsive desktop + mobile.

### M5 — Comptes, historique & playlists
- [ ] Profil public `/:username` (bannière, playlists publiques, statut).
- [ ] Profil privé : édition profil, historique, « en cours de lecture » avec reprise.
- [ ] WatchProgress : enregistrement depuis le player, indicateurs de progression sur toutes les vignettes.
- [ ] Playlists utilisateur : CRUD, visibilité, popup « ajouter à une playlist » (avec création à la volée).
- [ ] Suppression de compte (RGPD).

### M6 — Backoffice admin
- [ ] Namespace `/admin` + contrôle d'accès.
- [ ] Gestion créateurs (promotion → création de la Creation) et rôles.
- [ ] Modération a posteriori : liste des contenus récemment publiés, désactivation/réactivation avec motif.
- [ ] CRUD thématiques ; gestion des rails de la home.
- [ ] Tableau de bord indicateurs ; AdminActionLog sur toutes les actions sensibles.

### M7 — Finitions & mise en production
- [ ] Pages RGPD/légales finalisées.
- [ ] Revue sobriété (poids des pages, lazy-loading, variants images).
- [ ] Config Kamal + déploiement VPS OVHcloud (sqlite, stockage Active Storage, sauvegardes).
- [ ] Documentation d'exploitation (déploiement, credentials, webhook api.video).
- [ ] Recette complète des parcours : visiteur, utilisateur, créateur, admin.

Ordre de dépendance : M0 → M1 → M2 → (M3, M4 en parallèle) → M5 → M6 → M7.

## 10. Hors périmètre MVP (v2+)

- **Collections dynamiques** (filtres combinés : thématique, longueur, autorat, mot-clé, tonalité, tranche d'âge) — le modèle Content garde les champs nécessaires extensibles.
- **Commentaires + cooptation** (statut Coopté).
- **Tranches** (segments timecodés : personnage, punch-line, réaction, complément) et objets **Personnage**.
- **Mode réduction carbone / audio seulement** sur le player.
- Métadonnées **tonalité** et **tranche d'âge** (ajout simple au modèle quand les collections arrivent).
- Pages Événements et Concept riches (placeholders statiques en MVP).
- Matomo / analytics avancés ; reprise de lecture anonyme.
- Audio/podcasts, articles/blogs créateurs, indexation fine dans les vidéos.
- Abstraction multi-prestataires vidéo, stratégie CDN, optimisation avancée du player.
- Applications natives TV/mobile, fonctionnalités communautaires, monétisation publicitaire.

## 11. Questions ouvertes — réponses (2026-06-10)

Les 7 questions ouvertes ont été tranchées :

1. **Modération** → **publication directe** par les créateurs, modération a posteriori (désactivation par les admins).
2. **Thématiques** → liste initiale : Alimentation, Énergie, Habitat, Mobilité, Nature & biodiversité, Économie & travail, Société, Cuisine, Voyages. Modifiable en admin.
3. **Identité visuelle** → pas de charte existante : **design sobre provisoire** (palette verte/neutre, polices système), à remplacer par le travail d'un designer.
4. **api.video** → compte **sandbox** gratuit pour le développement ; choix du plan payant avant la mise en production.
5. **Nom de domaine** → **pas encore décidé**. L'application reste agnostique au domaine (URLs relatives, host configuré par variable d'environnement) ; tranché au plus tard en M7.
6. **Bande passante créateur** → **retirée du MVP** ; le tableau de bord se limite aux vues et au nombre de contenus publiés.
7. **Réseaux sociaux pied de page** → Bluesky, Mastodon, Instagram + LinkedIn/Facebook/YouTube. Liens configurables (settings), **URLs exactes à fournir** avant la mise en production.

### Points restants à fournir avant la mise en production (non bloquants pour le développement)
- URLs exactes des réseaux sociaux Le Bulbe (pied de page).
- Nom de domaine définitif.
- Plan api.video de production.
- Charte graphique définitive (un designer pourra remplacer le thème provisoire).
