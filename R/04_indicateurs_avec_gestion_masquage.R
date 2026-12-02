# 04_indicateurs.R : indicateurs BMO 2026 avec gestion du masquage
# Entrée  : data/processed/bmo_2026_clean.rds (produit par 03_nettoyer.R)
# Sorties : output/figures/*.png et output/tables/*.csv

library(dplyr)
library(ggplot2)
library(stringr)
library(writexl)

bmo <- readRDS("data/processed/bmo_2026_clean.rds")
dir.create("output/figures", showWarnings = FALSE, recursive = TRUE)
dir.create("output/tables",  showWarnings = FALSE, recursive = TRUE)

# ---------------------------------------------------------------
# 1. Contrôles de cohérence
# ---------------------------------------------------------------
sum(bmo$met, na.rm = TRUE)                     # total observé 2, 24 M (publié : ~2,28 M)
sum(!is.na(bmo$xmet) & is.na(bmo$met))         #  0 cohérent
sum(bmo$xmet > bmo$met, na.rm = TRUE)          #  0 ok!

# ---------------------------------------------------------------
# 2. Diagnostic du masquage (le sens de "*" n'est pas documenté)
# ---------------------------------------------------------------
# Taille des cellules selon le masquage de xmet

diag_taille <- bmo |>
  filter(!is.na(met)) |>
  group_by(xmet_masque) |>
  summarise(n = n(), met_moyen = mean(met),
            met_median = median(met), met_max = max(met))
diag_taille

# Plus petites valeurs observées : y a-t-il un seuil net ?
bmo |> filter(!xmet_masque) |> count(xmet) |> arrange(xmet) |> head(10)

# Masquage par région
diag_region <- bmo |>
  group_by(NOM_REG) |>
  summarise(lignes = n(),
            masque_met  = mean(met_masque),
            masque_xmet = mean(xmet_masque)) |>
  arrange(desc(masque_xmet))
diag_region

# ---------------------------------------------------------------
# 3. Part de projets difficiles : estimation + bornes
# ---------------------------------------------------------------
# Les bornes portent sur les projets observés (met non masqué).
#  - borne basse : 0 projet difficile sur les lignes où xmet est masqué
#  - borne haute : tous les projets de ces lignes sont difficiles

# on vérifie si plus petit xmet observé==5
min(bmo$met, na.rm = TRUE)
bmo |> filter(!met_masque) |> count(met) |> arrange(met) |> head(5)


### sous l'hypothèse "xmet masqué si inférieur à 5" vrai (plus petit xmet observé = 5)

source("R/00_fonctions.R")   # définit K et bornes() 

# Niveau national : à comparer au chiffre publié (43,8 % cité par France Travail)
national <- bornes(bmo)
national

# Par région
par_region <- bmo |>
  group_by(NOM_REG) |>
  bornes() |>
  arrange(desc(borne_basse))

# Projets par région (indicateur de volume)
projets_region <- bmo |>
  group_by(NOM_REG) |>
  summarise(projets = sum(met, na.rm = TRUE), .groups = "drop") |>
  arrange(desc(projets))

# Par métier : seuil de volume et de couverture pour éviter les petits effectifs
SEUIL_PROJETS    <- 1000
SEUIL_COUVERTURE <- 0.8

top_metiers <- bmo |>
  group_by(`Nom métier BMO`) |>
  bornes() |>
  filter(projets_total >= SEUIL_PROJETS, couverture >= SEUIL_COUVERTURE) |>
  slice_max(borne_basse, n = 15) |>
  mutate(metier = str_wrap(`Nom métier BMO`, 50))

# Sauvegarde des tables
write.csv(national,       "output/tables/national.csv",       row.names = FALSE)
write.csv(par_region,     "output/tables/par_region.csv",     row.names = FALSE)
write.csv(projets_region, "output/tables/projets_region.csv", row.names = FALSE)
write.csv(top_metiers |> select(-metier), "output/tables/top_metiers.csv", row.names = FALSE)

# ---------------------------------------------------------------
# 4. Graphiques
# ---------------------------------------------------------------
# --- Graphique 1 : régions, colorées selon leur position par rapport à la moyenne nationale ---
REF <- 0.438

g1 <- par_region |>
  mutate(
    position = case_when(
      borne_basse > REF ~ "Au-dessus de la moyenne nationale",
      borne_haute < REF ~ "En dessous de la moyenne nationale",
      TRUE              ~ "Non distinguable de la moyenne"
    ),
    NOM_REG = reorder(NOM_REG, borne_basse)
  ) |>
  ggplot(aes(y = NOM_REG, colour = position)) +
  geom_linerange(aes(xmin = borne_basse, xmax = borne_haute), linewidth = 4) +
  geom_vline(xintercept = REF, linetype = "dashed") +
  scale_colour_manual(values = c("Au-dessus de la moyenne nationale"  = "#C8553D",
                                 "En dessous de la moyenne nationale" = "#2E6F95",
                                 "Non distinguable de la moyenne"     = "grey60")) +
  scale_x_continuous(labels = scales::percent_format(accuracy = 1),
                     breaks = seq(0.30, 0.65, 0.05)) +
  labs(x = "Part de projets jugés difficiles (intervalle lié au masquage)", y = NULL, colour = NULL,
       title = "BMO 2026 : difficultés de recrutement par région",
       subtitle = "Chaque barre est un intervalle : borne basse (0 difficile sur les lignes masquées) à borne haute (4 au maximum par ligne).",
       caption = "Source : France Travail, BMO 2026 (open data). Pointillés : moyenne nationale publiée (43,8 %).") +
  theme_minimal(base_size = 12) +
  theme(plot.title.position = "plot", legend.position = "bottom")
ggsave("output/figures/difficiles_par_region.png", g1, width = 10, height = 7, dpi = 200)

# --- Graphique 2 : métiers, axe resserré et volume de projets ---
g2 <- top_metiers |>
  mutate(metier = reorder(metier, borne_basse)) |>
  ggplot(aes(y = metier)) +
  geom_linerange(aes(xmin = borne_basse, xmax = borne_haute), colour = "#C8553D", linewidth = 1.2) +
  geom_point(aes(x = borne_basse, size = projets_total), colour = "#C8553D") +
  scale_x_continuous(labels = scales::percent_format(accuracy = 1),
                     breaks = seq(0.70, 0.85, 0.05)) +
  scale_size_continuous(range = c(2, 7), labels = scales::label_number(big.mark = " "),
                        name = "Projets de recrutement") +
  coord_cartesian(xlim = c(0.68, 0.86)) +
  labs(x = "Part de projets jugés difficiles (de la borne basse à la borne haute)", y = NULL,
       title = paste0("Métiers les plus en tension (", SEUIL_PROJETS, "+ projets, couverture ≥ ",
                      SEUIL_COUVERTURE * 100, " %)"),
       subtitle = "Le point indique la borne basse. La taille du point indique le nombre de projets.",
       caption = "Source : France Travail, BMO 2026 (open data). L'axe ne commence pas à 0 %.") +
  theme_minimal(base_size = 12) +
  theme(plot.title.position = "plot", legend.position = "bottom")
ggsave("output/figures/metiers_en_tension.png", g2, width = 11, height = 8, dpi = 200)

# Petite vérification
national <- bornes(bmo)
national

# Tables au format "lecture" : pourcentages arrondis, noms de colonnes clairs
fmt <- function(d) {
  d |> mutate(across(c(any_of(c("couverture", "borne_basse", "borne_haute", "part_obs"))),
                     \(x) round(100 * x, 1)))
}

dir.create("output/tables", showWarnings = FALSE, recursive = TRUE)

write_xlsx(
  list(
    National       = fmt(national),
    Par_region     = fmt(par_region),
    Projets_region = projets_region,
    Top_metiers    = fmt(top_metiers |> select(-metier)),
    Lisez_moi      = data.frame(
      Note = c("Source : France Travail, BMO 2026 (open data).",
               "Parts en pourcentage. Borne basse : 0 projet difficile sur les lignes masquées.",
               "Borne haute : 4 projets difficiles au maximum par ligne masquée.",
               "Valeurs masquées ('*') non documentées par le producteur ; voir README.")
    )
  ),
  path = "output/tables/bmo_2026_indicateurs.xlsx"
)