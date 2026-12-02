# Simple Linear Regression & Model Diagnostics


```r-setup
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

---

# Learning Objectives

After today's lecture, you will understand:
* How to run simple linear regressions in R using **`lm()`**
* How to extract predictions and residuals using **`modelr`** (`add_predictions()`, `add_residuals()`)
* How to interpret every section of the **`summary.lm()`** output (coefficients, standard errors, $t$-values, $p$-values, residuals, and $R^2$)
* How to diagnose model assumptions and apply feature engineering on real datasets (CPU benchmarks and diamond prices)

These notes follow Chapters 1 and 3 of [Linear Regression Using R](https://conservancy.umn.edu/bitstream/handle/11299/189222/LinearRegressionUsingR2ed_fulltext.pdf?sequence=12&isAllowed=y).

---

# What Is a Statistical Model?

Visualizations let you spot relationships, whereas statistical models let you quantify them.

A **statistical model** is a mathematical formula that relates an outcome with one or more explanatory variables:

$$Y = f(X) + \epsilon$$

* **$Y$**: **Outcome** (response or dependent variable)
* **$f$**: **Model function** capturing systematic relationships
* **$X$**: **Explainer** (predictor, explanatory, or independent variable)
* **$\epsilon$**: **Noise** (random error or variation not captured by $f(X)$)

---

# Model Classes

The overarching mathematical form we allow for $f$ defines a **model class** (e.g., *linear models*, *polynomial curves*, *decision trees*, or *neural networks*).

In **simple linear regression**, we restrict $f$ to the **linear model class** of straight-line functions:

$$f(x) = a_0 + a_1 x$$

* Within this single model class, varying the **parameters** (intercept $a_0$ and slope $a_1$) produces infinitely many **candidate models** (individual lines). *(In ML notation, this is often written $y = wx + b$, with slope $w = a_1 = \Delta y / \Delta x$ and intercept $b = a_0$.)*

![Anatomy of a Simple Linear Regression Line](/assets/ebooks/ai-ml/linear_relation.png)

---

# Model Fitting

Once we choose a **model class** (such as $f(x) = a_0 + a_1 x$), **model fitting** (*parameter estimation*) is the process of finding the specific **parameter values** $(\hat{a}_0, \hat{a}_1)$, selecting the single candidate line within that class that best matches the observed data.

* The **fitted model** is the specific parameter setting within our chosen model class that comes "closest" to the data.
* This does **not** mean that the fitted model is the "true" underlying law of nature! In most real-world problems, there is no "true" model.

> **Key Principle:** The goal of a model is not to uncover absolute truth, but to discover a simple approximation that is still useful.

---

# Model Selection

Beyond estimating parameters *within* a single model class, we face a broader structural question: *which **model class** should we use in the first place?*

* Instead of the linear model class, we could select a non-linear **model class**, such as polynomial curves, tree ensembles, or neural networks ($\{f : f \text{ is a neural network}\}$).
* Choosing an appropriate **model class** is called **model selection**, which is distinct from **model fitting** (tuning parameters inside an already-chosen class).
* Model selection balances **interpretability**, **predictiveness**, and **simplicity** ("all models are wrong, but some are useful"). When the true pattern is curved, even the best-fitting straight line performs poorly:

![Non-Linear Relationship Where a Linear Model Class Fits Poorly](/assets/ebooks/ai-ml/nonlinear_relation.png)

---

# Modeling Setup: `modelr` and the `sim1` Dataset

To explore how simple linear regression works in R, we load the **`modelr`** package, which provides helper functions for integrating models seamlessly into `tidyverse` pipelines and includes a simple bivariate dataset called **`sim1`**:

```r
library(modelr)

# modelr includes a simple bivariate dataset called sim1:
sim1 |> print()
```

---

# Exploring the `sim1` Dataset

Let's first explore `sim1` visually using a scatter plot:

```r
ggplot(sim1, aes(x, y)) +
  geom_point(size = 2, color = "steelblue") +
  labs(title = "Bivariate Relationship in sim1")
```

The plot suggests a strong linear relationship, indicating that the simple linear **model class** ($y = a_0 + a_1 x$) is a promising choice.

---

# Guessing a Linear Model Visually

If we pick specific values for $a_0$ and $a_1$, we get a candidate prediction line. Let's plot various choices of $a_0$ and $a_1$ to visually see how well they fit:

```r
# Compare an initial guess (a0 = 4, a1 = 4) with a closer guess (a0 = 2, a1 = 2.5)
ggplot(sim1, aes(x, y)) +
  geom_abline(aes(intercept = 4, slope = 4), color = "red", linewidth = 1) +
  geom_abline(aes(intercept = 2, slope = 2.5), color = "darkgreen", linetype = "dashed", linewidth = 1) +
  geom_point(size = 2) +
  labs(subtitle = "Red: y = 4 + 4x | Dashed Green: y = 2 + 2.5x")
```

The line represents the value $\hat{y}$ that our model predicts for each value of $x$.

---

# Measuring Model Fit: Residuals

How do we quantify how well a candidate line fits the data?
* For each data point $(x_i, y_i)$, we measure the vertical discrepancy between the observed value $y_i$ and the predicted value $\hat{y}_i = a_0 + a_1 x_i$.
* The difference between the observed and predicted value is called the **residual**:

$$\text{resid}_i = y_i - \hat{y}_i = y_i - (a_0 + a_1 x_i)$$

* The residual is the component of the data that isn't predicted by our model.
* If we predicted the data perfectly ($\hat{y}_i = y_i$ for all $i$), every residual would equal zero, so smaller residual magnitudes indicate a closer fit (though fitting noisy data *too* perfectly with overly complex models causes overfitting).

---

# Fitting a Linear Model with `lm()`

In base R, the foundational command to fit linear models is **`lm()`**, which uses R's formula syntax denoted by `~`:

```
lm(y ~ x, data = sim1)
```

which reads: *"regress `y` on `x` using `sim1`"*.

```r
mdl <- lm(y ~ x, data = sim1) |> print()
```

This tells us that the best-fitting linear model has intercept $\hat{a}_0 = 4.221$ and slope $\hat{a}_1 = 2.052$.

---

# Why Is This the Best-Fitting Model? (OLS)

Over all possible candidate lines $(a_0, a_1)$ in our linear model class, the estimates $\hat{a}_0$ and $\hat{a}_1$ selected by `lm()` minimize the **Sum of Squared Errors (SSe)** using **Ordinary Least Squares (OLS)**:

$$\text{SSe} = \sum_{i=1}^{n} \big[ \underbrace{y_i}_{\text{observed}} - \underbrace{(\hat{a}_0 + \hat{a}_1 x_i)}_{\text{predicted}} \big]^2$$

![Visualizing Ordinary Least Squares (OLS)](/assets/ebooks/ai-ml/ols_visual.png)

---

# Plotting the Fitted OLS Line on `sim1`

Let's overlay `lm()`'s optimal OLS line ($\hat{a}_0 = 4.221$, $\hat{a}_1 = 2.052$) onto the `sim1` data:

```r
# Plot the OLS best-fit line (intercept = 4.221, slope = 2.052)
ggplot(sim1, aes(x, y)) +
  geom_point(size = 2) +
  geom_abline(intercept = coef(mdl)[1], slope = coef(mdl)[2], color = "blue", linewidth = 1)
```

---

# Generating Predictions with `add_predictions()`

We can use `modelr::add_predictions()` to append the model's predicted values ($\hat{y}_i$) as a new `pred` column in the original data frame:

```r
sim1 |>
  add_predictions(mdl) |>
  print()
```

---

# Exercise

Predicting $y$ When $x = 0$

**Question:** According to our fitted model `mdl`, what is the predicted value of $y$ when $x = 0$?

```r
mdl <- lm(y ~ x, data = sim1)
mdl


```

<details>
When $x = 0$, the predicted value $\hat{y}$ is simply the intercept $\hat{a}_0 \approx 4.221$.
</details>

---

# Summarizing the Linear Model

The main tool for inspecting a fitted `lm` object in detail is the **`summary()`** function:

```r
summary(mdl)
```

Let's break down each section of this output: **Coefficients**, **Residuals**, and **Goodness-of-Fit**.


In most analyses, the `Coefficients` table is the primary focus:

* **`Estimate`**: The estimated regression coefficients ($\hat{a}_0 = 4.2208$, $\hat{a}_1 = 2.0515$).
* **`Std. Error`**: Standard error of each coefficient estimate, measuring how much it is expected to vary across random samples (in a reliable fit, typically at least 5 to 10 times smaller than `Estimate`).
* **`t value`**: The $t$-test statistic, computed as the ratio of the estimate to its standard error:
  $$t = \frac{\text{Estimate}}{\text{Std. Error}}$$
  It measures how many standard errors the estimate is away from zero to test the null hypothesis $H_0: a_j = 0$ (no linear effect).
* **`Pr(>|t|)`**: The two-sided **$p$-value** (`Pr` = probability of observing $|T| > |t|$ under $H_0: a_j = 0$). Following *Linear Regression Using R* (Ch. 3), it gives the probability of observing a test statistic at least as extreme as $|t|$ purely by chance if the true coefficient were zero (not relevant to the model). Small values ($p < 0.05$, marked with `*`, `**`, `***`) let us reject $H_0$ and conclude the predictor is statistically significant (here, $p < 0.001$ for both).


---

# Deconstructing the `Residuals` Summary

Recall that $\text{resid}_i = y_i - \hat{y}_i$. Notice `summary(mdl)` prints `Min`, `1Q`, `Median`, `3Q`, `Max`, omitting the **mean** because the **mean of OLS residuals is always $0$**!

* **Why is the mean always $0$?** If the average residual were positive or negative, the line would sit systematically too low or too high, and shifting the intercept $a_0$ up or down would immediately shrink $\text{SSe}$. Thus OLS forces the line through $(\bar{x}, \bar{y})$ so positive residuals above the line and negative residuals below it cancel out exactly ($\sum \text{resid}_i = 0$).
* Because the mean is forced to $0$ mechanically, we check **symmetry** using the quantiles:
  * **Median** close to **zero**, with **`1Q` / `3Q`** and **`Min` / `Max`** having roughly equal magnitudes.
* **Residual Standard Error (RSE)** measures the typical size (standard deviation) of the residuals.

```r
mean(residuals(mdl)) # Always 0 (up to floating-point precision)
summary(residuals(mdl))
```

---

# Extracting & Inspecting Residuals

Using `modelr::add_residuals()`, we can append the residuals (`resid`) alongside `pred` directly to our dataset:

```r
sim1 |>
  add_residuals(mdl) |>
  add_predictions(mdl) |>
  print()
```

---

# Visualizing the Residual Distribution

If the model has done a good job of capturing systematic patterns in the data, the residuals should look like normally distributed random noise centered at zero:

```r
sim1 |>
  add_residuals(mdl) |>
  ggplot(aes(x = resid)) +
  geom_histogram(bins = 12, fill = "steelblue", color = "white") +
  labs(title = "Histogram of Residuals for sim1", x = "Residual", y = "Count")
```

If the residuals contain obvious patterns or strong skewness, there is more modeling work to be done!

---

# Diagnosing Non-Normal Residuals

Let's see an example where the error term follows an asymmetric exponential distribution (`rexp()`), causing the residuals to look strongly non-normal:

```r
set.seed(42)
df <- tibble(x = rnorm(n = 100), y = x + rexp(n = 100))
fit <- lm(y ~ x, data = df)
summary(fit)
```

```r
df |>
  add_residuals(fit) |>
  ggplot(aes(x = resid)) +
  geom_histogram(bins = 20, fill = "tomato", color = "white") +
  labs(title = "Right-Skewed Residuals Signal Model Misspecification")
```

If you see this in real data, it is a clear signal that a simple untransformed linear model is not appropriate.

---

# Measures of Goodness-of-Fit

The bottom lines of `summary(mdl)` quantify the overall fit of the linear model:

* **Degrees of freedom (`df`)**: How many independent data points remain to measure random error after "spending" $p$ parameters to fit the model ($\text{df} = n - p$), where **$p$ is the total number of estimated coefficients** (intercept plus slopes, matching the rows in the `Coefficients` table; here $p = 2$ for $\hat{a}_0$ and $\hat{a}_1$). Just as $2$ points lock in a line ($p = 2$) and $3$ points lock in a 3D plane ($p = 3$) with zero error, estimating $p$ parameters imposes $p$ balance constraints on the residuals, leaving $n - p$ free to vary (for `sim1`, $\text{df} = 30 - 2 = 28$).
* **$\text{SSe}$ (Sum of Squared Errors)**: $\sum_{i=1}^{n} (\hat{y}_i - y_i)^2$.
* **Residual Standard Error (RSE)**: $\sqrt{\frac{\sum_{i=1}^{n} (\hat{y}_i - y_i)^2}{\text{df}}} = \sqrt{\frac{\text{SSe}}{\text{df}}}$.
* **$\text{SSy}$ (Total Sum of Squares)**: $\sum_{i=1}^{n} (y_i - \bar{y})^2$.
* **Multiple R-squared ($R^2$)**: Proportion of total variance in $y$ explained by the model:
  $$R^2 = 1 - \frac{\text{SSe}}{\text{SSy}}$$
* **Adjusted R-squared**: Penalizes $R^2$ for the number of predictors used (since raw $R^2$ always increases when adding predictors).
* **F-statistic**: Tests the null hypothesis that all slope coefficients in the model are simultaneously zero.


---

# Computing -

$\text{SSy}$, $\text{SSe}$, and $R^2$ Manually

We can verify how `summary(mdl)` computes $R^2 = 0.8846$ using a simple `dplyr` pipeline:

```r
sim1 |>
  add_residuals(mdl) |>
  summarize(
    SSy = sum((y - mean(y))^2),
    SSe = sum(resid^2),
    RSE = sqrt(SSe / 28)
  ) |>
  mutate(R2 = 1 - SSe / SSy)
```

---

# Regression Example #1: The CPU DB Database

Our first real-world regression dataset comes from the textbook's CPU DB processor database (`all-data.csv`), which records computer processors and their performance-related engineering metrics.

<img src="https://raw.githubusercontent.com/jravi123/ebooks/main/r-eda/images/cpu.jpeg" alt="CPU processor chip" width="550" style="max-width: 100%; height: auto;" />

* **`int00.dat`** contains all processors with benchmark results for the **SPEC Integer 2000 (`Int2000`)** benchmark suite.
* **`fp00.dat`** contains processors tested on the **Floating-Point 2000 (`Fp2000`)** benchmarks.

Let's inspect the first few rows of `int00.dat`:

```r
int00.dat |> head()
```

---

# CPU DB Variable Dictionary & Ranges

Let's inspect the ranges of normalized performance (`nperf`, scaled 0 to 100) and raw SPEC performance (`perf`):

```r
int00.dat$nperf |> range()
int00.dat$perf |> range()
```

| Variable | Description | Variable | Description |
| :--- | :--- | :--- | :--- |
| **`nperf`** | Normalized performance (0–100) | **`voltage`** | Nominal operating voltage |
| **`perf`** | Raw SPEC benchmark performance | **`featureSize`** | Fabrication feature size (microns) |
| **`clock`** | Clock frequency (MHz) | **`channel`** | Fabrication channel length (microns) |
| **`threads`** | Hardware threads available per core | **`FO4delay`** | Fan-out-four delay (ps) |
| **`cores`** | Number of hardware cores available | **`L1icache`** | Level 1 instruction cache size |
| **`TDP`** | Thermal design power (Watts) | **`L1dcache`** | Level 1 data cache size |
| **`transistors`** | Transistors on the chip (millions) | **`L2cache`** | Level 2 cache size |
| **`dieSize`** | Physical size of the chip ($\text{mm}^2$) | **`L3cache`** | Level 3 cache size |

---

# EDA & Fitting `perf` vs. `clock`

`perf` measures benchmark performance and `clock` measures clock speed in MHz. Are they linearly related?

$$\text{perf} = a_0 + a_1 \cdot \text{clock}$$

```r
# Fit the linear model regressing perf on clock:
int00.lm <- lm(perf ~ clock, data = int00.dat)
int00.lm
```

---

# Visualizing the `perf ~ clock` Regression Line

We can use `geom_smooth(method = "lm")` to plot the OLS regression line directly atop the scatter plot:

```r
ggplot(int00.dat, aes(x = clock, y = perf)) +
  geom_point(alpha = 0.6) +
  geom_smooth(method = "lm", color = "blue") +
  labs(title = "SPEC Integer 2000 Performance vs. Clock Speed (MHz)")
```

While performance rises with clock speed, vertical spread widens into a **funnel shape** at higher MHz. Linear regression assumes **homoscedasticity** (constant error variance across $x$); widening variance like this is called **heteroscedasticity**:

![Heteroscedasticity: Variance Increases with X](/assets/ebooks/ai-ml/heteroscedasticity.png)

---

# Summarizing `int00.lm` & Visualizing Residuals

Let's examine `summary(int00.lm)` and check the distribution of residuals:

```r
summary(int00.lm)
```

```r
int00.dat |>
  add_residuals(int00.lm) |>
  ggplot(aes(x = resid)) +
  geom_histogram(bins = 30, fill = "steelblue", color = "white")
```

* **Residual standard error** is high (about $396.1$) relative to the scale of `perf`.
* **$R^2$ is $0.6455$**, which is moderate.
* The residuals do **not** appear to be normally distributed!

---

# Diagnostic Plot: Residuals vs. Fitted Values

Next, let's plot the residuals against the fitted predictions, colored by `clock`:

```r
int00.dat |>
  add_residuals(int00.lm) |>
  add_predictions(int00.lm) |>
  ggplot() +
  geom_point(aes(x = resid, y = pred, color = clock)) +
  labs(title = "Residuals vs. Predicted Performance")
```

If the linear model is correct, remaining variation should look like pure random noise with no discernible pattern. Instead, we observe two clear issues:
1. **Heteroscedasticity**: Confirming the funnel shape seen earlier, residual variance grows at higher `clock` values (which invalidates standard OLS uncertainty estimates).
2. **Clustering**: Several distinct bands of residuals appear rather than one uniform cloud.
* **Conclusion**: `clock` alone is not sufficient to fully explain `perf`!

---

# Exploring Further: What Explains the Clusters?

What explains the distinct clusters in the CPU performance data and residuals? Let's color the scatter plot by the number of hardware **`cores`**:

```r
int00.dat |>
  ggplot(aes(x = clock, y = perf, color = factor(cores))) +
  geom_point(size = 2) +
  labs(title = "Performance vs. Clock Speed by Number of Cores", color = "Cores")
```

Multi-core processors achieve much higher performance at the same clock speed! In the next lecture, we will use **multiple linear regression** to account for multiple predictors simultaneously.

---

# Regression Example #2: Modeling Diamond Prices

Next, let's use linear regression to study the relationship between the `price` and weight (`carat`) of diamonds:

```r
dm.lm1 <- lm(price ~ carat, data = diamonds)
summary(dm.lm1)
```

```r
ggplot(diamonds, aes(x = carat, y = price)) +
  geom_point(alpha = 0.1) +
  geom_smooth() +
  labs(title = "Diamond Price vs. Carat Weight (Untransformed)")
```

Notice that `price` accelerates sharply rather than rising along a straight line as `carat` increases.

---

# Residual Distribution Without Log Transformation

Let's inspect the residuals of the untransformed linear model (`dm.lm1`) before applying any transformation:

```r
diamonds |>
  add_residuals(dm.lm1) |>
  ggplot(aes(x = resid)) +
  geom_histogram(bins = 40, fill = "tomato", color = "white") +
  labs(title = "Residuals of Untransformed Diamond Model (price ~ carat)", x = "Residual ($)", y = "Count")
```

* The residual standard error is very large ($\approx \$1{,}549$), and the distribution is sharply peaked with long, asymmetric tails (stretching past $-\$20{,}000$ where the straight line severely overpredicts larger diamonds).
* This confirms that an untransformed straight line does not capture the curved `price ~ carat` relationship well.

---

# Feature Engineering: Log-Log Transformation

When an outcome grows multiplicatively as a power of $x$ ($\text{price} \approx c \cdot \text{carat}^{a_1}$), taking logarithms on both sides turns that curve into a linear equation: $\log(\text{price}) = a_0 + a_1 \log(\text{carat})$.

```r
dm.lm <- lm(log(price) ~ log(carat), data = diamonds)
summary(dm.lm)
```

```r
diamonds |>
  add_residuals(dm.lm) |>
  ggplot(aes(x = resid)) +
  geom_histogram(bins = 40, fill = "seagreen", color = "white") +
  labs(title = "Residuals of Log-Log Diamond Model: Symmetric & Normal!")
```

After taking logarithms, the residuals become symmetric and bell-shaped around zero!

---

# Comparing Untransformed vs. Log-Log Fit

Let's compare the explained variance ($R^2$) of both models side by side and plot the log-transformed variables directly:

* **Higher explained variance**: $R^2$ improves from **$0.8493$** on raw dollars/carats to **$0.9330$** on the log-log scale.
* **Linearized relationship**: Plotting $\log(\text{price})$ against $\log(\text{carat})$ shows how the curved, funnel-shaped scatter straightens into a tight linear band with much more uniform spread around the red OLS line:

```r
dm.lm1 <- lm(price ~ carat, data = diamonds)
dm.lm <- lm(log(price) ~ log(carat), data = diamonds)

cat("Untransformed R2:", summary(dm.lm1)$r.squared, "\n")
cat("Log-Log R2:      ", summary(dm.lm)$r.squared, "\n")

ggplot(diamonds, aes(x = log(carat), y = log(price))) +
  geom_point(alpha = 0.05, color = "royalblue") +
  geom_smooth(method = "lm", color = "red") +
  labs(title = "Log(Price) vs. Log(Carat) With Fitted OLS Line", x = "log(carat)", y = "log(price)") +
  theme_minimal()
```
