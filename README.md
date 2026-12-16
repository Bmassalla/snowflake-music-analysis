# Analyse de données musicales avec Snowflake

## Présentation

Ce projet met en œuvre un flux d'analyse de données musicales avec Snowflake. Il part de fichiers CSV hébergés dans un bucket Amazon S3, construit un modèle relationnel, transforme les données en schéma en étoile, puis exécute des requêtes SQL d'analyse.

## Objectifs

- Créer et alimenter les tables relationnelles depuis des fichiers CSV stockés sur S3.
- Modéliser les données sous forme de schéma en étoile.
- Construire une table de faits au grain d'un morceau associé à un album.
- Répondre à 11 questions d'analyse avec SQL.

## Technologies

- Snowflake
- SQL
- Amazon S3 (source des fichiers CSV)
- Git / GitHub

## Contenu du dépôt

| Fichier | Description |
|---|---|
| `init.sql` | Création des tables relationnelles, formats CSV et chargement des données |
| `doc.txt` | Documentation des étapes de conception du schéma en étoile |
| `star.sql` | Création et alimentation des dimensions et de la table de faits |
| `query.sql` | Les 11 requêtes SQL demandées |
| `answer.txt` | Résultats enregistrés pour les 11 questions |

## Organisation du modèle en étoile

Le modèle contient cinq dimensions :

- `DimArtist`
- `DimAlbum`
- `DimGenre`
- `DimMediaType`
- `DimTrack`

La table de faits est `FactTrack`. Son grain est un morceau d'un album. Elle contient les clés des dimensions ainsi que les mesures `Milliseconds`, `Bytes` et `UnitPrice`.

## Exécution

Les scripts sont prévus pour être exécutés dans Snowflake.

1. Vérifier que le rôle, l'entrepôt et la base utilisés dans les scripts existent et que l'utilisateur dispose des droits nécessaires.
2. Vérifier que le stage `s3_data` référencé dans `init.sql` existe et pointe vers les fichiers du jeu de données `s3://course-snowflakes/sample/music/`.
3. Exécuter `init.sql` pour créer et charger les tables relationnelles.
4. Exécuter `star.sql` pour créer et alimenter le schéma en étoile.
5. Exécuter `query.sql` pour lancer les 11 requêtes.

## Note sur la question Q7

Les données fournies ne comportent pas de mesure directe du nombre d'écoutes. Dans `query.sql`, Q7 utilise donc le nombre de présences des morceaux dans les playlists comme indicateur indirect, pour les albums produits entre 2000 et 2009. Cette hypothèse est indiquée dans la requête.

## Résultats

Les résultats enregistrés lors de l'évaluation sont fournis dans `answer.txt`.

## Auteur

MASSALLA
