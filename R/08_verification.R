# Comparaison avec les valeurs publiées par France Travail (page BMO 2026)
publie <- data.frame(
  NOM_REG = c("Île-de-France", "Auvergne-Rhône-Alpes", "Nouvelle-Aquitaine",
              "Provence-Alpes-Côte d'Azur", "Occitanie", "Grand Est",
              "Pays de la Loire", "Hauts-de-France", "Bretagne", "Normandie"),
  part_publiee = c(35.6, 47.8, 49.8, 38.4, 40.7, 46.2, 49.2, 43.2, 48.8, 47.7) / 100
)

verif <- par_region |>
  inner_join(publie, by = "NOM_REG") |>
  mutate(dans_intervalle = part_publiee >= borne_basse & part_publiee <= borne_haute) |>
  select(NOM_REG, borne_basse, borne_haute, part_publiee, dans_intervalle)

verif
write.csv(verif, "output/tables/verification_valeurs_publiees.csv", row.names = FALSE)