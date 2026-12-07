# SE375 DOE Project: Statapult Screening Experiment

**Team:** CDT Emma Esquivel, CDT Ethan Washington | **Section:** H1 | **Instructor:** LTC Krueger

**Project presentation video:** https://teams.microsoft.com/l/meetingrecap?driveId=b%215ReIUa1bwk6zSq5kk6fS3tkv0oHAZCxDhdkHDgm-pE23qx5f_cZfSYEa3CZm2VFA&driveItemId=012V3CJGIFIPKMKCDGERGL2PCX6DBEIT5R&sitePath=https%3A%2F%2Fusarmywestpoint-my.sharepoint.com%2F%3Av%3A%2Fg%2Fpersonal%2Femma_esquivel_westpoint_edu%2FIQAFQ9TFCGYkTL08V_DCRE-xAWBU-68jKaW663j7In6OzEI&fileUrl=https%3A%2F%2Fusarmywestpoint-my.sharepoint.com%2Fpersonal%2Femma_esquivel_westpoint_edu%2FDocuments%2FRecordings+1%2FCall+with+Washington%2C+Ethan+A+CDT+2028-20261206_215836-Meeting+Recording.mp4%3Fweb%3D1&threadId=19%3A42c13291-4375-42e4-a703-38de014a1fa1_f5515f9b-1f52-4e02-a015-8e9ca2e82729%40unq.gbl.spaces&organizerId=f5515f9b-1f52-4e02-a015-8e9ca2e82729&tenantId=99ff8811-3517-40a9-bf10-45ea0a321f0b&callId=a83dd103-105c-479b-b90f-b2e6904ff628&threadType=OneOnOneChat&meetingType=Adhoc&subType=RecapSharingLink_RecapCore&recapType=RecordingAndTranscript



---

## 1. Problem

The goal of this project was to run a screening experiment to identify which Statapult factors significantly affect launch distance, determine whether any notable interactions exist, and use the results to build a targeting solution for a target **55 in** from the end of the Statapult. Five factors could be varied: hook position, stop angle pin, tension pin, arm angle before release, and projectile type. We were limited to 32 data points and required to replicate.

## 2. Experimental Design

We ran a **2⁵⁻¹ fractional factorial design** (16 treatment combinations, 2 replicates, 32 shots) with generator **E = ABCD**, in randomized run order.

| Code | Factor | Low (−1) | High (+1) |
|---|---|---|---|
| A | Hook Position | #2 | #4 |
| B | Stop Angle Pin | #2 | #5 |
| C | Tension Pin | #1 | #3 |
| D | Arm Angle | 150° | 170° |
| E | Projectile Type | Smooth | Hollow |

**Why this design:** A full 2⁴ factorial (Design A) would have required fixing projectile type, even though Lesson 22 data showed it affects distance. The half fraction screens all five factors and all two-factor interactions for the same 32 shots.

**Alias structure:** This is a Resolution V design. Main effects are aliased with four-factor interactions, and each two-factor interaction is aliased with a three-factor interaction (e.g., A:B = CDE, B:D = ACE). We assume three-factor and higher interactions are negligible.

**Held constant:** distance measured from the base of the Statapult to first point of impact; same shooter, same rubber band; bucket kept on the arm.

## 3. Data Collection

Our proposal assigned CDT Esquivel as shooter and CDT Washington as recorder. CDT Esquivel was absent on data collection day, so CDT Knox served as the shooter for all 32 shots and CDT Washington recorded each distance in our pre-made, randomized Excel data sheet. Because one person launched every shot, the "same shooter" condition was still held constant. 

![Residuals vs run order](figures/residuals_run_order.png)

Residuals show no trend over run order, so we found no evidence of steady rubber band fatigue. Runs 3–8 were all slightly short, suggesting a brief warm-up effect, and the largest residuals (runs 19, 20, 28) occurred in the second half of collection.

## 4. Results

### 4.1 Full model

We fit a model with all 5 main effects and all 10 two-factor interactions (`lm(distance ~ (A + B + C + D + E)^2)`). Because this uses all 15 degrees of freedom from the 16 unique runs, the residual error comes entirely from replication.

**R² = 0.986, residual SE = 3.88 in (16 df), F(15,16) = 75.6, p < 0.001**

| Term | Effect (in) | p-value |
|---|---|---|
| D (Arm Angle) | +33.75 | < 0.001 |
| B:D (Stop × Arm) | −24.25 | < 0.001 |
| C (Tension) | −13.00 | < 0.001 |
| A:B (Hook × Stop) | +10.50 | < 0.001 |
| B:C (Stop × Tension) | +5.75 | < 0.001 |
| C:E (Tension × Projectile) | +4.75 | 0.003 |
| A (Hook) | −4.00 | 0.010 |
| E (Projectile) | +3.75 | 0.015 |
| A:D (Hook × Arm) | −3.75 | 0.015 |
| B:E (Stop × Projectile) | −3.50 | 0.021 |
| D:E (Arm × Projectile) | +3.00 | 0.044 |
| C:D, A:C, B, A:E | ≤ 2.0 | > 0.16 |

*Effect = 2 × regression coefficient (change in distance from low to high level).*

### 4.2 Half-normal plot

![Half-normal plot](figures/half_normal.png)

Four effects clearly separate from the noise line: **D, B:D, C, and A:B**, with **B:C** at the edge. The remaining effects fall along the line near zero.

### 4.3 Main effects and the key interaction

![Main effects](figures/main_effects.png)

Arm angle is the dominant factor (+34 in), followed by tension (−13 in). Stop pin appears to have almost no effect on its own (p = 0.59), but the interaction plot shows why:

![Stop x Arm interaction](figures/interaction_stop_arm.png)

With **stop #2**, raising arm angle from 150° to 170° adds about **58 in**. With **stop #5**, it adds only about **9.5 in**. Stop #5 makes distance far less sensitive to arm angle, which is the hardest factor to set precisely.

### 4.4 Reduced model

A reduced model with the terms from the half-normal plot (A, B, C, D, A:B, B:C, B:D) still explains 95% of the variation (**R² = 0.950**), but the residual SE rises from 3.9 to **6.0 in**. A partial F-test showed the eight dropped terms are jointly significant (**F(8,16) = 5.25, p = 0.002**).

- **Screening conclusion:** the reduced model terms are the factors that drive distance.
- **Targeting prediction:** we used the full model, because dropping real effects would bias the prediction.

### 4.5 Model diagnostics

![Diagnostics](figures/diagnostics_full.png)

Residuals scatter evenly around zero with no funnel or curvature, the Q-Q plot is approximately linear, and the scale-location plot is roughly flat. The residuals vs. leverage panel is omitted by R because every point has equal leverage (0.5) in this balanced, saturated design.

## 5. Targeting Solution

We predicted all 32 factor combinations (including the 16 not run) from the full model, with a 95% prediction interval for the **average of 3 shots**: SE = √(σ²/3 + SE_fit²).

| Setting | Tested? | Predicted | 95% PI | Replicate shots |
|---|---|---|---|---|
| Hook #4, Stop #5, Tension #3, 170°, Hollow | Yes | 55.0 | 47.5 – 62.5 | 60, 50 |
| **Hook #2, Stop #5, Tension #1, 170°, Hollow** | **Yes** | **56.5** | **49.0 – 64.0** | **55, 58** |
| Hook #4, Stop #5, Tension #1, 170°, Smooth | Yes | 59.0 | 51.5 – 66.5 | 58, 60 |

**Selected setting: Hook #2, Stop #5, Tension #1, 170°, Hollow ball.** Although the first setting predicts exactly 55 in, its two replicates differed by 10 in. The selected setting was only 1.5 in from the target, its replicates agreed within 3 in, and it was a tested combination rather than a model-only prediction. Stop #5 also makes the shot robust to arm angle error (≈0.5 in per degree vs. ≈2.9 in per degree at stop #2).

### Targeting Day result

![Targeting result](figures/targeting_result.png)

| Predicted | 95% PI | Actual shots | Actual mean | Miss vs. 55 in |
|---|---|---|---|---|
| 56.5 in | 49.0 – 64.0 | 58, 58, 54 | **56.3 in** | **+1.3 in** |

*Note: Targeting Day distances were not recorded at the time; the values above are recalled.

The actual mean landed within 0.2 in of the prediction and inside the 95% interval, and the shot-to-shot SD (3.1 in) was consistent with the model's σ (3.9 in).

## 6. Conclusions and Recommendations

1. **Arm angle and tension pin** are the primary drivers of distance; **stop pin** matters through its strong interaction with arm angle.
2. For targeting, **use stop #5**: it narrows the range of outcomes and reduces sensitivity to arm angle setting error.
3. The model's prediction was validated on Targeting Day (56.3 in actual vs. 56.5 in predicted).
4. The remaining 1.5 in bias could be reduced by lowering arm angle to roughly 167°, but this is small relative to the ~3–4 in shot-to-shot variability, which is the main limit on accuracy.
5. **Limitations:** two-factor interactions are aliased with three-factor interactions; the model assumes constant variance, but replicate spread differed between settings; variability appeared larger in the second half of collection.

## 7. Repository Structure

```
code/
  01_screening_analysis.R  #  load, code factors, check design, full/reduced models, half-normal, main effects, interaction, diagnostics
  02_targeting_solution.R  # predictions for all 32 combinations, Targeting Day validation
data/
  statapult_doe.csv        # experimental data (32 shots) — used by the code
  SE375_data collection.xlsx  # original data collection workbook (Design A not run)
  SE375_data collection.csv  # original data collection workbook (Design A not run)
  targeting_day.csv #values we recorded on targeting day

figures/                   # all figures, generated by the code
```

**To reproduce:** open the project in RStudio and run the scripts in `code/` in order. Requires the `tidyverse` and `here` package.

## 8. Documentation of Assistance
Claude. Assistance given to the author, AI. I used the following prompts in Claude: "read this" (with our project proposal and the SE375 project handout attached), followed by "Using the project handout and my project proposal, help me outline r code analysis to create a design that can ger as close to 55in as possible," and then step-by-step requests to load our data, build the analysis and figures, set up our GitHub repository, draft our Readme, organize our code, build our slides, and write this documentation. Claude summarized the remaining deliverables and generative AI rules from the handout and outlined an R analysis plan (data coding, screening model, targeting solution, and Targeting Day validation). Claude converted our Design B data from the Excel collection sheet to a CSV with renamed columns and wrote code to code the factors as −1/+1 and check the data against our design generator (E = ABCD). Claude then provided R code one step at a time, which I ran in RStudio: a mean and standard deviation table for each treatment combination, the full main effects and two-factor interaction model, a half-normal plot of effects, a reduced model with a partial F-test, residual diagnostics and a residuals vs. run order plot, predictions with 95% intervals for a 3-shot average across all 32 factor combinations, and the main effects, stop pin × arm angle interaction, and targeting result plots. Claude explained how to read the output, including converting coefficients to effects (2 × coefficient), the stop pin × arm angle interaction, the alias structure of our Resolution V design, why the full model is saturated and its residuals come in pairs, and why the residuals vs. leverage plot does not appear. From this I learned to use the reduced model for our screening conclusion and the full model for our targeting prediction, because the partial F-test showed the dropped terms were jointly significant. Claude compared the predicted settings near 55 in using replicate consistency and explained that stop #5 makes distance less sensitive to arm angle error, which supported the targeting setting our team used on Targeting Day. After I pasted my rough draft code, Claude reorganized it into two self-contained scripts (01_screening_analysis.R and 02_targeting_solution.R) with numbered sections and comments. Claude removed console symbols and pasted output that kept the script from running, removed duplicated code, stored each plot as an object so the correct figure is saved to the figures folder, and changed the file paths to use the here package so the scripts find the data folder from any working directory. Claude also fixed an error it had introduced, where a prediction object and a new column shared the same name, and updated the scripts and Readme with our confirmed Targeting Day distances. Claude built our presentation slides from our results, styled them to match the West Point banner template from a previous course presentation I provided, and drew the interaction and Targeting Day charts from our data. Claude explained how to upload our files to GitHub through the browser, drafted our Readme from our results (which I reviewed and edited), and added our data collection details. Anthropic, (https://claude.ai). West Point, NY, 06DEC2026.
