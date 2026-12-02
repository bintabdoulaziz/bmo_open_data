# 02_explorer.R : premier regard sur la structure des données BMO

library(readxl)
library(dplyr)

fichier <- "data/raw/bmo_2026.xlsx"

# Dictionnaire des variables
dico <- read_excel(fichier, sheet = "Description_des_variables")
print(dico, n = Inf)

# Données
bmo <- read_excel(fichier, sheet = "BMO_2026_open_data")
dim(bmo)
glimpse(bmo)
head(bmo)

# On compte le nombre de * pour les var met, xmet, smet 
sum(bmo$met == "*", na.rm = TRUE) # 13039
sum(bmo$xmet=="*", na.rm= TRUE)  # 26130
sum(bmo$smet=="*", na.rm = TRUE) # 39908

# On vérifie s'il y'a des NA dans la base
#
# Nombre de NA dans chaque colonne
colSums(is.na(bmo))

# Noms des colonnes qui contiennent au moins un NA
names(which(colSums(is.na(bmo)) > 0)) # Nom du comité local pour l'emploi (clpe 100 NA)

# Lignes concernées
na_clpe <- bmo[is.na(bmo$clpe), ]

# Dans quelles régions et quels bassins ?
table(na_clpe$NOM_REG) # Provence Alpes Cote d'Azur 100
unique(na_clpe[, c("BE26", "NOMBE26")]) # 9399 MONACO 

# Quel(s) familles de métiers concernés:
unique(na_clpe$`Lbl_fam_met`) # les familles 1 à 8




