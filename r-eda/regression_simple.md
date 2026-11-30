# Simple Linear Regression & Model Diagnostics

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

## Why Learn Simple Linear Regression in Data Analytics?

Visualizations let you spot relationships, but statistical models let you quantify them. Imagine you are studying consumer spending patterns, real estate valuations, or computer hardware performance:
* You notice that larger houses sell for more. 
* To make a precise business decision, you need to answer a concrete question: *"For every additional square foot of space, how many dollars does the sales price increase on average?"*
* You notice that higher processor clock speeds yield better performance. You need to know: *"Exactly how much performance is gained per megahertz of speed?"*

A statistical model is a mathematical formula that relates an outcome with one or more explanatory variables:

$$Y = f(X) + \epsilon$$

Where:
* **$Y$**: The response (outcome or dependent variable).
* **$f$**: The model function capturing systematic relationships.
* **$X$**: The predictor (explanatory or independent variable).
* **$\epsilon$**: The random noise (errors or variables not captured).

Fitting a model means selecting a specific formula from a general family of functions that is "closest" to the observed data. The goal of a model is not to uncover a "true" physical law, but to **discover a simple, reliable approximation of reality that remains useful for prediction and decision-making.**

---

## Part 1: The Linear Model and OLS Fitting

The most fundamental class of statistical models is the linear model, assuming $y$ can be explained by a linear combination of inputs:

$$y = a_0 + a_1 x$$

Where $a_0$ is the intercept and $a_1$ is the slope. In R, we fit linear models using the built-in **`lm()`** function, utilizing formula syntax **`response ~ predictor`**:

```r
library(tidyverse)
library(modelr) # Makes linear models tidy-compatible

# Fit linear model regressing y on x
mdl <- lm(y ~ x, data = sim1)
print(mdl)
```

### Ordinary Least Squares (OLS)
`lm()` selects intercept ($\hat{a}_0$) and slope ($\hat{a}_1$) values that minimize the **Sum of Squared Errors (SSe)**, representing the cumulative squared distances between observed and predicted values:

$$\text{SSe} = \sum_{i=1}^{n} \big[ y_i - (\hat{a}_0 + \hat{a}_1 x_i) \big]^2$$

---

## Part 2: Programmatic Predictions and Diagnostics

Once a model is fit, we can extract predicted values ($\hat{y}$) and errors (residuals). The tidyverse **`modelr`** package provides helper functions that append these metrics directly to our tibble without disrupting pipes:

```r
# Add predictions (pred) and residuals (resid) columns
sim1_diagnostics <- sim1 |>
  add_predictions(mdl) |>
  add_residuals(mdl)

print(head(sim1_diagnostics))
# # A tibble: 6 x 4
#       x     y  pred   resid
#   <int> <dbl> <dbl>   <dbl>
# 1     1  4.26  6.27 -2.01  
# 2     1  5.12  6.27 -1.15  
# 3     1  7.31  6.27  1.04  
```

The residual represents the part of the outcome that the model cannot predict:

$$\text{resid}_i = y_i - \hat{y}_i = y_i - (\hat{a}_0 + \hat{a}_1 x_i)$$

If a model successfully captures all systematic patterns, the residuals should look like random, normally distributed noise around a mean of zero. If residuals show patterns, there is more modeling work to do!

You can also pass a brand-new grid tibble into `add_predictions(mdl)` to evaluate predictions at specific input values (such as $x = 0, 5, 10$):

```r
# Predict y for specific new values of x
tibble(x = c(0, 5, 10)) |>
  add_predictions(mdl)
```

---

## Part 3: Deconstructing the `summary.lm()` Output

To interpret regression results, call **`summary(mdl)`**:

```r
summary(mdl)
```

### Key Summary Components:

#### A. The Coefficients Block

| Term | Estimate (`sim1`) | Std. Error | t value | `Pr(>|t|)` | Analytical Meaning |
| :--- | :---: | :---: | :---: | :---: | :--- |
| `(Intercept)` | `4.22082` | `0.86884` | `4.858` | `1.05e-05 ***` | Expected $y$ when $x = 0$ ($\hat{a}_0$) |
| `x` | `2.05153` | `0.14001` | `14.653` | `< 2e-16 ***` | Average change in $y$ per 1-unit increase in $x$ ($\hat{a}_1$) |

* **Estimate**: The computed OLS parameters.
* **Std. Error**: Standard deviation of the parameter estimate, measuring estimation uncertainty.
* **t value**: The Student t-statistic ($\text{Estimate} / \text{Std. Error}$).
* **Pr(>|t|)**: The p-value testing the null hypothesis ($a_1 = 0$). A p-value $< 0.05$ indicates statistical significance.

#### B. The Residuals Section
Provides quantile distributions (Min, 1Q, Median, 3Q, Max) of errors. For valid linear models, we expect residuals normally distributed around zero:
* Median should be close to 0.
* Min and Max magnitudes should be similar.
* 1Q and 3Q should have similar absolute values.

#### C. Goodness-of-Fit Section
* **Degrees of Freedom (DF)**: Number of observations ($N$) minus number of estimated parameters ($p$).
* **Residual Standard Error (RSE)**: Standard deviation of residuals, measuring typical prediction error.
* **Multiple R-squared ($R^2$)**: The proportion of response variance explained by the model:
  
  $$R^2 = 1 - \frac{\text{SSe}}{\text{SSy}}$$
  
  Where **$\text{SSy} = \sum (y_i - \bar{y})^2$** is the sum of squared differences from the mean.
  * *Important rule*: Adding more variables to a model always increases $R^2$, even if those variables are useless!
* **F-statistic**: Tests the joint hypothesis that all coefficients are simultaneously zero.

```r
# Verify SSy, SSe, and R-squared directly from sim1 residuals
sim1_diag <- sim1 |> add_residuals(mdl)
SSy <- sum((sim1_diag$y - mean(sim1_diag$y))^2)
SSe <- sum(sim1_diag$resid^2)
R2_manual <- 1 - (SSe / SSy)

c(manual_R2 = R2_manual, summary_R2 = summary(mdl)$r.squared)
```

### Regression Diagnostics Checklist

| Diagnostic Check | Healthy OLS Pattern | Warning Sign | Next Modeling Step |
| :--- | :--- | :--- | :--- |
| **Residuals Histogram** | Bell-shaped and centered near `0` | Strong skew or multiple peaks | Try `log()` transforms or check missing variables |
| **Residuals vs. Fitted Plot** | Random cloud around `y = 0` | Funnel shape (heteroscedasticity) or curve | Transform outcome/predictors or add non-linear terms |
| **Clustering in Residuals** | Uniform scatter across $x$ | Distinct separated bands/clusters | Include missing categorical grouping variables (Chapter 19) |
| **Slope `Pr(>|t|)`** | `< 0.05` (statistically significant) | `> 0.05` (indistinguishable from noise) | Re-evaluate or prune unnecessary predictors |

---

## Part 4: Case Study 1: CPU Hardware Performance

Let's model raw hardware performance (`perf`) based on clock frequency (`clock`) using processor benchmark data:

```r
# Fit CPU model
cpu_model <- lm(perf ~ clock, data = int00.dat)
summary(cpu_model)
```

### Visualizing the Fit and Residuals
We plot the fitted line over the points and evaluate the residual distributions:

```r
# Plot OLS line
ggplot(int00.dat, aes(x = clock, y = perf)) +
  geom_point() +
  geom_smooth(method = "lm", color = "red")

# Plot residuals histogram
int00.dat |>
  add_residuals(cpu_model) |>
  ggplot(aes(x = resid)) +
  geom_histogram(bins = 20)
```

The resulting histogram is severely skewed to the right, showing non-normal residual errors.

### Residual vs. Predicted Scatter Plots
For linear regression to be valid, prediction errors must be independent. Plotting residuals against predicted values is crucial:

```r
int00.dat |>
  add_residuals(cpu_model) |>
  add_predictions(cpu_model) |>
  ggplot(aes(x = pred, y = resid, color = clock)) +
  geom_point() +
  geom_hline(yintercept = 0, linetype = "dashed", color = "red")
```

This diagnostic plot reveals major problems:
1. **Heteroscedasticity**: The range of residuals widens as predictions increase (increasing error variance).
2. **Clustering**: Distinct groups of residuals appear.
3. *Insight*: Clock speed alone is insufficient. We must account for other variables, such as `cores`, using multiple linear regression.

---

## Part 5: Case Study 2: Diamond Price Transformation

Let's examine how weight (`carat`) relates to diamond `price`:

```r
ggplot(diamonds, aes(x = carat, y = price)) +
  geom_point(alpha = 0.2) +
  geom_smooth(color = "red")
```

The scatter plot shows a curved relationship. Fitting a simple straight line is inappropriate because prices rise exponentially with size.

### Feature Engineering: The Log-Log Transformation
By applying a logarithmic transformation to both axes, we convert the exponential relationship into a highly linear model:

```r
# Plot log-log relationship
ggplot(diamonds, aes(x = log(carat), y = log(price))) +
  geom_point(alpha = 0.2) +
  geom_smooth(method = "lm", color = "blue")

# Fit transformed model
log_model <- lm(log(price) ~ log(carat), data = diamonds)
summary(log_model)
```

The log-log transformation yields:
* A highly linear scatter.
* An exceptionally high $R^2$ value ($>0.93$).
* Normally distributed, zero-centered residuals histogram!

---

## Hands-on Exercises

### Exercise 1 (Warmup): Fitting OLS & Generating Grid Predictions on `sim1`
**How do we fit a linear model, verify how R calculates its $t$-statistics, and predict outcomes for new input values?**

*Analytical Guidance*:
Explore OLS regression on `modelr::sim1`:
1. Fit `mdl <- lm(y ~ x, data = sim1)` and extract the coefficient table via `summary(mdl)$coefficients`.
2. Compute `Estimate / Std. Error` to verify it matches the `t value` column.
3. Pass a new grid `tibble(x = c(0, 10, 20))` into `add_predictions(mdl)` to inspect the predicted `y` values.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)
library(modelr)

mdl <- lm(y ~ x, data = sim1)
coef_tbl <- summary(mdl)$coefficients
print(coef_tbl)

# Verify t value = Estimate / Std. Error
print(coef_tbl[, "Estimate"] / coef_tbl[, "Std. Error"])

# Predict y on a custom grid of x values
tibble(x = c(0, 10, 20)) |>
  add_predictions(mdl)
```
</details>

---

### Exercise 2 (Basic): Computing $R^2$ Manually on `mpg`
**How can we calculate $\text{SSy}$, $\text{SSe}$, and $R^2$ from scratch using `add_residuals()` to verify how much variance in highway mileage is explained by engine displacement?**

*Analytical Guidance*:
Regress highway mileage on engine size:
1. Fit `mpg_lm <- lm(hwy ~ displ, data = mpg)` and attach residuals using `add_residuals(mpg_lm)`.
2. Compute `SSy <- sum((mpg_diag$hwy - mean(mpg_diag$hwy))^2)` and `SSe <- sum(mpg_diag$resid^2)`.
3. Compute `1 - SSe / SSy` and confirm it matches `summary(mpg_lm)$r.squared`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)
library(modelr)

mpg_lm <- lm(hwy ~ displ, data = mpg)
mpg_diag <- mpg |> add_residuals(mpg_lm)

SSy <- sum((mpg_diag$hwy - mean(mpg_diag$hwy))^2)
SSe <- sum(mpg_diag$resid^2)
R2_manual <- 1 - (SSe / SSy)

c(manual_R2 = R2_manual, summary_R2 = summary(mpg_lm)$r.squared)
```
</details>

---

### Exercise 3 (Applied): Exploring Carat-Price Linear Models
**How does a simple linear model behave when predicting diamond prices based on carat weight, and what are its standard error limits?**

*Analytical Guidance*:
Fit a non-transformed model. Your analysis should:
1. Load the `tidyverse` library.
2. Fit a basic linear regression predicting `price` based on `carat` using the `diamonds` dataset, storing it in `diamonds_lm`.
3. Print the `summary(diamonds_lm)` to extract coefficients, R-squared values, and residual standard errors.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)

# Fit simple model
diamonds_lm <- lm(price ~ carat, data = diamonds)

# Inspect summary
summary(diamonds_lm)

# Observe: 
# Carat slope is roughly 7756 (price increases by ~$7,756 per carat)
# R-squared is roughly 0.85
# Residual standard error is very high (~$1,549), indicating large prediction errors.
```
</details>

---

### Exercise 4 (Intermediate): Evaluating Residual Normality & Heteroscedasticity
**How can we diagnose whether our simple carat-price model violates linear regression assumptions by analyzing residual error distributions and fitted-vs-residual scatter plots?**

*Analytical Guidance*:
Generate and plot model residuals. Your analysis should:
1. Load `library(tidyverse)` and `library(modelr)`.
2. Fit `diamonds_lm <- lm(price ~ carat, data = diamonds)`.
3. Append both predictions and residuals to `diamonds` using **`add_predictions()`** and **`add_residuals()`**.
4. Plot a histogram of `resid` using `geom_histogram()`, and create a second diagnostic scatter plot of `pred` vs. `resid` with a horizontal dashed reference line at `0`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)
library(modelr)

# Refit model
diamonds_lm <- lm(price ~ carat, data = diamonds)
diamonds_diag <- diamonds |>
  add_predictions(diamonds_lm) |>
  add_residuals(diamonds_lm)

# 1. Histogram of residuals
ggplot(diamonds_diag, aes(x = resid)) +
  geom_histogram(bins = 50, fill = "royalblue", color = "white") +
  labs(title = "Residual Distribution of Untransformed Carat Model",
       x = "Residual Error ($)", y = "Count") +
  theme_minimal()

# 2. Residuals vs. Predicted Values
ggplot(diamonds_diag, aes(x = pred, y = resid)) +
  geom_point(alpha = 0.15, color = "steelblue") +
  geom_hline(yintercept = 0, linetype = "dashed", color = "red") +
  labs(title = "Residuals vs. Predicted Price (Notice Funnel Shape & Curvature)",
       x = "Predicted Price ($)", y = "Residual ($)") +
  theme_minimal()
```
</details>

---

### Exercise 5 (Challenge): Log-Log Feature Engineering & Back-Transformed Predictions
**How much does a log-log transformation improve our diamond price model, and how do we convert log-scale predictions back into dollar estimates?**

*Analytical Guidance*:
Compare linear vs. log-log models on `diamonds`:
1. Fit `raw_mdl <- lm(price ~ carat, data = diamonds)` and `log_mdl <- lm(log(price) ~ log(carat), data = diamonds)`.
2. Compare `summary(raw_mdl)$r.squared` vs. `summary(log_mdl)$r.squared`.
3. Create `new_gems <- tibble(carat = c(0.5, 1.0, 1.5, 2.0))`, add log-price predictions using `add_predictions(log_mdl)`, and back-transform `pred` into dollars via `predicted_usd = exp(pred)`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)
library(modelr)

raw_mdl <- lm(price ~ carat, data = diamonds)
log_mdl <- lm(log(price) ~ log(carat), data = diamonds)

c(
  raw_R2 = summary(raw_mdl)$r.squared,
  log_log_R2 = summary(log_mdl)$r.squared
)

# Back-transform log(price) predictions into USD via exp()
tibble(carat = c(0.5, 1.0, 1.5, 2.0)) |>
  add_predictions(log_mdl) |>
  mutate(predicted_usd = round(exp(pred), 2))
```
</details>
