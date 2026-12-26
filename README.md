# Extraction de données du SNDS : MCO et DCIR

Ce dépôt couvre deux sources du SNDS : les séjours hospitaliers (MCO), présentés ci-dessous, et les soins de ville ([DCIR](#extraction-dcir--consultations-des-médecins-généralistes)).

Cette page propose un code d'extraction des données de Médecine Chirurgie Obstétrique (MCO) depuis les données du Programme de Médicalisation des Systèmes d'Information (PMSI) de la base du Système National des Données de Santé (SNDS). Ces données étant très riches, cette page propose une extraction simplifiée pour les utilisateurs novices. Ces extractions permettent notamment la création d'une base en panel, par exemple par année-mois-établissement, afin d'obtenir les principaux indicateurs d'hospitalisation : nombre de séjours, nombre de jours d'hospitalisation, par catégorie de séjour et de sévérité.

Cette page est dédiée à l'extraction des données via l'espace SNDS. Les données MCO sont également disponibles via la plateforme ATIH, mais les noms des variables peuvent différer.

## Accès aux données

L'accès aux données nécessite une autorisation spécifique, soit par demande sur projet ([CESREES et CNIL](https://www.health-data-hub.fr/starter-kit)), soit via un accès permanent accordé aux laboratoires de recherche (ex. CNRS) ou aux établissements de santé (CHU).

## Documentation

Le HDH met à disposition :

- une présentation détaillée pour l'utilisation des données du PMSI, qui incluent les MCO (dossier : [10-Initiation au PMSI à travers le SNDS](https://www.documentation-snds.health-data-hub.fr/snds/cnam/formations/supports_de_cours/10_formation_initiation_au_pmsi_a_travers_le_snds_mars_2026.html))
- un dictionnaire de variables et un graphique interactif des liens entre les variables ([lien](https://health-data-hub.shinyapps.io/dico-snds/))


## Structure de l'espace SNDS

L'espace SNDS est structuré en plusieurs dossiers, dont :

- **oravue** : bibliothèque Oracle contenant toutes les tables de données de consommation de soins, notamment les tables MCO
- **work** : bibliothèque SAS vidé chaque nuit, destiné au stockage temporaire des tables
- **orauser** : bibliothèque Oracle pour le stockage temporaire des tables (à nettoyer régulièrement par les utilisateurs)
- **sasdata1** : bibliothèque SAS dédié au stockage des tables de l'utilisateur

## Données

Les données MCO sont réparties sur plusieurs tables avec des niveaux d'agrégation différents. Toutes les tables sont découpées par année et contiennent l'ensemble des séjours ayant au moins un jour sur l'année en cours.


<div align="center">
  <img src="images/MCO_jointure.png" alt="Schéma des jointures entre tables MCO" width="600">
  <br>
  <em>Figure 1 : Schéma des jointures entre les tables MCO (source: Initiation au PMSI à travers le SNDS, Assurance Maladie).</em>
</div>
<br>





La table centrale de la base MCO est la table Bloc `T_MCOxxB` pour l'année `xx`. L'image ci-dessus montre les liens de jointure entre les tables, via `ETA_NUM` (numéro de l'établissement) ou via `ETA_NUM` et `RSA_NUM` (numéro du séjour, unique par établissement et par année). Les joitnures doivent donc se faire uniquement entre les tables d'une même année.

## Code

Le code ci-dessous est écrit en SAS Guide, le logiciel principal utilisé dans l'exploitation du SNDS par la CNAM, particulièrement adapté de grande volumétrie. Si vous souhaitez utiliser R, la CNAM fournit également un guide (dossier : [R Guide utilisateur Rstudio](https://documentation-snds.health-data-hub.fr/snds/cnam/bonnes_pratiques_r/)), mais cela nécessite généralement de passer par un moteur Oracle pour gérer la volumétrie conséquente de ces bases.

Le code utilise notamment la macro `%connectora` qui permet le recours au moteur Oracle et donc de meilleures performances.

```r
# Exemple d'utilisation
source("main.R")
```

## Extraction DCIR : consultations des médecins généralistes

Le DCIR (Datamart de Consommation Inter-Régimes) contient les soins de ville remboursés. Sa table centrale est `ER_PRS_F`, la table des prestations.

Le programme [`dcir/dcir_consult_gp.sas`](dcir/dcir_consult_gp.sas) compte les consultations des médecins généralistes libéraux et crée la table `SASDATA1.DCIR_CONSULT_GP`, avec une ligne par médecin, année et mois :

| Variable | Contenu |
|---|---|
| `PFS_EXE_NUM` | Numéro du professionnel de santé exécutant |
| `YEAR`, `MONTH` | Année et mois des soins |
| `NB_CONSULT` | Nombre de consultations, nettes des annulations |

### Paramètres

Ils se modifient en tête du programme. Par défaut, le programme est en mode test, sur un seul mois de soins.

| Paramètre | Rôle | Valeur par défaut (test) |
|---|---|---|
| `START`, `END` | Premier et dernier jour de soins | janvier 2021 |
| `NB_FLUX` | Nombre de flux supplémentaires, pour les remboursements tardifs | 0 (4 pour une extraction complète) |
| `SPE` | Spécialité du médecin (`PSE_SPE_COD`) | 1, 22, 23 (médecins généralistes) |
| `ACTS` | Codes des consultations (`PRS_NAT_REF`) | consultations principales et autres consultations |

### Principe

- **Lecture par flux** : `ER_PRS_F` est très volumineuse. Elle est donc lue un flux à la fois (`FLX_DIS_DTD`, mois de mise à disposition des données), puis les résultats sont additionnés. Les soins d'un mois arrivent à partir du flux du mois suivant.
- **Annulations** : chaque ligne compte +1 ou -1 selon le signe de `PRS_ACT_QTE`, ce qui évite de compter plusieurs fois une consultation annulée puis refacturée.
- **Lignes exclues** : majorations (`CPL_MAJ_TOP = 2`), médecins non renseignés, médecins salariés et activité hospitalière.
- **Champ** : les téléconsultations et les visites à domicile ne sont pas dans la liste `ACTS`.

## Auteurs

[Shervin Karimi](https://shervinkarimi.github.io/website/)
