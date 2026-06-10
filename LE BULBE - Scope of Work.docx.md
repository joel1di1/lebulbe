# **LE BULBE \- Scope of Work**

**[Objet du document	3](#objet-du-document)**

[**Vision du projet	3**](#vision-du-projet)

[**Enjeux pour l’équipe technique	4**](#enjeux-pour-l’équipe-technique)

[**Positionnement architecture	4**](#positionnement-architecture)

[Pourquoi ne pas partir d’un CMS	4](#pourquoi-ne-pas-partir-d’un-cms)

[Principe retenu	5](#principe-retenu)

[**Hypothèses techniques structurantes	5**](#hypothèses-techniques-structurantes)

[Hébergement et souveraineté	5](#hébergement-et-souveraineté)

[Vidéo et transcodage	6](#vidéo-et-transcodage)

[Stack applicative cible	6](#stack-applicative-cible)

[**Périmètre fonctionnel — plateforme a minima	7**](#périmètre-fonctionnel-—-plateforme-a-minima)

[Côté public	7](#côté-public)

[Côté créateurs	7](#côté-créateurs)

[Côté administration	8](#côté-administration)

[**Périmètre fonctionnel — plateforme cible idéale	8**](#périmètre-fonctionnel-—-plateforme-cible-idéale)

[Extensions produit	8](#extensions-produit)

[Extensions techniques	9](#extensions-techniques)

[**Objets métier à concevoir	9**](#objets-métier-à-concevoir)

[**Contraintes non fonctionnelles	10**](#contraintes-non-fonctionnelles)

[Sobriété	10](#sobriété)

[Maintenabilité	10](#maintenabilité)

[Sécurité et conformité	11](#sécurité-et-conformité)

[**Ce qui n’est pas prioritaire	11**](#ce-qui-n’est-pas-prioritaire)

[**Organisation de l’équipe cible	11**](#organisation-de-l’équipe-cible)

[**Méthode de travail attendue	12**](#méthode-de-travail-attendue)

[**Livrables attendus de l’équipe technique	13**](#livrables-attendus-de-l’équipe-technique)

[**Questions ouvertes à traiter dans la phase de cadrage	13**](#questions-ouvertes-à-traiter-dans-la-phase-de-cadrage)

[**Ce que rejoindre LE BULBE signifie pour une équipe de développement	14**](#ce-que-rejoindre-le-bulbe-signifie-pour-une-équipe-de-développement)

[**Spécifications concrètes	14**](#spécifications-concrètes)

[Glossaire	14](#glossaire)

[Grands principes	15](#grands-principes)

[Home	16](#home)

[Page Création (vue publique \- univers personnalisé)	17](#page-création-\(vue-publique---univers-personnalisé\))

[Page Contenu	18](#page-contenu)

[Page Profil	19](#page-profil)

[Structure de données (ascendants et descendants)	20](#structure-de-données-\(ascendants-et-descendants\))

[Hiérarchie	20](#hiérarchie)

[Objets indépendants	23](#objets-indépendants)

# 

# **Objet du document** {#objet-du-document}

Ce document définit le périmètre fonctionnel, technique et opérationnel du projet **LE BULBE**, plateforme française de diffusion de contenus vidéo et audio consacrés à la bifurcation écologique. Il est destiné à des développeurs, architectes, designers produit, partenaires techniques et prestataires susceptibles de rejoindre le projet.

Le présent document a pour but de clarifier :

* la vision produit ;

* le périmètre fonctionnel de la plateforme ;

* le socle technique attendu ;

* les choix d’architecture structurants ;

* ce qui relève d’une version « a minima » et ce qui relève de la cible idéale ;

* les compétences à réunir pour mener le projet.

La vision initiale du projet repose sur une plateforme éditorialisée, sans publicité, écoresponsable, hébergée en France ou a minima en Europe, et permettant à des créateurs engagés de diffuser leurs contenus dans un cadre cohérent avec leurs valeurs.

# **Vision du projet** {#vision-du-projet}

LE BULBE a vocation à devenir un « YouTube-like » français, centré sur des contenus de qualité liés aux enjeux écologiques, mais sans reproduire les logiques d’industrialisation de l’attention qui structurent les grandes plateformes publicitaires.

La proposition de valeur repose sur plusieurs piliers :

* une ligne éditoriale forte ;

* l’absence de publicité dans l’expérience de visionnage ;

* une plateforme plus sobre sur le plan technique et environnemental ;

* un hébergement souverain, avec préférence pour la France ;

* une relation plus directe entre public, créateurs et structure porteuse.

LE BULBE n’est pas conçu comme un réseau social. Le projet ne cherche pas à maximiser le temps d’écran, ni à reproduire les mécaniques de commentaires, likes, recommandations toxiques ou gamification de l’engagement.

# **Enjeux pour l’équipe technique** {#enjeux-pour-l’équipe-technique}

L’équipe technique ne rejoint pas un simple projet de site média, mais la construction d’une plateforme propriétaire de diffusion, de gestion de catalogue, de relation créateurs et d’administration éditoriale.

Le besoin est double :

1. livrer rapidement une plateforme exploitable ;

2. construire une architecture suffisamment saine pour évoluer vers une plateforme multi-créateurs, sobre, maintenable et souveraine.

Le projet part d’un existant partiel :

* une version de production historique basée sur nginx / MariaDB / PHP ;

* un prototype de nouvelle génération en Node.js / TypeScript / Vue / MongoDB ;

* un document d’infrastructure décrivant les attentes de la version next 3.5 et les évolutions 4.0.

# **Positionnement architecture** {#positionnement-architecture}

## **Pourquoi ne pas partir d’un CMS** {#pourquoi-ne-pas-partir-d’un-cms}

Le projet ne doit pas être conçu comme un simple site éditorial enrichi, mais comme une plateforme applicative. Un CMS traditionnel répond mal à plusieurs besoins structurants du projet : gestion fine des workflows vidéo, backoffice multi-profils, univers créateurs, statistiques métier, logique de catalogue, intégration de services de transcodage, pilotage de la bande passante, et évolutivité produit.

Un CMS impose souvent un modèle de données et un cycle d’évolution pensés d’abord pour la publication de pages, d’articles et de contenus marketing. LE BULBE a besoin d’un backend métier capable de piloter des objets tels que vidéo, collection, playlist, contenu, créateur, univers, droits, playlists, historique de lecture, métriques techniques et règles d’éditorialisation.

L’usage d’un CMS tend aussi à produire de la dette technique dès que l’on sort du périmètre standard. Dans ce projet, les fonctions clés ne sont pas accessoires : elles sont au cœur du produit. Le bon choix est donc un backend sur mesure, modulaire, documenté et exposé par API.

## **Principe retenu** {#principe-retenu}

Le projet doit s’appuyer sur un **backend propriétaire** développé spécifiquement pour LE BULBE, avec une séparation claire entre :

* front public ;

* backoffice éditorial / administration ;

* espace utilisateur logué et créateur ;

* services métier ;

* intégrations tierces.

L’objectif n’est pas de réinventer la roue. La stratégie consiste au contraire à garder la maîtrise du produit et des données, tout en externalisant les briques commoditisées à forte complexité ou forte intensité d’exploitation, notamment le transcodage vidéo et une partie de la chaîne de diffusion.

# **Hypothèses techniques structurantes** {#hypothèses-techniques-structurantes}

## **Hébergement et souveraineté** {#hébergement-et-souveraineté}

Le cadre de départ est un hébergement français, avec une préférence pour OVHcloud, et une possibilité ouverte à Scaleway selon les arbitrages à venir. Cette exigence est cohérente avec la volonté de souveraineté numérique et avec les principes déjà posés dans les documents existants.

La plateforme devra être conçue pour tourner dans un environnement cloud ou VPS français, avec une trajectoire possible vers une architecture plus industrialisée à mesure de la montée en charge.

## **Vidéo et transcodage** {#vidéo-et-transcodage}

Le projet ne prévoit pas de développer en interne une chaîne complète de transcodage vidéo. Le principe retenu est de s’appuyer sur une solution SaaS spécialisée pour l’encodage, le packaging et la délivrance vidéo, afin de réduire le risque, le délai de mise en œuvre et la charge d’exploitation.

L’hypothèse de travail est l’utilisation de la technologie api.video dans l’écosystème OVH, si cette possibilité se confirme dans le cadre du rapprochement industriel mentionné par le porteur du projet. Le produit devra donc être pensé avec une couche d’intégration abstraite, permettant d’échanger avec un prestataire de vidéo via API plutôt que de coder une usine de transcodage maison.

## **Stack applicative cible** {#stack-applicative-cible}

Le socle déjà amorcé en version next 3.5 constitue une base cohérente pour la suite :

* Node.js pour les API ;

* TypeScript pour la robustesse et la maintenabilité ;

* Vue.js côté front ;

* une base de données orientée documents ou relationnelle selon l’arbitrage final ;

* Nginx ou équivalent en frontal ;

* Matomo ou équivalent pour l’analytics sobre et maîtrisé.

Le choix définitif de la base de données pourra être réévalué en fonction du modèle de données final. En revanche, le besoin d’une architecture API-first, typed, testable et déployable en continu est déjà clair au vu des usages visés.

# **Périmètre fonctionnel — plateforme a minima** {#périmètre-fonctionnel-—-plateforme-a-minima}

La version a minima doit permettre de lancer une plateforme crédible, démontrable, administrable et présentable à des financeurs, partenaires et premiers créateurs.

## **Côté public** {#côté-public}

La version a minima devra inclure :

* une page d’accueil éditorialisée ;

* des rails ou collections thématiques ;

* des fiches vidéo ;

* la lecture vidéo fluide sur desktop et mobile ;

* un player intégré ;

* le partage de contenus ;

* la reprise de lecture / continue watching ;

* la création de compte facultative ;

* un historique de visionnage pour les utilisateurs connectés ;

* la création et gestion de playlists simples.

## **Côté créateurs** {#côté-créateurs}

La version a minima devra inclure :

* un espace créateur sécurisé ;

* l’upload ou l’ingestion d’un contenu vidéo via le prestataire vidéo ;

* la saisie des métadonnées de base (titre, descriptif, durée, catégorie, vignette);

* l’affectation à une structure simple de catalogue ;

* une page ou univers créateur ;

* des liens vers les réseaux du créateur ;

* un tableau de bord basique (vues, contenus publiés, consommation de bande passante si disponible) ;

* un mécanisme simple de lien vers un financement direct externe.

## **Côté administration** {#côté-administration}

La version a minima devra inclure :

* un back-office administrateur ;

* la gestion des créateurs ;

* la gestion des droits ;

* la modération éditoriale des contenus ;

* la mise en avant sur la page d’accueil et les rails ;

* la gestion des catégories, thématiques ou univers ;

* la consultation d’indicateurs d’usage essentiels.

# **Périmètre fonctionnel — plateforme cible idéale** {#périmètre-fonctionnel-—-plateforme-cible-idéale}

La plateforme idéale étend la version a minima sans en changer la philosophie.

## **Extensions produit** {#extensions-produit}

La cible idéale inclut :

* gestion avancée des univers créateurs ;

* structure éditoriale complète créateur / playlist / collection / contenu ;

* audio et podcasts intégrés ;

* articles ou blogs créateurs ;

* accessibilité renforcée des contenus ;

* statistiques plus fines ;

* meilleure personnalisation éditoriale ;

* règles d’exposition des contenus plus avancées ;

* interfaces plus abouties pour les partenaires et administrateurs ;

* indexation fine à l’intérieur des vidéos.

## **Extensions techniques** {#extensions-techniques}

La cible idéale peut inclure, selon budget et calendrier :

* abstraction multi-prestataires vidéo ;

* stratégie de CDN ;

* optimisation avancée du player ;

* optimisation des profils de délivrance selon device et réseau ;

* mécanismes de pilotage de consommation technique ;

* outils de mesure de sobriété ;

* pipelines de déploiement et d’observabilité industrialisés.

# **Objets métier à concevoir** {#objets-métier-à-concevoir}

Le backend devra au minimum gérer les entités suivantes :

* utilisateur de base ;

* utilisateur de type “créateur” ;

* administrateur ;

* vidéo ;

* contenu ;

* playlist ;

* collection ;

* contenu ;

* thème / collection / rail ;

* historique de lecture ;

* univers créateur ;

* droits et rôles ;

* métriques ;

* liens de financement externe.

Ces objets devront être documentés dès le démarrage du projet sous forme de schéma de données, contrats d’API et règles de gestion.

# **Contraintes non fonctionnelles** {#contraintes-non-fonctionnelles}

## **Sobriété** {#sobriété}

La sobriété est une contrainte produit à part entière. Elle implique notamment :

* limiter la complexité fonctionnelle inutile ;

* optimiser les médias et les interfaces ;

* adapter la délivrance vidéo au device ;

* éviter les mécaniques sociales et algorithmiques addictives ;

* réduire les dépendances techniques superflues ;

* mesurer les coûts d’exploitation liés à la bande passante et au stockage ;

* utiliser des technologies pérennes.

## **Maintenabilité** {#maintenabilité}

Le code devra être lisible, documenté, typé, testé sur les chemins critiques et déployable sans intervention manuelle lourde. Le projet devra pouvoir accueillir plusieurs développeurs sans dépendre d’une connaissance implicite détenue par une seule personne.

## **Sécurité et conformité** {#sécurité-et-conformité}

Les fondamentaux attendus incluent :

* authentification sécurisée ;

* gestion des rôles et permissions ;

* journalisation des actions sensibles ;

* conformité RGPD sur les comptes et métriques ;

* minimisation des données personnelles ;

* politique de sauvegarde et de reprise.

# **Ce qui n’est pas prioritaire** {#ce-qui-n’est-pas-prioritaire}

Afin de garder le projet réaliste, les éléments suivants ne sont pas prioritaires dans le premier scope :

* commentaires ;

* likes ;

* chat ;

* recommandation algorithmique complexe ;

* application TV native ;

* application mobile native ;

* fonctionnalités communautaires avancées ;

* monétisation publicitaire.

Ces éléments ne sont pas interdits à terme, mais ils ne doivent pas ralentir la livraison du cœur de plateforme.

# **Organisation de l’équipe cible** {#organisation-de-l’équipe-cible}

Le projet gagnerait à réunir au minimum les profils suivants :

* 1 lead développeur / architecte full-stack ;

* 1 développeur front ;

* 1 développeur back ;

* 1 designer produit UX/UI ;

* 1 profil DevOps / cloud à temps partiel ou en prestation ;

* 1 chef de projet / product owner côté métier.

Selon la taille de l’équipe, certains rôles peuvent être mutualisés. En revanche, la séparation entre responsabilité produit, responsabilité technique et responsabilité infrastructure est importante pour éviter une dérive artisanale.

# **Méthode de travail attendue** {#méthode-de-travail-attendue}

Le projet devra être conduit avec une logique produit et non en simple production de tickets isolés.

Le cadre recommandé est le suivant :

* atelier initial de cadrage ;

* formalisation du modèle de données ;

* définition des parcours prioritaires ;

* maquettage UX/UI ;

* découpage en lots ;

* sprints courts ;

* démonstrations régulières ;

* documentation continue ;

* arbitrages explicites entre version a minima et cible idéale.

# **Livrables attendus de l’équipe technique** {#livrables-attendus-de-l’équipe-technique}

Les livrables attendus incluent :

* architecture technique documentée ;

* schéma de données ;

* API documentée ;

* backoffice administrateur ;

* espace utilisateur/créateur ;

* front public ;

* intégration du prestataire vidéo ;

* système d’authentification et de rôles ;

* analytics de base ;

* documentation d’exploitation ;

* stratégie de déploiement ;

* backlog priorisé pour la suite.

# **Questions ouvertes à traiter dans la phase de cadrage** {#questions-ouvertes-à-traiter-dans-la-phase-de-cadrage}

Plusieurs sujets devront être tranchés rapidement :

* base de données cible : MongoDB, PostgreSQL ou autre ;

* niveau d’autonomie donné aux créateurs dans le backoffice ;

* règles de mise en avant éditoriale ;

* articulation entre chaîne principale LE BULBE et chaînes ou univers partenaires ;

* intégration concrète du financement direct ;

* métriques réellement utiles sans reproduire les travers de YouTube ;

* niveau d’ouverture open source du projet ;

* stratégie d’hébergement entre OVHcloud et Scaleway.

# **Ce que rejoindre LE BULBE signifie pour une équipe de développement** {#ce-que-rejoindre-le-bulbe-signifie-pour-une-équipe-de-développement}

Rejoindre LE BULBE, ce n’est pas seulement développer une plateforme média. C’est participer à la construction d’une infrastructure culturelle et technique cohérente avec une ambition écologique, éditoriale et souveraine.

Le projet demande des compétences techniques solides, mais aussi une capacité à penser les arbitrages entre sobriété, qualité d’usage, coût d’exploitation, maîtrise produit et impact réel. Le bon niveau d’engagement n’est pas celui d’un exécutant chargé de « poser un CMS », mais celui d’une équipe capable de concevoir un produit numérique exigeant, sobre et durable.

# **Spécifications concrètes** {#spécifications-concrètes}

En noir la “version a minima”

En rouge la “cible idéale”

## **Glossaire** {#glossaire}

**Création** : c’est ce qu’on appelle aujourd’hui une émission. C’est ce que youtube appelle une chaîne. Le terme est volontairement générique pour pouvoir s’ouvrir à d'autres formes sémiotiques que la vidéo : son, article, promenade dans un environnement 3D, …

**Collection** : ensemble de contenus créé dynamiquement et automatiquement selon un ou plusieurs critères que l’on peut combiner. Par exemple : “les derniers contenus ajoutés” ou “les vidéos de moins de 10min, du créateur Le Bulbe, ayant une tonalité ‘déconnade’”.

**Playlist** : ensemble éditorialisé de contenus, c-a-d créé à la main. Si le critère est chronologique, c’est l’équivalent d’une “saison” sur d’autres plateformes. Si le critère est thématique, c’est comme une playlist sur youtube.

**Contenu** : c’est une vidéo (mais demain, pourquoi pas un son, un article, une promenade dans un environnement 3D, …)

**Coopté** : statut particulier d’un utilisateur enregistré et qui bénéficie d’un certain degré de confiance (par exemple pour pouvoir écrire des commentaires) apporté par une validation (cooptation) de la part d’un nombre requis d’autres utilisateurs déjà cooptés.

## **Grands principes** {#grands-principes}

Les utilisateurs enregistrés de Le Bulbe ont tous une page profil (de type [https://lebulbe.media/michel491](https://lebulbe.media/michel491))

La page de profil a une vue publique et une vue privée.

La vue publique permet de partager ses playlists et collections personnalisées. Ainsi, quelqu’un qui n’est pas créateur mais a une ligne éditoriale et rassemble des contenus variés qui font sens ensemble, peut se donner de la visibilité, partager ses découvertes, ses pépites, … sur sa page profil. Exemple : un utilisateur spécialiste de l’Europe de l’est qui rassemblerait dans ses playlists les vidéos qui traitent de l’Europe de l’est.

La vue privée permet de visionner des collections sur les critères qui nous intéressent. Exemples : “seulement les derniers contenus qui durent moins de 10 minutes”, “seulement les contenus du créateur Toto sur le ton de la déconnade”..

Un créateur est un type spécifique d’utilisateur qui bénéficie de fonctionnalités en plus (upload de contenus, entête et pied de page personnalisé, personnalisation graphique plus poussée, …).	

Ça implique que si une personne mène plusieurs projets créatifs avec des noms différents, des contenus différents, …, il faut autant de comptes Créateur que de projets. À un compte utilisateur de type Créateur correspond une page Création et vice-versa.

La vue publique du profil d’un utilisateur de type Créateur, c’est une Création avec son univers personnalisé.

Exemple :

* je suis Mathieu Brillard et je crée les vidéos Un Café Décroissant.  
* je crée un compte sur Le Bulbe. Les admins me donnent le statut de Créateur.  
* dans ma page profil, je peux créer mes propres playlists publiques (saison 1, saison 2, …) et collections publiques (dernières vidéos ajoutées, vidéos avec des scientifiques, …).  
* J’y définis aussi mon univers (réseaux sociaux Café Décroissant, coloris, banner Café Décroissant, logo Café Décroissant, …).  
* pour mon usage personnel, je peux me faire une collection privée qui m’affiche les dernières vidéos de la création The Green Note, parce que j’aime bien regarder leurs vidéos.  
* sur la home de Lebulbe.media il y a un accès à la Création Un Café Décroissant, qui est en fait la vue publique de mon profil qui affiche mes playlists publiques, mes collections publiques, mes réseaux sociaux, mon look\&feel, …

## **Home** {#home}

* Entête 

  * Logo 

  * Menu 

    * Lien page Événements 

    * Lien page Concept 

    * Moteur de recherche 

    * Lien popup Compte/profil

      * si pas connecté : champs pour se connecter

      * si connecté : lien page Profil

    * Bouton Surprends-moi qui ouvre un contenu non consulté au hasard

* Pied de page 

  * Liens réseaux sociaux Le Bulbe

* Corps de page 

  * Collections/playlists par défaut

    * liste de vignettes de contenus avec indication de là où on en était au dernier visionnage

  * Liste des créateurs

## **Page Création (vue publique \- univers personnalisé)** {#page-création-(vue-publique---univers-personnalisé)}

* Entête

  * Bouton lien vers la home de Le Bulbe

  * Liens customisables 

* Pied de page

  * Liens vers les réseaux sociaux de la Création

* Corps de page customisé

  * Image d’illustration

  * Image de profil

  * Liens

    * vers profil Bluesky (0/1)

    * vers profil LinkedIn (0/1)

    * vers profil Mastodon (0/1)

    * vers profil Insta (0/1)

    * vers profil FB (0/1)

    * SIte(s) web(s) (0/∞)

    * Autre(s) lien(s) (0/∞)

  * Widgets de plateformes de dons (0/∞)

  * Liste de contenus organisés en playlists (si une seule playlist on ne la matérialise pas)

    * Vignette

    * Titre

    * Longueur

    * Descriptif au survol

    * Indication de là où on en était au dernier visionnage

## **Page Contenu** {#page-contenu}

* Entête et pied de page (les mêmes que la page Création à laquelle le contenu appartient)

* Corps de page customisé

  * Vignette de la vidéo (avec titre et descriptif) → clic : la vidéo se lance en lieu et place de la vignette

  * Indication de là où on en était au dernier visionnage

  * boutons pour partager

    * Bluesky

    * Mastodon

    * copie de lien

    * envoyer par email

  * boutons pour réduire l’empreinte carbone de la vidéo, jusqu'à passer en mode “audio seulement”

  * Bouton pour ajouter à une playlist

    * popup pour choisir dans quelle playlist (possibilité de créer une nouvelle playlist à la volée)

  * Zone de commentaires (il faut être connecté et avoir le statut Coopté pour pouvoir commenter)

  * Zone de définition de tranches

## **Page Profil** {#page-profil}

* Entête et pied de page

  * pas statut Créateur : les mêmes que sur la home

  * statut Créateur : personnalisés

* Corps de page

  * Information publique (visible par n’importe qui sur internet)

    * Image d’illustration

    * Identifiant

    * image de profil

    * collections/playlists publiques

      * liste de vignettes de contenus avec indication de là où on en était au dernier visionnage

    * statut : utilisateur enregistré / utilisateur coopté / admin / créateur

  * Information que seul l’utilisateur connecté voit

    * Liste des contenus en cours de lecture → clic vignette → ouverture du contenu à l’endroit où la lecture avait été interrompue.

    * bouton pour éditer la page et le profil → blocs en plus dans la page :

      * modifier image d’illustration, photo de profil, identifiant, mail de contact, mot de passe

      * Modifier les playlists (créer, éliminer, rendre publique/privée)

      * Modifier les collections personnalisées (créer, éliminer, rendre publique/privée)

      * si statut “créateur”

        * upload de contenu \+ métadonnées

        * gestion des widgets de plateformes de dons

        * gestion du format des vignettes (arrondi des coins, dimension, …

        * gestion des coloris de la page

        * gestion des pages statiques en entête

    * Activité (liste des derniers commentaires, création de playlist, mise en favoris d’une vidéo, …)

    * suivi de la cooptation (identité des utilisateurs enregistrés ayant coopté l’utilisateur courant, et nombre de cooptation restantes nécessaires pour être coopté)

## **Structure de données (ascendants et descendants)** {#structure-de-données-(ascendants-et-descendants)}

Création → playlist/collection → contenu → tranche 

### **Hiérarchie**  {#hiérarchie}

* Création 

  * Contient : des playlists/collections

  * Métadonnées étanches (ne s’appliquent pas aux descendants) 

    * Titre

    * Descriptif

    * Image d'illustration

    * Logo

    * Date de création

    * Date de mise en ligne (peut être spécifiée dans le futur pour désactiver)

  * Métadonnées non étanches (qui s’appliquent aux descendants sauf si surcharge au sein des descendants) 

    * Autorat

      * Création Le Bulbe 

      * \[autres partenaires\] 

    * Tonalité (0/∞) 

      * Déconne 

      * ... 

    * Tranche d’âge public (0/∞) 

      * Enfant 

      * Ado 

      * Jeune adulte 

      * Adulte 

      * Senior 

    * Thématique (1/∞) 

      * Cuisine 

      * Voyages 

      * ... 

* Collection

  * filtres combinés (1/∞)

    * thématique

    * longueur

    * autorat

    * mot clé (champ libre)

    * tonalité

    * tranche d’âge

  * Métadonnées étanches 

    * Date de création (1)

    * Publique/privée (1)

* Playlist

  * Contient : des contenus 

  * Métadonnées étanches 

    * Titre (1)

    * Date de création (1)

    * Publique/privée (1)

  * Métadonnées non étanches \[les mêmes que plus haut\] 

* Contenu 

  * Contient : des tranches 

  * Métadonnées

    * Titre (1)

    * Descriptif (1) 

    * Vignette (0/1)

    * Date de création (1)

    * Activé/pas activé (1)

    * Longueur (1)

    * \+ les métadonnées non étanches listées plus haut

* Tranche (niveau de description fin à l’intérieur d’un contenu pour associer une réaction, un commentaire, un complément, … à une portion de vidéo) 

  * Timecode de début et de fin

  * Objets associés facultatifs 

  * Personnage 

  * Punch-line 

  * Réaction

  * Complément

    * lien

    * texte

    * image

    * … 

### **Objets indépendants**  {#objets-indépendants}

* Personnage (nom, prénom, date de naissance, bio, domaines d’expertise, ...) 