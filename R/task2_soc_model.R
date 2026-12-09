#Vihiga Average Yield
mean(vihiga_clean$yield_kg_ha, na.rm = TRUE)
# ============================================================
# Task 2: Basic SOC Model (Vihiga County)
# Purpose: Simulate 10-year SOC dynamics for three scenarios
# ============================================================

# ---- 0. Load required packages ----
library(SoilR)      # For the two-pool carbon model
library(ggplot2)    # For plotting
library(dplyr)      # For data manipulation
library(tidyr)      # For reshaping data

# ---- 1. Set Initial Parameters ----
years <- 10
time_steps <- seq(0, years, by = 0.1) 

# Initial SOC (C0):
# Literature for western Kenya 0-20cm topsoil: ~25 t C/ha = 2.5 kg C/m2
C0_total <- 2.5 
C0 <- c(Fast = C0_total * 0.5, Slow = C0_total * 0.5)

# Decomposition rates (k) in yr^-1
k_fast <- 0.5   
k_slow <- 0.02  
ks <- c(k_fast, k_slow)

# Partitioning coefficient (gam)
gam <- 0.3 

# ---- 2. Define Scenario Carbon Inputs ----
# NOTE: Replace '2000' with the average yield you found in Step 1 if it is different.
avg_yield_kg_ha <- 2000 

# Scenario A: 90N:60P only. Carbon input is from roots/stover.
# Assuming a Harvest Index of 0.5, above-ground biomass = yield. 
# Assuming 30% of biomass becomes stable soil carbon.
input_A <- (avg_yield_kg_ha * 0.5 * 0.3) / 10000 # Convert kg/ha to kg/m2

# Scenario B: 4 t/ha Manure only. 
# Manure (25% DM, 40% C) = 4,000 * 0.25 * 0.4 = 400 kg C/ha = 0.04 kg C/m2
# Roots are lower without fertilizer (e.g., 50% of Scenario A roots)
input_B <- 0.04 + (input_A * 0.5)

# Scenario C: 4 t/ha Manure + 90N:60P.
# Manure (0.04) + higher root biomass from better yield (input_A * 1.5)
input_C <- 0.04 + (input_A * 1.5)

# ---- 3. Define the Model Function ----
run_soc_model <- function(input_rate, scenario_name) {
  mod <- TwopParallelModel(
    t = time_steps, 
    ks = ks, 
    C0 = C0, 
    In = input_rate, 
    gam = gam, 
    xi = 1 
  )
  C_pools <- getC(mod)
  total_soc <- rowSums(C_pools)
  
  data.frame(
    Year = time_steps, 
    SOC_kg_m2 = total_soc, 
    Scenario = scenario_name
  )
}

# ---- 4. Run the Three Scenarios ----
res_A <- run_soc_model(input_A, "A: 90N:60P Fertilizer Only")
res_B <- run_soc_model(input_B, "B: 4 t/ha Manure Only")
res_C <- run_soc_model(input_C, "C: 4 t/ha Manure + 90N:60P")

results_all <- bind_rows(res_A, res_B, res_C)

# ---- 5. Plot the Results ----
p <- ggplot(results_all, aes(x = Year, y = SOC_kg_m2, color = Scenario)) +
  geom_line(linewidth = 1.2) +
  labs(
    title = "10-Year Soil Organic Carbon (SOC) Dynamics in Vihiga",
    subtitle = "Simulated using a two-pool first-order model (SoilR)",
    x = "Years",
    y = "Total SOC (kg C / m²)  [Note: 1 kg/m² = 10 t/ha]",
    color = "Management Scenario"
  ) +
  theme_minimal() +
  theme(legend.position = "bottom") +
  scale_color_manual(values = c("red", "orange", "darkgreen"))

print(p)

# ---- 6. Save Outputs ----
ggsave("outputs/task2_soc_scenarios.png", plot = p, width = 8, height = 5, dpi = 300)
write.csv(results_all, "outputs/task2_soc_simulation_results.csv", row.names = FALSE)

cat("Task 2 complete. Plot and data saved to /outputs.\n")