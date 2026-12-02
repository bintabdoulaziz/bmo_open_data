# 03_nettoyer.R : nettoyage et mise en forme des données BMO

library(readxl)
library(dplyr)

fichier <- "data/raw/bmo_2026.xlsx"
bmo <- read_excel(fichier, sheet = "BMO_2026_open_data")

# Vérification : les seules valeurs non numériques doivent être "*"
non_num <- function(x) {
  v <- na.omit(unique(x))
  v[is.na(suppressWarnings(as.numeric(v))) & v != "*"]
}
non_num(bmo$met); non_num(bmo$xmet); non_num(bmo$smet)  # vide ok!

# Conversion : "*" devient NA, avec un indicateur de masquage conservé
bmo_clean <- bmo |>
  mutate(
    met_masque  = met  == "*",
    xmet_masque = xmet == "*",
    smet_masque = smet == "*",
    met  = as.numeric(na_if(as.character(met),  "*")),
    xmet = as.numeric(na_if(as.character(xmet), "*")),
    smet = as.numeric(na_if(as.character(smet), "*"))
  )

# Contrôle : part des lignes masquées (24;2% pour met, 48.6% pour xmet, 74.2% pour smet)
bmo_clean |>
  summarise(across(ends_with("_masque"), \(x) mean(x, na.rm = TRUE)))

# Contrôle de cohérence : total des projets observés (hors masqués)
sum(bmo_clean$met, na.rm = TRUE) # 2 237 486

dir.create("data/processed", showWarnings = FALSE, recursive = TRUE)
saveRDS(bmo_clean, "data/processed/bmo_2026_clean.rds")