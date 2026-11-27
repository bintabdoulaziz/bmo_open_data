# 01_telecharger.R : télécharge l'enquête BMO (France Travail, data.gouv.fr)
# Données sous Licence Ouverte : citer France Travail comme source.

dir.create("data/raw", recursive = TRUE, showWarnings = FALSE)

url  <- "https://www.data.gouv.fr/api/1/datasets/r/228917c7-c22e-4766-835e-fcb923f29b3d"
dest <- "data/raw/bmo_2026.xlsx"

if (!file.exists(dest)) download.file(url, dest, mode = "wb")

# Premier regard sur le contenu
print(readxl::excel_sheets(dest))