# LE BULBE

LE BULBE est une plateforme française de diffusion de contenus vidéo consacrés à la bifurcation écologique : éditorialisée, sans publicité, sobre techniquement, avec une relation directe entre public, créateurs et structure porteuse.

Voir [`SPECIFICATIONS.md`](SPECIFICATIONS.md) pour les spécifications fonctionnelles détaillées, [`DATA_MODEL.md`](DATA_MODEL.md) pour le modèle de données et [`TODO.md`](TODO.md) pour le suivi des tâches.

## Stack technique

- Ruby 3.4.9 / Rails 8.1 (monolithe, server-rendered)
- Hotwire (Turbo + Stimulus), importmap, Tailwind CSS
- SQLite (Solid Cache / Solid Queue / Solid Cable)
- Devise pour l'authentification
- [api.video](https://api.video) pour l'hébergement et la lecture vidéo
- Déploiement via [Kamal](https://kamal-deploy.org) sur VPS OVHcloud

## Mise en route

```bash
bin/setup
```

Ce script installe les dépendances, prépare la base de données et lance le serveur de développement (équivalent à `bundle install && bin/rails db:prepare && bin/dev`).

Le serveur de développement (`bin/dev`) lance en parallèle :
- `bin/rails server`
- `bin/rails tailwindcss:watch`

L'application est alors disponible sur http://localhost:3000.

## Configuration

Les identifiants sensibles (clé api.video, etc.) sont stockés dans les credentials chiffrées de Rails :

```bash
bin/rails credentials:edit
```

En développement, l'environnement api.video utilisé est le compte **sandbox** (gratuit) ; un plan de production est nécessaire avant la mise en ligne (voir [`SPECIFICATIONS.md`](SPECIFICATIONS.md#11-questions-ouvertes--réponses-2026-06-10)).

## Tests

```bash
bin/rails db:test:prepare
bundle exec rspec
```

## Lint & sécurité

```bash
bin/rubocop
bin/brakeman
bin/bundler-audit
bin/importmap audit
```

Ces vérifications sont exécutées en CI sur chaque pull request et sur `main` (voir [`.github/workflows/ci.yml`](.github/workflows/ci.yml)).

## Déploiement

Déploiement via Kamal (voir [`config/deploy.yml`](config/deploy.yml)) :

```bash
bin/kamal deploy
```

Les secrets de déploiement (registre Docker, `RAILS_MASTER_KEY`) sont fournis via `.env.deploy` (non versionné) et `.kamal/secrets`.
