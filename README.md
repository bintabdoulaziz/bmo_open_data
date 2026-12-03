\# BMO 2026 | Analyse des difficultés de recrutement en France

**Analyse statistique et territoriale de l'enquête Besoins en Main-d'Œuvre (BMO) 2026 de France Travail**

![R](https://img.shields.io/badge/Language-R-blue)
![Open Data](https://img.shields.io/badge/Data-Open%20Data-green)
![Analysis](https://img.shields.io/badge/Analysis-Statistical-orange)

---

## 1. Présentation du projet

Ce projet propose une analyse statistique et territoriale des difficultés de recrutement en France à partir de l'enquête **Besoins en Main-d'Œuvre (BMO) 2026**, publiée par France Travail.

L'objectif est d'identifier les territoires et les familles de métiers dans lesquels les employeurs rencontrent le plus de difficultés à recruter, ainsi que de mettre en évidence les disparités régionales et sectorielles.

**Question de recherche :** Où et dans quels métiers les employeurs rencontrent-ils le plus de difficultés pour réaliser leurs projets de recrutement ?

L'analyse repose sur un pipeline reproductible développé sous R, allant du téléchargement des données à la production d'indicateurs, de tableaux, de graphiques et de cartes.

## 2. Aperçu des résultats

Les visualisations suivantes présentent les principaux résultats de l'analyse.

### 2.1. Difficultés de recrutement par région

Cette carte représente la position des régions par rapport à la référence nationale en matière de difficultés de recrutement.

![Carte des difficultés par région](output/figures/carte_position.png)

### 2.2. Familles de métiers les plus difficiles à recruter

Cette carte identifie, pour chaque région, la famille de métiers présentant les difficultés de recrutement les plus importantes.

![Carte des familles de métiers](output/figures/carte_familles.png)

### 2.3. Comparaison régionale

![Difficultés de recrutement par région](output/figures/difficiles_par_region.png)

![Carte des difficultés de recrutement](output/figures/carte_difficiles_milieu.png)

### 2.4. Analyse des métiers et des familles professionnelles

![Métiers les plus en tension](output/figures/metiers_en_tension.png)

![Familles de métiers par région](output/figures/familles_par_region.png)

**Accès aux résultats :**
- [Consulter les graphiques et cartes](output/figures/)
- [Consulter les tableaux de résultats](output/tables/)

## 3. Principaux résultats

### À l'échelle nationale

- **2 237 486** projets de recrutement observés dans les données exploitées, contre environ 2,28 millions publiés par France Travail.
- La part des projets jugés difficiles est estimée dans un intervalle compris entre **43,1 % et 45,5 %**.
- Cet intervalle encadre la valeur de référence publiée par France Travail : **43,8 %**.

### Des disparités territoriales

- Douze régions présentent un intervalle entièrement supérieur à la référence nationale.
- Mayotte affiche les difficultés les plus élevées, avec une estimation comprise entre 56 % et 60 %.
- Quatre régions présentent des niveaux entièrement inférieurs à la référence nationale : l'Occitanie, la Provence-Alpes-Côte d'Azur, l'Île-de-France et La Réunion.
- Les Hauts-de-France et le Centre-Val de Loire ne se distinguent pas nettement de la moyenne nationale.

### Des tensions concentrées dans certaines familles de métiers

Les ouvriers de la construction et du bâtiment constituent la famille de métiers la plus difficile à recruter dans 14 régions sur 18.

Les autres familles dominantes varient selon les territoires, notamment dans l'industrie et les fonctions sociales et médico-sociales.

À l'échelle des métiers, les difficultés concernent principalement l'industrie, le bâtiment et la maintenance, mais également certaines professions de santé et vétérinaires.

## 4. Données mobilisées

**Source principale :** France Travail, enquête Besoins en Main-d'Œuvre (BMO), édition 2026.

[Accéder au jeu de données sur data.gouv.fr](https://www.data.gouv.fr/datasets/enquete-besoins-en-main-doeuvre-bmo)

Les données sont structurées autour des couples bassin d'emploi × métier.

Les principales variables exploitées sont :

| Variable | Description |
|---|---|
| `met` | Nombre de projets de recrutement |
| `xmet` | Nombre de projets de recrutement jugés difficiles |
| `smet` | Nombre de projets de recrutement saisonniers |

Les métiers de l'édition 2026 sont codés selon la nomenclature FAP2021.

Les données brutes ne sont pas versionnées dans le dépôt. Elles sont téléchargées automatiquement par le script de collecte.

## 5. Méthodologie

### 5.1. Traitement des valeurs masquées

Un enjeu méthodologique important concerne la présence de valeurs masquées, représentées par le symbole `*`, dans les variables `met`, `xmet` et `smet`.

Ces valeurs représentent respectivement 24 %, 49 % et 74 % des lignes. Leur signification n'est pas explicitement documentée par France Travail.

L'exploration des données met en évidence :
- L'absence de valeurs inférieures à 5 parmi les effectifs observés de `met` et `xmet`.
- Une association systématique entre le masquage de `met` et celui de `xmet`.
- Des volumes de recrutement plus faibles dans les cellules où `xmet` est masqué.

**Hypothèse retenue :** les valeurs masquées correspondent à des effectifs inférieurs à 5. Cette hypothèse est compatible avec les observations, mais n'est pas confirmée par France Travail.

### 5.2. Estimation par intervalles

Le calcul direct de la part des projets difficiles uniquement sur les observations disponibles risque de produire une surestimation, les cellules masquées étant associées à des volumes plus faibles.

Pour limiter ce biais, l'analyse repose sur une approche par bornes :

- **Borne basse :** aucun projet difficile parmi les cellules masquées.
- **Borne haute :** au maximum quatre projets difficiles par cellule masquée.

Cette approche permet de produire un intervalle d'estimation plutôt qu'un indicateur ponctuel potentiellement biaisé.

Les calculs portent sur les projets dont le volume total (`met`) est observé, soit environ 98 % du total publié.

### 5.3. Vérification des résultats

Les indicateurs calculés sont confrontés aux chiffres de référence publiés par France Travail.

À l'échelle nationale, l'intervalle estimé [43,1 % ; 45,5 %] contient la valeur de référence de 43,8 %.

La même vérification est réalisée pour les dix régions pour lesquelles France Travail publie une part de projets difficiles.

Cette étape permet de vérifier la cohérence des résultats et de justifier le recours à une estimation par intervalles.

### 5.4. Seuils de sélection

Afin de garantir une couverture suffisante des observations :

- Analyse par métier : au moins 1 000 projets de recrutement et une couverture de `xmet` d'au moins 80 %.
- Analyse des familles de métiers par région : au moins 300 projets et une couverture de `xmet` d'au moins 80 %.

Un astérisque signale les régions pour lesquelles le classement des deux premières familles de métiers reste incertain, leurs intervalles d'estimation se chevauchant.

## 6. Organisation du projet

```text
bmo_open_data/
│
├── R/
│   ├── 00_fonctions.R
│   ├── 01_telecharger.R
│   ├── 02_explorer.R
│   ├── 03_nettoyer.R
│   ├── 04_indicateurs_avec_gestion_masquage.R
│   ├── 05_cartes.R
│   ├── 06_familles.R
│   ├── 07_cartes_familles.R
│   └── 08_verification.R
│
├── data/
│   └── processed/
│
├── output/
│   ├── figures/
│   └── tables/
│
├── .gitignore
├── README.md
└── bmo_open_data.Rproj
```

### Description des scripts

| Script | Fonction |
|---|---|
| `00_fonctions.R` | Paramètres et fonctions de calcul des bornes |
| `01_telecharger.R` | Téléchargement des données BMO |
| `02_explorer.R` | Exploration et diagnostic des données |
| `03_nettoyer.R` | Nettoyage et traitement des valeurs masquées |
| `04_indicateurs_avec_gestion_masquage.R` | Calcul des indicateurs et graphiques |
| `05_cartes.R` | Cartographie des résultats régionaux |
| `06_familles.R` | Identification des familles de métiers les plus difficiles |
| `07_cartes_familles.R` | Cartographie des familles de métiers |
| `08_verification.R` | Vérification avec les chiffres publiés |

[Accéder aux scripts R](R/)

## 7. Reproduire l'analyse

### Prérequis

- R version 4.4.2
- RStudio (recommandé)

### Packages utilisés

```r
install.packages(c(
  "readxl",
  "dplyr",
  "ggplot2",
  "stringr",
  "sf",
  "patchwork",
  "writexl"
))
```

### Étapes de reproduction

**1. Cloner le dépôt**

```powershell
git clone https://github.com/bintabdoulaziz/bmo_open_data.git
```

**2. Ouvrir le projet**

Ouvrir le fichier `bmo_open_data.Rproj` dans RStudio.

**3. Exécuter les scripts**

Exécuter les scripts du dossier `R/` dans l'ordre, de `00_fonctions.R` à `08_verification.R`.

Les données nécessaires sont téléchargées automatiquement par le script `01_telecharger.R`.

## 8. Limites de l'analyse

Plusieurs limites doivent être prises en compte dans l'interprétation des résultats :

- La signification des valeurs masquées (`*`) n'est pas explicitement documentée par France Travail. Le seuil de 5 constitue une hypothèse de travail (on suppose que c'est le secret statistique).
- Les observations pour lesquelles `met` est lui-même masqué, représentant environ 2 % du total publié, ne sont pas intégrées aux calculs.
- Les projets saisonniers (`smet`) ne sont pas exploités en raison de la proportion élevée de valeurs masquées.
- Les différences régionales peuvent également refléter des différences de structure sectorielle.
- Les cartes représentent des proportions et des positions relatives, et non des volumes de recrutement.

## 9. Sources et références

- **France Travail** — Enquête Besoins en Main-d'Œuvre (BMO), édition 2026. [Données ouvertes](https://www.data.gouv.fr/datasets/enquete-besoins-en-main-doeuvre-bmo).
- **France Travail** — [Besoins en main-d'œuvre : 2,28 millions de postes à pourvoir en 2026](https://www.francetravail.fr/candidat/decouvrir-le-marche-du-travail/besoins-en-main-doeuvre.html).
- **Fond cartographique** — [gregoiredavid/france-geojson](https://github.com/gregoiredavid/france-geojson), données sous Licence Ouverte.

---

*Projet d'analyse statistique et territoriale réalisé sous R à partir de données ouvertes de France Travail.*
