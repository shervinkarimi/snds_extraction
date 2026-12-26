# DCIR : soins de ville

[Retour au guide](../README.md)

Le DCIR (Datamart de Consommation Inter-Régimes) contient les soins de ville remboursés. Sa table centrale est `ER_PRS_F`, la table des prestations.

## Programme : consultations des médecins généralistes

Le programme [`dcir_consult_gp.sas`](dcir_consult_gp.sas) compte les consultations des médecins généralistes libéraux et crée la table `SASDATA1.DCIR_CONSULT_GP`, avec une ligne par médecin, année et mois :

| Variable | Contenu |
|---|---|
| `PFS_EXE_NUM` | Numéro du professionnel de santé exécutant |
| `YEAR`, `MONTH` | Année et mois des soins |
| `NB_CONSULT` | Nombre de consultations, nettes des annulations |

## Paramètres

Ils se modifient en tête du programme. Par défaut, le programme est en mode test, sur un seul mois de soins.

| Paramètre | Rôle | Valeur par défaut (test) |
|---|---|---|
| `START`, `END` | Premier et dernier jour de soins | janvier 2021 |
| `NB_FLUX` | Nombre de flux supplémentaires, pour les remboursements tardifs | 0 (4 pour une extraction complète) |
| `SPE` | Spécialité du médecin (`PSE_SPE_COD`) | 1, 22, 23 (médecins généralistes) |
| `ACTS` | Codes des consultations (`PRS_NAT_REF`) | consultations principales et autres consultations |

## Principe

- **Lecture par flux** : `ER_PRS_F` est très volumineuse. Elle est donc lue un flux à la fois (`FLX_DIS_DTD`, mois de mise à disposition des données), puis les résultats sont additionnés. Les soins d'un mois arrivent à partir du flux du mois suivant.
- **Annulations** : chaque ligne compte +1 ou -1 selon le signe de `PRS_ACT_QTE`, ce qui évite de compter plusieurs fois une consultation annulée puis refacturée.
- **Lignes exclues** : majorations (`CPL_MAJ_TOP = 2`), médecins non renseignés, médecins salariés et activité hospitalière.
- **Champ** : les téléconsultations et les visites à domicile ne sont pas dans la liste `ACTS`.
