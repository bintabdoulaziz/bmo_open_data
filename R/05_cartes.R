# 05_cartes.R : cartes régionales de la part de projets difficiles
# Entrée : output/tables/par_region.csv (produit par 04_indicateurs.R)
# Sorties : output/figures/carte_*.png
# Packages : sf, patchwork (en plus de dplyr et ggplot2)

library(dplyr)
library(ggplot2)
library(sf)
library(patchwork)

# --- Fond de carte (téléchargé une fois, non versionné) ---
url_geo <- "https://raw.githubusercontent.com/gregoiredavid/france-geojson/master/regions-avec-outre-mer.geojson"
fichier_geo <- "data/raw/regions.geojson"
if (!file.exists(fichier_geo)) download.file(url_geo, fichier_geo, mode = "wb")
regions <- read_sf(fichier_geo)

# --- Données ---
REF <- 0.438   # moyenne nationale publiée (même référence que le graphique en barres)

par_region <- read.csv("output/tables/par_region.csv") |>
  mutate(
    milieu = (borne_basse + borne_haute) / 2,
    position = case_when(
      borne_basse > REF ~ "Au-dessus de la moyenne nationale",
      borne_haute < REF ~ "En dessous de la moyenne nationale",
      TRUE              ~ "Non distinguable de la moyenne"
    ),
    etiquette = paste0(round(100 * milieu), " %")
  )

carte_data <- regions |> left_join(par_region, by = c("nom" = "NOM_REG"))

# Contrôle de la jointure : aucune région ne doit rester sans valeur
stopifnot(!anyNA(carte_data$milieu))

dom <- c("Guadeloupe", "Martinique", "Guyane", "La Réunion", "Mayotte")
metro <- carte_data |> filter(!nom %in% dom) |> st_transform(2154)  # Lambert-93
outre <- carte_data |> filter(nom %in% dom)

# --- Fonction générique : une carte (métropole + cadres DOM) ---
faire_carte <- function(var, echelle, titre, sous_titre, avec_etiquettes = TRUE) {
  base <- function(d) {
    ggplot(d) +
      geom_sf(aes(fill = .data[[var]]), colour = "white", linewidth = 0.3) +
      echelle +
      theme_void()
  }
  g_metro <- base(metro) +
    theme(legend.position = "bottom", legend.title = element_blank())
  if (avec_etiquettes) g_metro <- g_metro + geom_sf_text(aes(label = etiquette), size = 3)
  
  g_dom <- lapply(dom, \(nom_dom) {
    d <- outre |> filter(nom == nom_dom)
    base(d) + ggtitle(paste0(nom_dom, if (avec_etiquettes) paste0(" : ", d$etiquette) else "")) +
      theme(legend.position = "none", plot.title = element_text(size = 8))
  })
  
  (g_metro | wrap_plots(g_dom, ncol = 1)) +
    plot_layout(widths = c(4, 1)) +
    plot_annotation(
      title = titre, subtitle = sous_titre,
      caption = "Source : France Travail, BMO 2026 (open data). Fond de carte : regions-avec-outre-mer (france-geojson)."
    )
}

# --- Carte 1 : milieu de l'intervalle, échelle continue ---
echelle1 <- scale_fill_distiller(
  palette = "YlOrRd", direction = 1,
  labels = scales::percent_format(accuracy = 1),
  limits = range(par_region$milieu),
  guide = guide_colourbar(barwidth = unit(8, "cm"))
)
c1 <- faire_carte("milieu", echelle1,
                  "BMO 2026 : part de projets jugés difficiles",
                  "Milieu de l'intervalle lié au masquage (largeur de l'intervalle : au plus quelques points)")
ggsave("output/figures/carte_difficiles_milieu.png", c1, width = 11, height = 7, dpi = 200)

# --- Carte 2 : position par rapport à la moyenne nationale ---
echelle2 <- scale_fill_manual(values = c("Au-dessus de la moyenne nationale"  = "#C8553D",
                                         "En dessous de la moyenne nationale" = "#2E6F95",
                                         "Non distinguable de la moyenne"     = "grey70"))
c2 <- faire_carte("position", echelle2,
                  "BMO 2026 : régions au-dessus ou en dessous de la moyenne nationale",
                  "Classement fondé sur l'intervalle complet (borne basse à borne haute) face à 43,8 %",
                  avec_etiquettes = FALSE)
ggsave("output/figures/carte_position.png", c2, width = 11, height = 7, dpi = 200)