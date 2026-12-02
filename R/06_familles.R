# 06_familles.R : Famille de métier jugé le plus difficile en projet de recrutement, par région
library(dplyr)
library(ggplot2)
library(stringr)
source("R/00_fonctions.R")

bmo <- readRDS("data/processed/bmo_2026_clean.rds")

# --- À ADAPTER : nom exact de la colonne "famille de métier" ---
FAMILLE <- "Lbl_fam_met"
stopifnot(FAMILLE %in% names(bmo))

SEUIL_PROJETS <- 300   # projets minimum par région x famille
SEUIL_COUV    <- 0.8   # couverture minimale de xmet

fam_reg <- bmo |>
  group_by(NOM_REG, famille = .data[[FAMILLE]]) |>
  bornes()

eligibles <- fam_reg |>
  filter(projets_total >= SEUIL_PROJETS, couverture >= SEUIL_COUV)

# Famille la plus difficile par région, avec test de distinction vis-à-vis de la 2e
top_fam <- eligibles |>
  group_by(NOM_REG) |>
  arrange(desc(borne_basse), .by_group = TRUE) |>
  summarise(
    famille_1   = first(famille),
    part_basse  = first(borne_basse),
    part_haute  = first(borne_haute),
    projets     = first(projets_total),
    famille_2   = nth(famille, 2),
    haute_2     = nth(borne_haute, 2),
    distincte   = part_basse > haute_2,   # TRUE : le 1er se distingue nettement du 2e
    .groups = "drop"
  )

# Régions sans famille éligible (seuils trop stricts)
setdiff(unique(bmo$NOM_REG), top_fam$NOM_REG)

write.csv(top_fam, "output/tables/famille_la_plus_difficile_par_region.csv", row.names = FALSE)

# --- Graphique : carte thermique région x familles les plus volumineuses ---
familles_cles <- bmo |>
  group_by(famille = .data[[FAMILLE]]) |>
  summarise(p = sum(met, na.rm = TRUE), .groups = "drop") |>
  slice_max(p, n = 15) |> pull(famille)

g <- fam_reg |>
  filter(famille %in% familles_cles) |>
  mutate(borne_basse = ifelse(projets_total >= SEUIL_PROJETS & couverture >= SEUIL_COUV,
                              borne_basse, NA),
         famille = str_wrap(famille, 35)) |>
  ggplot(aes(x = NOM_REG, y = famille, fill = borne_basse)) +
  geom_tile(colour = "white") +
  scale_fill_distiller(palette = "YlOrRd", direction = 1, na.value = "grey90",
                       labels = scales::percent_format(accuracy = 1), name = "Part difficile\n(borne basse)") +
  labs(x = NULL, y = NULL,
       title = "BMO 2026 : difficultés de recrutement par région et famille de métiers",
       subtitle = paste0(n_distinct(fam_reg$famille), " familles de métiers. Gris : moins de ",
                         SEUIL_PROJETS, " projets ou couverture insuffisante."),
       caption = "Source : France Travail, BMO 2026 (open data).") +
  theme_minimal(base_size = 11) +
  theme(axis.text.x = element_text(angle = 45, hjust = 1), plot.title.position = "plot")
ggsave("output/figures/familles_par_region.png", g, width = 13, height = 8, dpi = 200)