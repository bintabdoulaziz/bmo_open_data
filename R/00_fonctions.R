# 00_fonctions.R : paramètres et fonctions communs
K <- 4   # seuil de masquage supposé : valeurs inférieures à 5 (voir README)

bornes <- function(d) {
  d |> dplyr::summarise(
    projets_total  = sum(met, na.rm = TRUE),
    projets_xobs   = sum(met[!is.na(xmet)], na.rm = TRUE),
    difficiles_obs = sum(xmet, na.rm = TRUE),
    max_masque     = sum(pmin(met[is.na(xmet) & !is.na(met)], K)),
    couverture     = projets_xobs / projets_total,
    borne_basse    = difficiles_obs / projets_total,
    borne_haute    = (difficiles_obs + max_masque) / projets_total,
    .groups = "drop" 
  )
}