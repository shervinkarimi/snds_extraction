# Guide d'extraction des données du SNDS

Ce guide propose des extractions simplifiées des données du Système National des Données de Santé (SNDS), pour les utilisateurs novices. Chaque source a sa page, avec une présentation des données et du code.

| Source | Contenu | État |
|---|---|---|
| [DCIR](dcir/README.md) | Soins de ville remboursés | Code disponible |
| [MCO](mco/README.md) | Hospitalisations en médecine, chirurgie et obstétrique | Données présentées, code à compléter |
| [HAD](had/README.md) | Hospitalisation à domicile | À compléter |
| [SSR](ssr/README.md) | Soins de suite et de réadaptation (SMR) | À compléter |

## Accès aux données

L'accès aux données nécessite une autorisation spécifique, soit par demande sur projet ([CESREES et CNIL](https://www.health-data-hub.fr/starter-kit)), soit via un accès permanent accordé aux laboratoires de recherche (ex. CNRS) ou aux établissements de santé (CHU).

## Documentation

Le HDH met à disposition :

- une présentation détaillée pour l'utilisation des données du PMSI, qui incluent le MCO, la HAD et le SSR (dossier : [10-Initiation au PMSI à travers le SNDS](https://www.documentation-snds.health-data-hub.fr/snds/cnam/formations/supports_de_cours/10_formation_initiation_au_pmsi_a_travers_le_snds_mars_2026.html))
- un dictionnaire de variables et un graphique interactif des liens entre les variables ([lien](https://health-data-hub.shinyapps.io/dico-snds/))

## Structure de l'espace SNDS

L'espace SNDS est structuré en plusieurs dossiers, dont :

- **oravue** : bibliothèque Oracle contenant toutes les tables de données de consommation de soins, notamment les tables du DCIR et du PMSI (MCO, HAD, SSR)
- **work** : bibliothèque SAS vidé chaque nuit, destiné au stockage temporaire des tables
- **orauser** : bibliothèque Oracle pour le stockage temporaire des tables (à nettoyer régulièrement par les utilisateurs)
- **sasdata1** : bibliothèque SAS dédié au stockage des tables de l'utilisateur

## Outils

Les programmes de ce guide sont écrits en SAS Guide, le logiciel principal utilisé dans l'exploitation du SNDS par la CNAM, particulièrement adapté aux grandes volumétries. Si vous souhaitez utiliser R, la CNAM fournit également un guide (dossier : [R Guide utilisateur Rstudio](https://documentation-snds.health-data-hub.fr/snds/cnam/bonnes_pratiques_r/)), mais cela nécessite généralement de passer par un moteur Oracle pour gérer la volumétrie conséquente de ces bases.

Ils utilisent notamment la macro `%connectora` qui permet le recours au moteur Oracle et donc de meilleures performances.

## Auteurs

[Shervin Karimi](https://shervinkarimi.github.io/website/)
