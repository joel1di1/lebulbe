# LE BULBE — Modèle de données (M1)

> Conception des tables avant écriture des migrations/modèles. Référence fonctionnelle : [SPECIFICATIONS.md](SPECIFICATIONS.md) §5.
> Base de données : **SQLite** (Rails 8 + Solid stack, choix de M0 confirmé). Slugs : gem **friendly_id**. Enums : colonnes **string**. Vues : table d'événements `content_views` + compteur dénormalisé.

```
User 1──1 Creation 1──* Content *──* Thematique (via content_thematiques)
User 1──* Playlist 1──* PlaylistItem *──1 Content
User 1──* WatchProgress *──1 Content
User 0──* ContentView *──1 Content
HomeRail 1──* HomeRailItem ──polymorphic──> Content | Playlist
Creation 1──* SocialLink
Creation 1──* DonationWidget
User 1──* AdminActionLog (en tant qu'admin) ──polymorphic──> target
```

---

## 1. `users`

Table Devise existante, complétée.

| Colonne | Type | Détails |
|---|---|---|
| `email` | string | (Devise, déjà présent) |
| `encrypted_password` | string | (Devise, déjà présent) |
| `username` | string | **nouveau**, unique, indexé. Choisi par l'utilisateur (pas de friendly_id : pas dérivé d'un titre). Format : `[a-z0-9_-]+`. URL publique : `lebulbe.media/:username`. |
| `role` | string (enum) | **nouveau**, défaut `"user"`, indexé. Valeurs : `user`, `creator`, `admin`. |

Active Storage (`has_one_attached`) : `avatar`, `banner`.

Associations : `has_one :creation` (pertinent seulement si `role = "creator"`).

Index :
- unique `users.email` (existant)
- unique `users.username` (nouveau)
- `users.role`

---

## 2. `creations`

| Colonne | Type | Détails |
|---|---|---|
| `user_id` | references | FK → `users`, **unique** (relation 1:1) |
| `title` | string | |
| `description` | text | |
| `slug` | string | friendly_id à partir de `title`, modules `:slugged` + `:history` |
| `published_at` | datetime, nullable | peut être dans le futur (désactivation programmée) |
| `primary_color` | string, nullable | code couleur hex |
| `secondary_color` | string, nullable | code couleur hex |
| `bluesky_url` | string, nullable | 0/1 |
| `linkedin_url` | string, nullable | 0/1 |
| `mastodon_url` | string, nullable | 0/1 |
| `instagram_url` | string, nullable | 0/1 |
| `facebook_url` | string, nullable | 0/1 |

Active Storage : `banner`, `logo`, `avatar`.

Associations : `belongs_to :user`, `has_many :contents`, `has_many :social_links`, `has_many :donation_widgets`.

Index :
- unique `creations.user_id`
- unique `creations.slug`

URL publique : `lebulbe.media/c/:slug`.

---

## 3. `social_links`

Sites web et « autres liens » (0/n), en plus des 5 réseaux sociaux 0/1 stockés directement sur `creations`.

| Colonne | Type | Détails |
|---|---|---|
| `creation_id` | references | FK → `creations` |
| `kind` | string (enum) | `website`, `other` |
| `label` | string, nullable | libellé affiché |
| `url` | string | |
| `position` | integer, défaut 0 | ordre d'affichage |

Index : `social_links.creation_id`.

---

## 4. `donation_widgets`

| Colonne | Type | Détails |
|---|---|---|
| `creation_id` | references | FK → `creations` |
| `label` | string | |
| `url` | string | |
| `position` | integer, défaut 0 | |

Index : `donation_widgets.creation_id`.

---

## 5. `thematiques`

| Colonne | Type | Détails |
|---|---|---|
| `name` | string | unique |
| `slug` | string | friendly_id à partir de `name`, module `:slugged` |

Index : unique `thematiques.name`, unique `thematiques.slug`.

Seed initial (9) : Alimentation, Énergie, Habitat, Mobilité, Nature & biodiversité, Économie & travail, Société, Cuisine, Voyages.

---

## 6. `contents`

| Colonne | Type | Détails |
|---|---|---|
| `creation_id` | references | FK → `creations`, indexé |
| `api_video_id` | string | identifiant vidéo chez api.video, unique, indexé |
| `title` | string | |
| `description` | text | |
| `slug` | string | friendly_id à partir de `title`, modules `:slugged` + `:scoped` (scope = `creation_id`) |
| `duration_seconds` | integer, nullable | rempli quand l'encodage est terminé |
| `status` | string (enum) | défaut `"uploading"`, indexé. Valeurs : `uploading`, `processing`, `ready`, `published`, `disabled` |
| `published_at` | datetime, nullable | renseigné au passage en `published` |
| `views_count` | integer, défaut 0 | dénormalisé, incrémenté à chaque `content_views` créée |
| `api_video_thumbnail_url` | string, nullable | vignette par défaut fournie par api.video |

Active Storage : `thumbnail` (optionnel, remplace la vignette api.video si fournie par le créateur).

Associations : `belongs_to :creation`, `has_many :content_thematiques`, `has_many :thematiques, through: :content_thematiques`, `has_many :playlist_items`, `has_many :watch_progresses`, `has_many :content_views`.

Index :
- `contents.creation_id`
- unique `contents.api_video_id`
- unique `[contents.creation_id, contents.slug]`
- `contents.status`

URL publique : `lebulbe.media/c/:creation_slug/:content_slug`.

**Workflow de statut** (mappe le « activé/pas activé » du scope) :
```
uploading → processing → ready → published ⇄ disabled
```
- `uploading`/`processing` : géré par M2 (intégration api.video, webhook).
- `ready` → `published` : action du créateur (« publier »).
- `published` → `disabled` : action d'un admin (modération a posteriori, avec motif dans `admin_action_logs.metadata`).
- `disabled` → `published` : réactivation par un admin.

> Champs **non inclus** (v2, voir SPECIFICATIONS.md §10) : `tonalite`, `tranche_age`.

---

## 7. `content_thematiques`

Table de jointure pour `has_many :through` (1/n thématiques par contenu, héritage simplifié des thématiques par défaut de la Création copiées à la création du contenu).

| Colonne | Type | Détails |
|---|---|---|
| `content_id` | references | FK → `contents` |
| `thematique_id` | references | FK → `thematiques` |

Index : unique `[content_id, thematique_id]`.

---

## 8. `playlists`

| Colonne | Type | Détails |
|---|---|---|
| `user_id` | references | FK → `users`, indexé |
| `title` | string | |
| `visibility` | string (enum) | défaut `"private"`, indexé. Valeurs : `public`, `private` |

Associations : `belongs_to :user`, `has_many :playlist_items`, `has_many :contents, through: :playlist_items`.

Index : `playlists.user_id`, `playlists.visibility`.

> Note : si un utilisateur (créateur ou non) n'a qu'une seule playlist publique, elle n'est pas matérialisée visuellement sur sa page (cf. §6.2/6.4 — logique de présentation, pas de colonne dédiée).

---

## 9. `playlist_items`

| Colonne | Type | Détails |
|---|---|---|
| `playlist_id` | references | FK → `playlists` |
| `content_id` | references | FK → `contents` |
| `position` | integer | ordre dans la playlist |

Index : unique `[playlist_id, content_id]`, `playlist_items.playlist_id` (pour le tri par position).

---

## 10. `watch_progresses`

Historique de visionnage + reprise de lecture.

| Colonne | Type | Détails |
|---|---|---|
| `user_id` | references | FK → `users` |
| `content_id` | references | FK → `contents` |
| `position_seconds` | integer, défaut 0 | position sauvegardée |
| `duration_seconds` | integer, nullable | durée totale au moment de la sauvegarde |

`updated_at` sert d'horodatage « dernier visionnage » (tri de l'historique et de « en cours de lecture »).

Index : unique `[user_id, content_id]`.

---

## 11. `content_views`

Table d'événements (une ligne par vue), permet des statistiques par période en v2 sans changer le modèle.

| Colonne | Type | Détails |
|---|---|---|
| `content_id` | references | FK → `contents`, indexé |
| `user_id` | references, nullable | FK → `users`, indexé. `null` = visiteur anonyme |

`created_at` = horodatage de la vue, indexé.

À la création d'une `ContentView`, `contents.views_count` est incrémenté (`increment!`).

Index : `content_views.content_id`, `content_views.user_id`, `content_views.created_at`.

---

## 12. `home_rails`

Rangées éditoriales de la page d'accueil, curatées en admin. Renommé depuis « Rail »/« RailItem » du scope pour éviter la confusion avec la constante Ruby `Rails`.

| Colonne | Type | Détails |
|---|---|---|
| `title` | string | |
| `position` | integer | ordre d'affichage sur la home |
| `published` | boolean, défaut true | |

Index : `home_rails.position`.

---

## 13. `home_rail_items`

| Colonne | Type | Détails |
|---|---|---|
| `home_rail_id` | references | FK → `home_rails` |
| `item_type` | string | polymorphe : `"Content"` ou `"Playlist"` |
| `item_id` | integer | |
| `position` | integer | ordre dans le rail |

Index : `home_rail_items.home_rail_id`, `[item_type, item_id]`.

---

## 14. `admin_action_logs`

Journalisation des actions sensibles (RGPD/sécurité, §8).

| Colonne | Type | Détails |
|---|---|---|
| `admin_id` | references | FK → `users` (l'admin auteur de l'action) |
| `action` | string | ex. `"promote_to_creator"`, `"assign_role"`, `"disable_content"`, `"reactivate_content"` |
| `target_type` | string | polymorphe |
| `target_id` | integer | polymorphe |
| `metadata` | text (JSON) | détails libres, ex. motif de désactivation |

`created_at` = horodatage de l'action (logs immuables).

Index : `admin_action_logs.admin_id`, `[target_type, target_id]`, `admin_action_logs.created_at`.

---

## 15. `friendly_id_slugs`

Table générée automatiquement par le générateur de migration `friendly_id` (module `:history`), partagée par tous les modèles slugués avec historique (`Creation`, `Content`).

| Colonne | Type | Détails |
|---|---|---|
| `slug` | string | indexé |
| `sluggable_type` | string | ex. `"Creation"`, `"Content"` |
| `sluggable_id` | integer | |
| `scope` | string, nullable | utilisé pour les slugs scopés (Content → `creation_id`) |
| `created_at` | datetime | |

Index : unique `[slug, sluggable_type, scope]`.

---

## Conventions

### Slugs (friendly_id)

| Modèle | Source | Modules | Scope |
|---|---|---|---|
| `Creation` | `title` | `:slugged`, `:history` | — |
| `Content` | `title` | `:slugged`, `:scoped` | `creation_id` |
| `Thematique` | `name` | `:slugged` | — |
| `User` | `username` (saisi, pas dérivé) | aucun (colonne directe) | — |

**Convention de redirection** : si `Creation.friendly.find(params[:slug])` (ou `Content`) résout via un slug historique (présent dans `friendly_id_slugs` mais différent du `slug` actuel), le contrôleur effectue une **redirection 301 vers le slug courant** (`@creation.slug`). On ne sert jamais une page sous une URL obsolète — évite le contenu dupliqué et garantit des URLs canoniques.

Exemples : voir réponses précédentes (`un-cafe-decroissant`, `pourquoi-decroitre`, `nature-biodiversite`).

### Enums (colonnes string)

| Modèle | Colonne | Valeurs |
|---|---|---|
| `User` | `role` | `user`, `creator`, `admin` |
| `Content` | `status` | `uploading`, `processing`, `ready`, `published`, `disabled` |
| `Playlist` | `visibility` | `public`, `private` |
| `SocialLink` | `kind` | `website`, `other` |

### Vues (`content_views` + compteur)

- `content_views` : une ligne par vue (incrément au premier `play`, cf. SPECIFICATIONS.md §7).
- `contents.views_count` : compteur dénormalisé, incrémenté à la création d'une `ContentView` — lecture rapide pour le tableau de bord créateur et les tris.
- Permet en v2 des statistiques par période (`content_views.created_at`) sans migration supplémentaire.

---

## Récapitulatif des index

| Table | Index |
|---|---|
| `users` | unique `email` (existant), unique `username`, `role` |
| `creations` | unique `user_id`, unique `slug` |
| `social_links` | `creation_id` |
| `donation_widgets` | `creation_id` |
| `thematiques` | unique `name`, unique `slug` |
| `contents` | `creation_id`, unique `api_video_id`, unique `[creation_id, slug]`, `status` |
| `content_thematiques` | unique `[content_id, thematique_id]` |
| `playlists` | `user_id`, `visibility` |
| `playlist_items` | unique `[playlist_id, content_id]`, `playlist_id` |
| `watch_progresses` | unique `[user_id, content_id]` |
| `content_views` | `content_id`, `user_id`, `created_at` |
| `home_rails` | `position` |
| `home_rail_items` | `home_rail_id`, `[item_type, item_id]` |
| `admin_action_logs` | `admin_id`, `[target_type, target_id]`, `created_at` |
| `friendly_id_slugs` | unique `[slug, sluggable_type, scope]` |

---

## Vérification croisée avec SPECIFICATIONS.md

- §5 (Modèle de données) : tous les objets (User, Creation, SocialLink, DonationWidget, Content, Thematique, Playlist/PlaylistItem, WatchProgress, Rail/RailItem → HomeRail/HomeRailItem) ont une table.
- §6.1 Home : `home_rails`/`home_rail_items` (rails), `creations` (liste créateurs), `watch_progresses` (indicateurs de progression), `content_views`/random (Surprends-moi).
- §6.2 Page Création : `creations` (univers), `social_links`, `donation_widgets`, `playlists`/`playlist_items` (playlists publiques).
- §6.3 Page Contenu : `contents` (vignette/player), `playlist_items` (popup ajout playlist), `watch_progresses` (reprise).
- §6.4 Page Profil : `playlists` publiques (vue publique), `watch_progresses` (en cours de lecture, vue privée), `contents`/`content_views` (tableau de bord créateur).
- §6.6 Admin : `users.role` + `creations` (gestion créateurs), `contents.status` + `admin_action_logs` (modération a posteriori), `thematiques` (CRUD), `home_rails`/`home_rail_items` (curation home).
- §10 (hors périmètre) : aucune table pour collections dynamiques, commentaires/cooptation, tranches/personnages, tonalité/tranche d'âge.

## Prochaine étape

Écriture des migrations et modèles (suite de M1) à partir de ce document : ajout du gem `friendly_id`, migration d'ajout de colonnes sur `users`, puis une migration par table ci-dessus, modèles avec associations/validations/enums, et seeds des thématiques.
