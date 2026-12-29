# Pipeline ELT avec dbt et Snowflake

Des commandes brutes à un suivi mensuel du chiffre d'affaires, sur les données d'exemple TPC-H de Snowflake
(1,5 million de commandes, 6 millions de lignes).

```mermaid
flowchart LR
    subgraph S0["Sources"]
        O[orders]; L[lineitem]; C[customer]; N[nation + region]
    end
    subgraph S1["Staging (vues)"]
        SO[stg_tpch_orders]; SL[stg_tpch_line_items]; SC[stg_tpch_customers]; SN[stg_tpch_nations]
    end
    subgraph S2["Intermediate (vues)"]
        I1[int_order_items] --> I2[int_order_items_summary]
    end
    subgraph S3["Marts (tables)"]
        F[fct_orders]; DC[dim_customers]; DD[dim_dates]; M[mart_monthly_revenue]
    end
    O --> SO --> F
    L --> SL --> I1
    I2 --> F
    C --> SC --> DC
    N --> SN --> DC
    F --> M
    DC --> M
    DD --> M
```

## Modèle de données

| Table | Grain | Contenu |
|---|---|---|
| `fct_orders` | une ligne par commande | montants brut, remise, net, net avec taxe, nombre de lignes |
| `dim_customers` | une ligne par client | segment, pays, région |
| `dim_dates` | une ligne par jour | mois, trimestre, année |
| `mart_monthly_revenue` | une ligne par mois et par région | chiffre d'affaires, évolution, cumul annuel |
| `mart_customer_value` | une ligne par client ayant commandé | récence, nombre de commandes, CA cumulé, panier moyen |
| `mart_customer_segments` | une ligne par client ayant commandé | notes RFM de 1 à 5 par quintile et segment (champions, inactifs…) |
| `mart_segment_summary` | une ligne par segment RFM | part des clients et part du chiffre d'affaires de chaque segment |
| `mart_customer_cohorts` | une ligne par cohorte et par année | clients encore actifs, taux de rétention et CA par client de la cohorte |

Sur les données TPC-H locales (99 996 clients ayant commandé), les champions représentent 19,5 % des clients mais 29,4 % du
chiffre d'affaires, et les « gros clients à risque » 11,1 % des clients pour 15,0 % du CA (`mart_segment_summary`).

## Contrôles

72 tests : clés uniques et non nulles, liens entre tables, statuts autorisés, montants et dates valides. Douze contrôles croisés :

- **Avec la source** : le montant recalculé depuis les lignes retrouve `o_totalprice`, à 2 centimes près par ligne
  (TPC-H tronque au centime, le modèle arrondit).
- **Entre la table de faits et le suivi mensuel** : aucune vente perdue ou dupliquée.
- **Cumul annuel du suivi mensuel** : il repart de zéro chaque année et vaut le cumul du mois précédent + le CA du mois.
- **Dates de la valeur client** : première commande avant la dernière, récence égale à l'écart avec la dernière commande du jeu, panier moyen entre 0 et le CA du client.
- **Quintiles RFM** : pour la récence, la fréquence et le montant, les cinq notes regroupent le même nombre de clients, à un client près.
- **Montants par ligne** : la remise baisse le montant brut, la taxe l'augmente, et les taux restent dans les bornes TPC-H (remise 0–10 %, taxe 0–8 %).
- **Nombre de lignes par commande** : chaque commande de la table de faits compte exactement ses lignes de la source, sans perte ni doublon à travers les jointures.
- **Dimension client** : chaque client de la source y figure une seule fois, avec un pays et une région (le left join ne perd ni ne duplique personne).
- **Chronologie des livraisons** : aucune ligne n'est expédiée avant sa commande ni reçue avant son expédition.
- **Cohortes** : aucune commande avant la première, 100 % de clients actifs l'année de la cohorte, jamais plus d'actifs que la taille de la cohorte, et les cohortes couvrent exactement les clients de `mart_customer_value`.
- **Statut des commandes** : une commande est « F » si toutes ses lignes sont expédiées, « O » si aucune ne l'est, « P » sinon. Sur les 1,5 million de commandes, les 729 413 « F », 732 044 « O » et 38 543 « P » respectent la règle.
- **Statuts figés au 17/06/1995** : une ligne est expédiée si et seulement si sa date d'expédition est au plus le 17/06/1995 (date courante de TPC-H), et elle n'est retournée ou acceptée que si elle a été reçue avant. Un écart montrerait des colonnes décalées au chargement.


## Lancer le projet sans compte Snowflake

DuckDB génère les mêmes tables TPC-H en local.

```bash
pip install dbt-duckdb
cd data_pipline
dbt deps
python scripts/load_tpch_duckdb.py 1     # 0.1 pour un jeu plus léger
dbt build --profiles-dir profiles
```

Résultat : 10 modèles et 29 tests, tous réussis.

## Lancer sur Snowflake

1. Exécuter `snowflake/setup.sql` : warehouse, base et rôles. `dbt_role` construit, `reporting_role` lit seulement les tables.
2. `pip install dbt-snowflake`, puis définir `SNOWFLAKE_ACCOUNT`, `SNOWFLAKE_USER`, `SNOWFLAKE_PASSWORD` et `DBT_TARGET=snowflake`.
3. `dbt deps`, puis `dbt build --profiles-dir profiles`.

## Orchestration

`dags/dbt_tpch_daily.py` (Airflow 3) lance chaque jour à 6 h UTC : paquets, tests des sources, modèles, tests des modèles.
Si les sources sont mauvaises, les tables ne sont pas recalculées.

## État et limites

- La version actuelle est vérifiée sur DuckDB. Les premiers modèles ont été développés sur Snowflake, mais le compte d'essai
  a expiré : cette version, `setup.sql` et le DAG n'ont pas encore été exécutés sur Snowflake et Airflow.
- Les tables sont reconstruites en entier. Avec un flux quotidien, `fct_orders` passerait en incrémental.

## Délais de livraison

`mart_shipping_performance` résume, par mode d'expédition, le nombre de lignes, la part livrée après la date promise et les délais moyens (commande → expédition, expédition → réception). Sur TPC-H (SF1), 63 % des lignes arrivent après la date promise, avec 15,5 jours de transport et 61 jours entre commande et expédition, quel que soit le mode : le générateur TPC-H tire ces dates de façon uniforme, donc les modes ne se distinguent pas. Sur des données réelles, la même table montrerait quel transporteur tient ses délais.

## Rétention par cohorte

`mart_customer_cohorts` regroupe les clients selon l'année de leur première commande et suit chaque année la part qui commande encore. Sur TPC-H, 86,6 % des clients passent leur première commande dès 1992 : chacun commande en moyenne une quinzaine de fois, donc presque tous apparaissent la première année. Dans la cohorte 1992, 87 % des clients recommandent chaque année de 1993 à 1997, sans érosion, parce que le générateur tire les commandes au hasard. La baisse à 72 % en 1998 ne vient pas des clients : les données s'arrêtent en août 1998. Sur des données réelles, cette même table montrerait la courbe d'attrition et l'année où les clients décrochent.
