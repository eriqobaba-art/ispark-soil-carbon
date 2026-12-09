# Task 1: Data Assembly and Quality Check — Vihiga County
# ============================================================

# ---- 0. Load packages ----
library(caramba)   # CAROB data access
library(dplyr)     # Data manipulation

# ---- 1. Download survey dataset ----
# DOI: 10.7910/DVN/HE6CEM is a CC-BY-4.0 survey dataset covering Kenya
survey_all <- carob_dataset("doi:10.7910/DVN/HE6CEM")

# ---- 2. Inspect columns ----
# Print column names to see what is available
print(colnames(survey_all$wide))

# ---- 3. Filter to Vihiga and maize ----
vihiga_maize <- survey_all$wide %>%
  filter(grepl("Vihiga", adm1, ignore.case = TRUE)) %>%
  filter(crop == "maize")

# ---- 4. Check missingness of key variables ----
key_vars <- c("yield", "OM_type", "OM_amount", "N_fertilizer",
              "P_fertilizer", "location", "planting_date", "harvest_date")
print(colSums(is.na(vihiga_maize[, key_vars])))

# ---- 5. Harmonize and select needed columns ----
# Note: If some columns fail, we will adjust this based on step 2 output
vihiga_clean <- vihiga_maize %>%
  select(
    trial_id, plot_id,
    adm1, adm2, location,
    longitude, latitude,
    planting_date, harvest_date,
    yield,
    OM_type, OM_amount,
    N_fertilizer, P_fertilizer,
    soil_SOC, soil_pH, soil_texture
  ) %>%
  rename(
    county = adm1,
    sub_county = adm2,
    yield_kg_ha = yield,
    manure_type = OM_type,
    manure_kg_ha = OM_amount
  ) %>%
  mutate(manure_t_ha = manure_kg_ha / 1000) # Convert kg/ha to t/ha

# ---- 6. Treatment summary ----
vihiga_summary <- vihiga_clean %>%
  group_by(manure_type, N_fertilizer, P_fertilizer) %>%
  summarise(
    n_records = n(),
    mean_yield = mean(yield_kg_ha, na.rm = TRUE),
    mean_manure_t = mean(manure_t_ha, na.rm = TRUE),
    .groups = "drop"
  )

print(vihiga_summary)

# ---- 7. Save processed data ----
write.csv(vihiga_clean, "data/vihiga_maize_clean.csv", row.names = FALSE)
write.csv(vihiga_summary, "outputs/task1_vihiga_treatment_summary.csv", row.names = FALSE)

# ---- 8. Print quality report ----
cat("\n--- Vihiga Data Quality Report ---\n")
cat("Total maize records:", nrow(vihiga_clean), "\n")
cat("Yield non-missing:", sum(!is.na(vihiga_clean$yield_kg_ha)), "\n")
cat("Manure type non-missing:", sum(!is.na(vihiga_clean$manure_type)), "\n")
cat("Manure rate non-missing:", sum(!is.na(vihiga_clean$manure_kg_ha)), "\n")
cat("SOC non-missing:", sum(!is.na(vihiga_clean$soil_SOC)), "\n")