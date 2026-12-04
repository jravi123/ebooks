# Multiple Linear Regression & Predictor Selection

```r Notice="" block=setup
library(tidyverse)
library(modelr)

processors <- read.csv("https://raw.githubusercontent.com/jravi123/ebooks/main/r-eda/dataset/all-data.csv")

get_column <- function(x, y) {
  benchmark <- paste(paste("Spec", x, sep = ""), "..average.base.", sep = "")
  ix <- !is.na(processors[, benchmark])
  return(processors[ix, y])
}

extract_data <- function(benchmark) {
  temp <- paste(paste("Spec", benchmark, sep = ""), "..average.base.", sep = "")
  perf <- get_column(benchmark, temp)
  max_perf <- max(perf)
  min_perf <- min(perf)
  range <- max_perf - min_perf
  nperf <- 100 * (perf - min_perf) / range

  clock <- get_column(benchmark, "Processor.Clock..MHz.")
  threads <- get_column(benchmark, "Threads.core")
  cores <- get_column(benchmark, "Cores")
  TDP <- get_column(benchmark, "TDP")
  transistors <- get_column(benchmark, "Transistors..millions.")
  dieSize <- get_column(benchmark, "Die.size..mm.2.")
  voltage <- get_column(benchmark, "Voltage..low.")
  featureSize <- get_column(benchmark, "Feature.Size..microns.")
  channel <- get_column(benchmark, "Channel.length..microns.")
  FO4delay <- get_column(benchmark, "FO4.Delay..ps.")
  L1icache <- get_column(benchmark, "L1..instruction...on.chip.")
  L1dcache <- get_column(benchmark, "L1..data...on.chip.")
  L2cache <- get_column(benchmark, "L2..on.chip.")
  L3cache <- get_column(benchmark, "L3..on.chip.")

  return(data.frame(
    nperf, perf, clock, threads, cores, TDP, transistors, dieSize,
    voltage, featureSize, channel, FO4delay, L1icache, L1dcache, L2cache, L3cache
  ))
}

int92.dat <- extract_data("Int1992")
int00.dat <- extract_data("Int2000")
```

## Why Learn Multiple Linear Regression?

A single predictor variable rarely captures the full picture. To make reliable predictions and decisions, we often need to model several predictors together. For example:
* A processor's performance depends on its clock frequency, core count, thread count, fabrication architecture, and cache sizes.
* A diamond's price depends on its carat weight, cut quality, color grade, and clarity rating.

Multiple linear regression expands our mathematical framework to model outcomes as a linear combination of several predictors:

$$y = a_0 + a_1 x_1 + a_2 x_2 + \dots + a_k x_k + \epsilon$$

Where:
* **$y$**: The continuous outcome.
* **$a_0$**: The intercept.
* **$a_1, \dots, a_k$**: The slope coefficients for each respective predictor $x_i$.
* **$\epsilon$**: Random noise.

This allows us to isolate the impact of one variable while holding all other confounding variables constant.

---

## Part 1: Modeling Categorical Predictors

When we include a categorical variable in a linear regression, R cannot perform mathematical operations on text categories (such as "apple", "banana", "orange"). Instead, it automatically converts categories into binary indicator columns known as **dummy variables** or **treatment contrasts**.

### The Mathematical Dummy Formula
Consider a categorical variable $x$ with four categories: `a`, `b`, `c`, and `d`. When we regress $y$ on $x$, R fits the following model:

$$y = a_0 + a_1\{x=b\} + a_2\{x=c\} + a_3\{x=d\}$$

Where each bracketed term represents a binary indicator:
* **$\{x=b\}$**: Equal to $1$ if the observation belongs to category `b`, and $0$ otherwise.
* **$\{x=c\}$**: Equal to $1$ if the observation belongs to category `c`, and $0$ otherwise.
* **$\{x=d\}$**: Equal to $1$ if the observation belongs to category `d`, and $0$ otherwise.

### The Reference Level (Baseline)
Notice that there is no indicator variable for category `a` (R creates $K - 1 = 3$ dummy columns for $K = 4$ categories). Because every row belongs to one category, $\{x=a\} + \{x=b\} + \{x=c\} + \{x=d\} = 1$, so including $\{x=a\}$ alongside the intercept column of $1$s would cause **perfect multicollinearity** (the *dummy variable trap*). Instead, R omits category `a` as the **Reference Level** or baseline:
* When $x = a$, all indicator variables are $0$.
* Therefore, the expected outcome is simply:

  $$\mathbb{E}(y \mid x=a) = a_0$$

* The intercept **$a_0$ represents the average value of the reference level** (the mean of group `a`).
* For other groups (e.g., $x=b$), the expected value is:

  $$\mathbb{E}(y \mid x=b) = a_0 + a_1$$

* The coefficients $a_1, a_2, a_3$ represent the **relative offsets** (differences in means) between that specific group and the reference level.

### Visualizing Dummy Variables with `model_matrix()`
We can inspect the numerical columns R creates using **`model_matrix()`**:

```r
library(tidyverse)
library(modelr)

# View the underlying model matrix columns
sim2 |>
  model_matrix(y ~ x) |>
  print()
# # A tibble: 10 x 4
#   `(Intercept)`   xb    xc    xd
#           <dbl> <dbl> <dbl> <dbl>
# 1             1     0     0     0  # Belongs to reference category 'a'
# 2             1     1     0     0  # Belongs to category 'b'
# 3             1     0     1     0  # Belongs to category 'c'

# Verify that Intercept = mean(y[x == 'a']) and xb = mean(y[x == 'b']) - mean(y[x == 'a'])
sim2_mdl <- lm(y ~ x, data = sim2)
print(coef(sim2_mdl))

sim2 |>
  group_by(x) |>
  summarize(group_mean = mean(y))
```

---

## Part 2: Categorical vs. Continuous Modeling (The CPU Case Study)

In our previous EDA of computer hardware, we found that clock speed alone left unexplained patterns in performance. Let's add processor `cores` as a predictor. We have two choices: treat `cores` as a categorical factor, or treat it as a continuous variable.

### Option A: Cores as a Categorical Factor
If we treat `cores` as a categorical variable using `factor(cores)`, R treats each core configuration as an independent group, fitting distinct intercepts:

```r
# Regress performance on clock speed and cores (as factor)
cpu_cat_model <- lm(perf ~ clock + factor(cores), data = int00.dat)
summary(cpu_cat_model)
```

The resulting model fits **three parallel regression lines** with identical `clock` slope ($\hat{a}_1 = +0.460$) and shifted intercepts:
* $\text{perf} = a_0 + a_1 \cdot \text{clock}$ when $\text{cores} = 1$ (baseline intercept $\hat{a}_0 = +113.4$)
* $\text{perf} = (a_0 + a_2) + a_1 \cdot \text{clock}$ when $\text{cores} = 2$ (shifted upward by $\hat{a}_2 = +493.3$)
* $\text{perf} = (a_0 + a_3) + a_1 \cdot \text{clock}$ when $\text{cores} = 4$ (shifted upward by $\hat{a}_3 = +1185.7$)

```r
int00.dat |>
  add_predictions(cpu_cat_model) |>
  ggplot(aes(x = clock, color = factor(cores))) +
  geom_point(aes(y = perf)) +
  geom_line(aes(y = pred), linewidth = 1.2) +
  labs(title = "Cores modeled as Categorical Groups", y = "SPEC Performance")
```

### Option B: Cores as a Continuous Predictor
If we treat `cores` as a continuous numeric column, R fits a single baseline intercept and scales performance linearly:

```r
# Regress performance on clock and cores (as continuous)
cpu_cont_model <- lm(perf ~ clock + cores, data = int00.dat)
summary(cpu_cont_model)
```

In this case:
* The slope of `cores` is roughly **$+431.2$**.
* This means that adding one core is modeled to increase performance by a fixed linear step of $431.2$ points, regardless of whether we move from 1 to 2 cores, or from 3 to 4 cores.
* This forces a constant linear step, whereas the categorical model allows the differences between groups to be non-linear.

| Predictor Treatment | R Formula Syntax | Model Behavior | Best Used When |
| :--- | :--- | :--- | :--- |
| **Categorical (`factor`)** | `y ~ clock + factor(cores)` | Fits separate intercept offset per distinct level | Categories have few discrete levels or non-linear jumps |
| **Continuous Numeric** | `y ~ clock + cores` | Fits one constant slope across unit increases | Variable spans many numeric values with steady linear effect |

---

## Part 3: Predictor Selection & Stepwise Regression

When we have dozens of variables in a dataset, how do we select the best subset?

| Modeling Goal | Predictor Selection Strategy | Primary Pitfall |
| :--- | :--- | :--- |
| **Interpretability** | Seek the smallest model that explains the data well | Dropping a true confounding variable |
| **Predictive Accuracy** | Include more informative predictors and compare adjusted $R^2$ | Overfitting noise or losing rows to missing values (`NA`) |

Always guide variable selection with domain knowledge, rather than relying blindly on automated algorithms.

![Underfitting, Good Fit, and Overfitting](images/over-under-fitting.png)

### The "Kitchen Sink" Model Failure
A common mistake is throwing every column into a model (`lm(perf ~ ., data = int00.dat)`). This fails on `int00.dat` for two reasons:
* **Severe missingness**: `int00.dat` has $256$ rows, but `L3cache` ($236$ `NA`s) and `TDP` ($186$ `NA`s) are missing for most chips. Because `lm()` drops any row containing an `NA` in any predictor, `perf ~ .` deletes **$253$ rows**, leaving only **$3$ complete rows** (`ALL 3 residuals are 0: no residual degrees of freedom!` and `13 not defined because of singularities`).
* **Target leakage**: `int00.dat` also contains `nperf`, which is an exact linear rescaling of `perf` ($0$ to $100$), forcing $R^2 = 1$.

### Applying Stepwise Regression and Domain Knowledge
To build a reliable model, we predict **`nperf`** (performance normalized from $0$ to $100$ so coefficients stay comparable across benchmark suites like `Int2000` and `Int1992`) using variables selected with domain knowledge:
1. Include `clock`, `threads`, `cores`, `transistors`, `dieSize`, `voltage`, `featureSize`, `channel`, and `FO4delay`.
2. Exclude irrelevant or mostly missing columns (`TDP` and `L3cache`).
3. Transform cache features: Computer architecture theory shows that cache miss rates are empirically proportional to the square root of the cache size. So, we include **$\sqrt{\text{L1icache}}$**, **$\sqrt{\text{L1dcache}}$**, and **$\sqrt{\text{L2cache}}$**.

![Backward Feature Elimination Loop](images/rfe_process.png)

Let's fit the full domain model:

```r
cpu_full_model <- lm(nperf ~ clock + threads + cores + transistors + 
                     dieSize + voltage + featureSize + channel + FO4delay + 
                     L1icache + sqrt(L1icache) + L1dcache + sqrt(L1dcache) + 
                     L2cache + sqrt(L2cache), data = int00.dat)
summary(cpu_full_model)
```

### The Pruning Cycle
Our goal is to iteratively remove insignificant predictors:
1. Identify the predictor with the highest insignificant p-value ($> 0.05$). Here, `FO4delay` has a p-value of $0.991$.
2. Drop this predictor using the R helper function **`update()`**, re-fit, and inspect the summary:

```r
# Drop FO4delay, then prune featureSize, transistors, and dieSize
cpu_model_2 <- update(cpu_full_model, . ~ . - FO4delay, data = int00.dat)
cpu_model_3 <- update(cpu_model_2, . ~ . - featureSize - transistors - dieSize, data = int00.dat)
summary(cpu_model_3)

# Complete backward elimination by dropping remaining insignificant terms (threads, cores)
cpu_model_final <- update(cpu_model_3, . ~ . - threads - cores, data = int00.dat)
summary(cpu_model_final)
```

3. **Effect on Missingness and Fit**: Dropping `featureSize`, `transistors`, and `dieSize` reduces deleted rows from $179$ to **$174$**, raises residual degrees of freedom from $61$ to **$70$**, and increases Adjusted $R^2$ from $0.9566$ to **$0.9591$**. Dropping `threads` ($p = 0.296$) and `cores` ($p = 0.114$) leaves a simpler final model where all $9$ remaining predictors have $p < 0.001$ (`df = 72`, Adjusted $R^2 = 0.9564$).

### Diagnosing Singularities (`NA` Coefficients)
What happens if a predictor is completely constant (zero variance, like `cores = 1` across every 1992 CPU in `int92.dat`), or is an exact linear combination of another column? R prints `NA` for that coefficient because it cannot estimate an independent slope:

```r
# Constant columns produce NA coefficients (1 not defined because of singularities)
constant_df <- tibble(x = c(1, 2, 3, 4), constant_col = 1, y = c(2, 4, 6, 8))
summary(lm(y ~ x + constant_col, data = constant_df))
```

---

## Hands-on Exercises

### Exercise 1 (Warmup): Verifying Reference Levels & Dummy Offsets on `sim2`
**How does R's `lm()` encode categorical predictors, and how can we confirm that group means match the regression coefficients?**

*Analytical Guidance*:
Inspect dummy-variable encoding in `modelr::sim2`:
1. Inspect the design matrix using `model_matrix(sim2, y ~ x)`.
2. Fit `sim2_mdl <- lm(y ~ x, data = sim2)` and print its coefficients.
3. Group `sim2` by `x`, compute `mean_y = mean(y)` and `offset_from_a = mean_y - first(mean_y)`, and confirm the offsets match the `xb`, `xc`, and `xd` slopes.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)
library(modelr)

model_matrix(sim2, y ~ x) |> head(6)

sim2_mdl <- lm(y ~ x, data = sim2)
print(coef(sim2_mdl))

sim2 |>
  group_by(x) |>
  summarize(mean_y = mean(y)) |>
  mutate(offset_from_a = mean_y - first(mean_y))
```
</details>

---

### Exercise 2 (Basic): Multi-Variable Automobile Efficiency
**How do engine displacement, cylinder count, and vehicle drivetrain type interact to explain highway fuel efficiency in modern cars?**

*Analytical Guidance*:
Fit a multiple linear regression. Your analysis should:
1. Load `library(tidyverse)`.
2. Fit a model regressing highway mileage (`hwy`) on three predictors: engine size (`displ`), cylinder count (`cyl`), and drivetrain type (`drv`) using the `mpg` dataset. Store it in `mpg_multi_model`.
3. Print `summary(mpg_multi_model)` and explain the reference category for drivetrain type.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)

# Fit multiple regression
mpg_multi_model <- lm(hwy ~ displ + cyl + drv, data = mpg)

# Inspect model summary
summary(mpg_multi_model)

# Observe:
# Drivetrain has three categories: '4' (four-wheel), 'f' (front-wheel), and 'r' (rear-wheel).
# The Coefficients block displays 'drvf' and 'drvr', meaning '4' is the reference level.
# The intercept (33.09) is the baseline highway mileage for a 4WD car with zero displacement and cylinders.
# Holding all else constant, front-wheel drive cars ('drvf') gain ~5.04 MPG on average compared to 4WD.
```
</details>

---

### Exercise 3 (Applied): Visualizing Multi-variable Predictions
**How can we visualize the exact regression slope and categorical offsets computed by a parallel-lines model on a scatter plot?**

*Analytical Guidance*:
Plot the parallel multiple regression lines (`hwy ~ displ + drv`). Your analysis should:
1. Load `library(tidyverse)` and `library(modelr)`.
2. Fit `mpg_parallel_model <- lm(hwy ~ displ + drv, data = mpg)`. (Excluding `cyl` keeps predicted values on one clean straight line per `drv` level rather than zigzagging across cylinder counts.)
3. Append predictions to the `mpg` dataset using **`add_predictions()`**.
4. Plot the raw scatter points of displacement (`displ`) vs. highway mileage (`hwy`), color-coded by drivetrain type (`drv`).
5. Overlay the model predictions as distinct parallel lines using **`geom_line()`**, map the `y` aesthetic to `pred`, and color-code by `drv`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)
library(modelr)

# Fit parallel-lines model (one slope for displ, separate intercepts per drv)
mpg_parallel_model <- lm(hwy ~ displ + drv, data = mpg)

# Append predictions
mpg_predictions <- mpg |> add_predictions(mpg_parallel_model)

# Plot raw points and parallel model lines
ggplot(mpg, aes(x = displ, y = hwy, color = drv)) +
  geom_point(alpha = 0.5, size = 2) +
  geom_line(data = mpg_predictions, aes(y = pred), linewidth = 1.2) +
  labs(title = "Expected Highway Mileage by Drivetrain & Engine Size",
       subtitle = "Parallel OLS regression lines: hwy ~ displ + drv",
       x = "Engine Size (Liters)", y = "Highway MPG", color = "Drivetrain") +
  theme_minimal()
```
</details>

---

### Exercise 4 (Intermediate): Iterative Predictor Pruning with `update()` (`mtcars`)
**How do we simplify a multiple regression model with extra predictors step by step using `update()` without hurting adjusted $R^2$?**

*Analytical Guidance*:
Practice backward pruning on `mtcars`:
1. Fit `m1 <- lm(mpg ~ wt + hp + disp + drat, data = mtcars)` and print `summary(m1)`.
2. Use `update()` to drop `disp` (`m2 <- update(m1, . ~ . - disp)`) and then drop `drat` (`m3 <- update(m2, . ~ . - drat)`).
3. Compare `adj.r.squared` across `m1`, `m2`, and `m3` to verify that removing insignificant predictors keeps or improves the fit with fewer predictors.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
m1 <- lm(mpg ~ wt + hp + disp + drat, data = mtcars)
summary(m1)

m2 <- update(m1, . ~ . - disp)
m3 <- update(m2, . ~ . - drat)
summary(m3)

c(
  m1_adj_R2 = summary(m1)$adj.r.squared,
  m2_adj_R2 = summary(m2)$adj.r.squared,
  m3_adj_R2 = summary(m3)$adj.r.squared
)
```
</details>

---

### Exercise 5 (Challenge): Multi-Predictor Log-Price Diamond Model
**How much additional price variance can we explain in `diamonds` when we add categorical `cut` and `color` alongside `log(carat)` in a multiple regression?**

*Analytical Guidance*:
Build and compare a multi-predictor log-price model:
1. Prepare `diamonds_clean <- diamonds |> mutate(cut = factor(cut, ordered = FALSE), color = factor(color, ordered = FALSE))` so R uses standard treatment dummy variables instead of polynomial contrasts.
2. Fit `mdl_simple <- lm(log(price) ~ log(carat), data = diamonds_clean)` and `mdl_multi <- lm(log(price) ~ log(carat) + cut + color, data = diamonds_clean)`.
3. Compare their `adj.r.squared` values, then predict USD prices (`exp(pred)`) for a 1.0-carat `"Ideal"` `"D"` diamond vs. a 1.0-carat `"Fair"` `"J"` diamond.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)
library(modelr)

diamonds_clean <- diamonds |>
  mutate(
    cut = factor(cut, ordered = FALSE),
    color = factor(color, ordered = FALSE)
  )

mdl_simple <- lm(log(price) ~ log(carat), data = diamonds_clean)
mdl_multi  <- lm(log(price) ~ log(carat) + cut + color, data = diamonds_clean)

c(
  simple_adj_R2 = summary(mdl_simple)$adj.r.squared,
  multi_adj_R2  = summary(mdl_multi)$adj.r.squared
)

tibble(
  carat = c(1.0, 1.0),
  cut   = c("Ideal", "Fair"),
  color = c("D", "J")
) |>
  add_predictions(mdl_multi) |>
  mutate(predicted_usd = round(exp(pred), 2))
```
</details>
