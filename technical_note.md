## 2. Basic SOC Model

**Model Selection:** A two-pool first-order model (fast and slow carbon pools) was implemented using the `SoilR` package in R. This approach was chosen because it provides a transparent, interpretable framework for tracking carbon dynamics without the over-parameterization of complex biogeochemical models.

**Initial Conditions & Parameters:** 
*   **Initial SOC (\(C_0\)):** Set to 25 t C/ha (2.5 kg C/m² for the 0–20 cm layer), based on literature values for western Kenya agricultural soils. This was split evenly (50/50) between the fast and slow pools.
*   **Decomposition Rates:** The fast pool (\(k_1\)) was set to \(0.5 \text{ yr}^{-1}\) and the slow pool (\(k_2\)) to \(0.02 \text{ yr}^{-1}\), reflecting standard turnover rates for tropical agricultural systems.
*   **Partitioning (\(\gamma\)):** Assumed 30% of new carbon inputs enter the fast pool, with the remaining 70% entering the slow pool.

**Scenario Carbon Inputs:**
Carbon inputs were calculated using the cleaned Vihiga dataset. The mean maize yield in the dataset was 6,719 kg/ha. Assuming a harvest index of 0.5 and that 30% of biomass becomes stable soil carbon, the root/stover carbon input for Scenario A was calculated as **0.03 kg C/m²/yr**. 
*   **Scenario A (Mineral Fertilizer Only):** Input = **0.03 kg C/m²/yr**. SOC showed a slight decline over 10 years, indicating that fertilizer alone is insufficient to build soil carbon.
*   **Scenario B (4 t/ha Manure Only):** Manure (assuming 25% dry matter, 40% C) adds 0.04 kg C/m²/yr, plus lower root biomass from unfertilized maize (50% of Scenario A). Total input = **0.055 kg C/m²/yr**. SOC remained relatively stable, indicating that manure offsets decomposition losses.
*   **Scenario C (4 t/ha Manure + Mineral Fertilizer):** Manure (0.04) plus higher root biomass due to fertilizer synergy (150% of Scenario A). Total input = **0.085 kg C/m²/yr**. This scenario showed the highest and most consistent increase in SOC over 10 years.