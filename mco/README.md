# MCO : hospitalisations en médecine, chirurgie et obstétrique

[Retour au guide](../README.md)

Cette page propose un code d'extraction des données de Médecine Chirurgie Obstétrique (MCO) depuis les données du Programme de Médicalisation des Systèmes d'Information (PMSI) de la base du Système National des Données de Santé (SNDS). Ces données étant très riches, cette page propose une extraction simplifiée pour les utilisateurs novices. Ces extractions permettent notamment la création d'une base en panel, par exemple par année-mois-établissement, afin d'obtenir les principaux indicateurs d'hospitalisation : nombre de séjours, nombre de jours d'hospitalisation, par catégorie de séjour et de sévérité.

Cette page est dédiée à l'extraction des données via l'espace SNDS. Les données MCO sont également disponibles via la plateforme ATIH, mais les noms des variables peuvent différer.

## Données

Les données MCO sont réparties sur plusieurs tables avec des niveaux d'agrégation différents. Toutes les tables sont découpées par année et contiennent l'ensemble des séjours ayant au moins un jour sur l'année en cours.

<div align="center">
  <img src="MCO_jointure.png" alt="Schéma des jointures entre tables MCO" width="600">
  <br>
  <em>Figure 1 : Schéma des jointures entre les tables MCO (source: Initiation au PMSI à travers le SNDS, Assurance Maladie).</em>
</div>
<br>

La table centrale de la base MCO est la table Bloc `T_MCOxxB` pour l'année `xx`. L'image ci-dessus montre les liens de jointure entre les tables, via `ETA_NUM` (numéro de l'établissement) ou via `ETA_NUM` et `RSA_NUM` (numéro du séjour, unique par établissement et par année). Les jointures doivent donc se faire uniquement entre les tables d'une même année.

## Code

*À compléter.*
