# 07_carte_familles.R : carte de la famille de métiers la plus difficile par région
# Entrée : output/tables/famille_la_plus_difficile_par_region.csv (produit par 06_familles.R)
# Sortie : output/figures/carte_familles.png
# Packages : dplyr, ggplot2, sf, patchwork, stringr

library(dplyr)
library(ggplot2)
library(sf)
library(patchwork)
library(stringr)

# --- Fond de carte ---
url_geo <- "https://raw.githubusercontent.com/gregoiredavid/france-geojson/master/regions-avec-outre-mer.geojson"
fichier_geo <- "data/raw/regions.geojson"
if (!file.exists(fichier_geo)) download.file(url_geo, fichier_geo, mode = "wb")
regions <- read_sf(fichier_geo)

# --- Données ---
top_fam <- read.csv("output/tables/famille_la_plus_difficile_par_region.csv",
                    fileEncoding = "UTF-8") |>
  mutate(
    distincte = coalesce(distincte, FALSE),   # NA si une seule famille éligible
    etiquette = paste0(round(100 * part_basse), " %", ifelse(distincte, "", "*"))
  )

carte_data <- regions |> left_join(top_fam, by = c("nom" = "NOM_REG"))

# Régions sans famille éligible (seuils de 06_familles.R) : affichées en gris
setdiff(regions$nom, top_fam$NOM_REG)

dom   <- c("Guadeloupe", "Martinique", "Guyane", "La Réunion", "Mayotte")
metro <- carte_data |> filter(!nom %in% dom) |> st_transform(2154)  # Lambert-93
outre <- carte_data |> filter(nom %in% dom)

# --- Palette : une couleur fixe par famille présente, identique dans tous les cadres ---
familles <- sort(unique(na.omit(carte_data$famille_1)))
pal <- setNames(grDevices::hcl.colors(length(familles), "Dark 3"), familles)

echelle <- scale_fill_manual(
  values = pal, limits = familles, na.value = "grey85",
  labels = \(x) str_wrap(x, 40), name = "Famille de métiers\nla plus difficile"
)

fond <- function(d) {
  ggplot(d) +
    geom_sf(aes(fill = famille_1), colour = "white", linewidth = 0.3) +
    echelle + theme_void()
}

bb <- sf::st_bbox(metro)

g_metro <- fond(metro) +
  # points hors cadre, uniquement pour forcer l'affichage de toutes les familles dans la légende
  geom_point(data = data.frame(famille_1 = familles),
             aes(x = 0, y = 0, fill = famille_1),
             shape = 22, size = 4, colour = NA, stroke = 0, inherit.aes = FALSE) +
  coord_sf(xlim = c(bb["xmin"], bb["xmax"]),
           ylim = c(bb["ymin"], bb["ymax"]), expand = FALSE) +
  geom_sf_text(aes(label = etiquette), size = 3, colour = "white", fontface = "bold") +
  theme(legend.position = "right")

g_dom <- lapply(dom, \(nom_dom) {
  d <- outre |> filter(nom == nom_dom)
  fond(d) +
    ggtitle(paste0(nom_dom, ifelse(is.na(d$etiquette), " : n.d.", paste0(" : ", d$etiquette)))) +
    theme(legend.position = "none", plot.title = element_text(size = 8))
})

carte <- (g_metro | wrap_plots(g_dom, ncol = 1)) +
  plot_layout(widths = c(4, 1)) +
  plot_annotation(
    title = "BMO 2026 : famille de métiers la plus difficile à recruter, par région",
    subtitle = paste0("Pourcentage : borne basse de la part de projets jugés difficiles. ",
                      "* : ne se distingue pas nettement de la deuxième famille."),
    caption = paste0("Source : France Travail, BMO 2026 (open data). Familles retenues : au moins 300 projets ",
                     "et couverture de xmet d'au moins 80 % dans la région. Gris / n.d. : aucune famille éligible.")
  )

ggsave("output/figures/carte_familles.png", carte, width = 13, height = 7.5, dpi = 200)