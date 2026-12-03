\# BMO 2026 : DIFFICULTES DE RECRUTEMENT EN FRANCE



Analyse de l'enquête \*\*Besoins en Main-d'Œuvre (BMO) 2026\*\* de France Travail, à partir des données ouvertes publiées sur data.gouv.fr. Le projet fournit un pipeline R reproductible, du téléchargement du fichier source aux indicateurs, tableaux, graphiques et cartes.



La question : \*\*où et dans quels métiers les employeurs jugent-ils leurs projets de recrutement difficiles ?\*\*



Le point méthodologique central est le traitement des \*\*valeurs masquées\*\* (`\*`) du fichier, non documentées par le producteur (voir « Méthode »).



\## Aperçu



| Part de projets difficiles par région | Famille de métiers la plus difficile |

|---|---|

| !\[Carte des régions](output/figures/carte\_position.png) | !\[Carte des familles](output/figures/carte\_familles.png) |



\## Structure du dépôt



```

R/

&#x20; 00\_fonctions.R                     paramètres (seuil de masquage) et fonction des bornes

&#x20; 01\_telecharger.R                   téléchargement du fichier BMO 2026

&#x20; 02\_explorer.R                      exploration : structure, valeurs manquantes, masquage

&#x20; 03\_nettoyer.R                      conversion des "\*" en NA, sauvegarde des données nettoyées

&#x20; 04\_indicateurs\_avec\_gestion\_masquage.R   indicateurs régionaux et par métier, graphiques

&#x20; 05\_cartes.R                        cartes régionales (métropole et outre-mer)

&#x20; 06\_familles.R                      famille de métiers la plus difficile par région

&#x20; 07\_cartes\_familles.R               carte de ces résultats

&#x20; 08\_verification.R                  comparaison aux valeurs publiées par France Travail 

output/

&#x20; tables/                            CSV et classeur Excel (bmo\_2026\_indicateurs.xlsx)

&#x20; figures/                           graphiques et cartes (PNG)

data/                                données brutes et nettoyées (non versionnées)

```



\## Données



\- \*\*Source\*\* : France Travail, \*Enquête Besoins en Main d'Oeuvre (BMO)\*, édition 2026, open data (data.gouv.fr).

\- \*\*Unité\*\* : une ligne par couple bassin d'emploi × métier. Variables utilisées : `met` (projets de recrutement), `xmet` (projets jugés difficiles), région, métier et famille de métiers.

\- Les métiers de l'édition 2026 sont codés en nomenclature FAP2021, ce qui peut limiter la comparaison avec les éditions précédentes.

\- Les données brutes ne sont pas versionnées : le script `01\_telecharger.R` les récupère.



\## Méthode



\### Valeurs masquées



Les variables `met`, `xmet` et `smet` contiennent des `\*` : respectivement \*\*24 %, 49 % et 74 %\*\* des lignes. La signification de ce symbole n'est \*\*pas documentée\*\* par le producteur.



Constats dans les données :

\- aucune valeur inférieure à 5 n'est observée, ni pour `met` ni pour `xmet` ; les effectifs décroissent ensuite régulièrement à partir de 5 ;

\- quand `met` est masqué, `xmet` l'est aussi (aucune exception) ;

\- les cellules dont `xmet` est masqué sont plus petites en moyenne (24,5 projets contre 69,3) ;

\- le total des projets observés (2 237 486) est inférieur d'environ 2 % au total publié par France Travail (environ 2,28 millions).



\*\*Hypothèse de travail\*\* : les valeurs inférieures à 5 sont masquées. C'est compatible avec les données, mais ce n'est \*\*pas confirmé\*\* par le producteur.



\### Part de projets difficiles : bornes plutôt qu'estimation



Calculer le ratio uniquement sur les lignes où `xmet` est observé est \*\*biaisé à la hausse\*\* : les lignes masquées sont celles où les projets difficiles sont rares. La part est donc présentée sous forme d'\*\*intervalle\*\* :



\- \*\*borne basse\*\* : zéro projet difficile sur les lignes masquées ;

\- \*\*borne haute\*\* : au plus 4 projets difficiles par ligne masquée (sous l'hypothèse ci-dessus).



Les bornes portent sur les projets observés (lignes où `met` n'est pas masqué), soit environ 98 % du total publié. La fonction `bornes()` est définie dans `R/00\_fonctions.R`.



\### Contrôle de cohérence



Les résultats sont comparés aux valeurs publiées par France Travail (page « Besoins en main-d'œuvre : 2,28 millions de postes à pourvoir en 2026 ») :

\- \*\*National\*\* : la part de projets difficiles est comprise entre 43,1 % et 45,5 %, ce qui encadre la valeur publiée de 43,8 %.

\- \*\*Régions\*\* : pour les dix régions dont France Travail publie la part de projets difficiles, la valeur publiée est comprise dans l'intervalle calculé (voir `output/tables/verification\_valeurs\_publiees.csv`).



L'estimation calculée uniquement sur les lignes où `xmet` est observé, elle, surestime ces parts, ce qui justifie la méthode par bornes.### Seuils de lecture



\- Métiers : au moins 1 000 projets et une couverture de `xmet` d'au moins 80 %.

\- Familles de métiers par région : au moins 300 projets et une couverture d'au moins 80 %.

\- Pour la famille la plus difficile, un astérisque signale les régions où la première famille ne se distingue pas nettement de la deuxième (intervalles qui se chevauchent).



\## Résultats



France Travail relève que les difficultés de recrutement reculent en 2026 (43,8 % contre 50,1 % en 2025). Ce dépôt détaille leur répartition par région et par famille de métiers.



\- \*\*Total\*\* : 2 237 486 projets de recrutement observés, pour environ 2,28 millions publiés.

\- \*\*National\*\* : entre 43,1 % et 45,5 % de projets jugés difficiles.

\- \*\*Régions\*\* : douze régions ont un intervalle entièrement au-dessus de la référence nationale, avec Mayotte la plus élevée (environ 56 % à 60 %). Quatre sont entièrement en dessous (Occitanie, Provence-Alpes-Côte d'Azur, Île-de-France, La Réunion). Les Hauts-de-France et le Centre-Val de Loire ne se distinguent pas de la moyenne.

\- \*\*Familles de métiers\*\* : les ouvriers de la construction et du bâtiment sont la famille la plus difficile dans 14 régions sur 18. Les exceptions sont l'Occitanie et Provence-Alpes-Côte d'Azur (autres techniciens et employés), la Martinique (ouvriers de l'industrie) et la Guyane (fonctions sociales et médico-sociales). Pour quatre régions (Normandie, Occitanie, Corse, Mayotte), le classement entre les deux premières familles n'est pas nettement distinct.

\- \*\*Métiers\*\* : parmi les métiers de plus de 1 000 projets bien couverts, les plus en tension relèvent surtout de l'industrie, du bâtiment et de la maintenance (froid et climatisation, conduite d'équipements d'usinage, couverture), avec aussi des professions de santé et vétérinaires. Les ouvriers mécaniciens de véhicules concentrent le plus gros volume de ce groupe, avec une part de difficiles d'environ 72 %.



!\[Difficultés par région](output/figures/difficiles\_par\_region.png)

!\[Métiers en tension](output/figures/metiers\_en\_tension.png)

!\[Part par région](output/figures/carte\_difficiles\_milieu.png)

!\[Familles par région](output/figures/familles\_par\_region.png)



\## Limites



\- La signification des `\*` n'est pas documentée ; le seuil de 5 est une hypothèse. Si la règle réelle est différente, la borne haute peut changer, la borne basse non.

\- « Projet jugé difficile » mesure la \*\*perception des employeurs\*\*, pas directement une pénurie de main-d'œuvre. Les écarts entre régions peuvent refléter en partie leur composition sectorielle.

\- Les lignes où `met` lui-même est masqué (environ 2 % du total publié) sont hors du calcul.

\- `smet` (projets saisonniers) n'est pas exploité : trois lignes sur quatre sont masquées.

\- Les 100 lignes du bassin de Monaco n'ont pas de comité local pour l'emploi (`clpe` vide) ; la variable n'est pas utilisée. Monaco est rattaché à Provence-Alpes-Côte d'Azur dans le fichier.

\- Les cartes affichent le milieu de l'intervalle ou la position par rapport à la référence nationale ; elles n'indiquent pas de volumes, qui refléteraient surtout la taille des régions.

\- Des points invisibles sont ajoutés à la carte des familles pour que la légende affiche toutes les familles, y compris celles qui n'apparaissent que dans les cadres d'outre-mer.



\## Reproduire



Exécuter les scripts du dossier `R/` dans l'ordre (00 à 08), depuis la racine du projet.



Packages : `readxl`, `dplyr`, `ggplot2`, `stringr`, `sf`, `patchwork`, `writexl`.

Version de R utilisée : 4.4.2.



\## Sources



\- France Travail, \*Enquête Besoins en Main d'Oeuvre (BMO)\* 2026, open data (data.gouv.fr).

\- France Travail, « Besoins en main-d'œuvre : 2,28 millions de postes à pourvoir en 2026 », https://www.francetravail.fr/candidat/decouvrir-le-marche-du-travail/besoins-en-main-doeuvre.html (valeurs de référence : 2,28 millions de projets, 43,8 % de projets difficiles).

\- Fond de carte : `gregoiredavid/france-geojson` (`regions-avec-outre-mer.geojson`), sous Licence ouverte.

