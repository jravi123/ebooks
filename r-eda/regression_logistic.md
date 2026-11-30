# Classification & Logistic Regression

## Why Learn Logistic Regression?

Many critical questions in data science have binary answers:
* Will a Titanic passenger survive the tragedy? (Survived / Perished)
* Will a customer click a promotion link? (Yes / No)
* Will a student pass an exam? (Pass / Fail)

Standard linear regression (`lm()`) is highly unsuitable for binary outcomes. Forcing a straight line to fit a binary (0/1) outcome yields several critical failures:
1. **Out-of-bound predictions**: The line will inevitably predict values less than 0 or greater than 1, which are impossible to interpret as logical probabilities.
2. **Bimodal residual distributions**: Since the actual outcome is strictly 0 or 1, the residuals are highly non-normal, violating core OLS assumptions.
3. **Heteroscedasticity**: The variance of errors is not constant across predicted ranges.

**Logistic Regression** solves these problems by modeling the **probability** ($p$) of the binary outcome, using an S-shaped curve (sigmoid) that constrains predictions to stay strictly between 0 and 1.

---

## Part 1: The Mathematics of Odds, Log-Odds, and Sigmoids

To understand logistic regression, we must master the conversion between three scales:

| Scale | Mathematical Formula | Numeric Range | Role in Logistic Regression |
| :--- | :--- | :--- | :--- |
| **Probability ($p$)** | Likelihood of `TRUE` / `1` | $[0, 1]$ | Target probability returned by `type = "response"` |
| **Odds** | $\frac{p}{1 - p}$ | $[0, \infty)$ | Ratio of success probability to failure probability |
| **Log-Odds (Logit)** | $\log\left(\frac{p}{1 - p}\right)$ | $(-\infty, +\infty)$ | Unbounded linear scale fitted directly by `glm()` |

### The Log-Odds Model
Instead of modeling probability linearly, we fit a linear combination of predictors to the **log-odds** scale:

$$\log \left( \frac{p}{1-p} \right) = a_0 + a_1 x_1 + \dots + a_k x_k$$

### Reversing the Logit: The Logistic Function (Sigmoid)
The **logistic function** (also known as the **sigmoid curve**) is the mathematical inverse of the log-odds (logit) function. It maps the unrestricted log-odds prediction ($x$) back to a bounded probability scale $[0, 1]$:

$$\sigma(x) = \frac{1}{1 + e^{-x}}$$

Where $e$ is Euler's constant ($\approx 2.71828$).

---

## Part 2: Hands-on Titanic Case Study (Single Categorical Predictor)

Let's examine passenger survival data from the Titanic using a single categorical predictor: `Sex`.

```r
library(tidyverse)
library(modelr)

# View raw data structure
data(Titanic)
titanic_df <- Titanic |>
  as_tibble() |>
  mutate(Survived = Survived == "Yes")

# Replicate rows to expand counts (matching the 'n' column)
titanic_df <- titanic_df[rep(row.names(titanic_df), titanic_df$n), -5]
print(head(titanic_df))
```

### Fitting the Logistic Model
To fit a logistic regression model in R, use the Generalized Linear Model **`glm()`** function and specify **`family = "binomial"`**:

```r
# Fit logistic regression model predicting survival based on Sex
gender_model <- glm(Survived ~ Sex, data = titanic_df, family = "binomial")
print(gender_model)
# Coefficients:
# (Intercept)      SexMale  
#      1.0022      -2.3164  
```

Our estimated model represents:

$$\log \left( \frac{p}{1-p} \right) = 1.0022 - 2.3164 \cdot \{\text{Sex = Male}\}$$

### Verifying the Mathematical Estimates
Let's confirm these coefficients by calculating empirical survival rates:

```r
# Count outcomes by gender
titanic_df |> count(Sex, Survived)
# Female: 126 Perished, 344 Survived -> p = 344 / (126 + 344) = 0.7319
# Male:   1364 Perished, 367 Survived -> p = 367 / (1364 + 367) = 0.2120
```

1. **Female Survival Odds**:
   $$\text{Odds} = \frac{0.7319149}{1 - 0.7319149} = 2.730159$$
   $$\text{Log-Odds} = \log(2.730159) = 1.0043 \quad (\text{matches Intercept!})$$

2. **Male Survival Odds**:
   $$\text{Odds} = \frac{0.2120162}{1 - 0.2120162} = 0.2690616$$
   $$\text{Log-Odds} = \log(0.2690616) = -1.3128$$

3. **Relative Offset**:
   The coefficient for `SexMale` represents the difference between male and female log-odds:
   $$\text{Offset} = -1.3128 - 1.0043 = -2.3171 \quad (\text{matches SexMale coefficient!})$$

### Generating Probabilities: `type = "response"` and Sigmoid Checks
By default, predicting from a `glm` model yields log-odds. To obtain actual probabilities, we must specify **`type = "response"`**, or pass the log-odds through the sigmoid function `sigma <- function(x) 1 / (1 + exp(-x))`:

```r
sigma <- function(x) 1 / (1 + exp(-x))

# Exponentiating log-odds coefficients gives Odds Ratios
exp(coef(gender_model))

# Sigmoid of Intercept equals female survival probability
sigma(coef(gender_model)[1])

# Add probability predictions directly to our dataframe
titanic_probs <- titanic_df |>
  add_predictions(gender_model, type = "response")

print(head(titanic_probs))
```

---

## Part 3: Modeling Continuous Predictors & Multiple Variables

Let's download a richer Titanic dataset that records passenger ages as continuous integers:

```r
# Load rich titanic dataset
titanic_rich <- read_csv('https://raw.githubusercontent.com/datasciencedojo/datasets/master/titanic.csv')

# Fit model with a continuous predictor
age_model <- glm(Survived ~ Age, data = titanic_rich, family = "binomial")
summary(age_model)
```

The model represents:

$$\log \left( \frac{p}{1-p} \right) = a_0 + a_1 \cdot \text{Age}$$

A negative slope coefficient $a_1$ indicates that the log-odds (and therefore the probability) of survival declines as age increases.

### Logistic Regression with Multiple Predictors
Just like linear regression, we can add multiple continuous and categorical predictors:

```r
# Fit multi-variable logistic model
multi_model <- glm(Survived ~ Class + Age + Sex, data = titanic_df, family = "binomial")
summary(multi_model)
```

For an adult, male, third-class passenger, the predicted log-odds from this model is $-2.153985$. To find their probability of survival, we apply the logistic function:

$$p = \frac{1}{1 + e^{2.153985}} = 0.104 \quad (10.4\% \text{ survival chance})$$

---

## Part 4: Classification Performance & The Confusion Matrix

To evaluate a classifier's predictions, we map our predicted probabilities to binary outcomes using a threshold (commonly $0.5$):
* If $\text{Probability} \ge 0.5 \to \text{Predict Survived}$
* If $\text{Probability} < 0.5 \to \text{Predict Perished}$

We summarize these classifications in a **Confusion Matrix**:

| Predicted Outcome | Actual Positive (`TRUE`) | Actual Negative (`FALSE`) |
| :--- | :--- | :--- |
| **Predicted Positive** | **True Positive (TP)**: Survivor correctly flagged | **False Positive (FP)**: Non-survivor falsely flagged |
| **Predicted Negative** | **False Negative (FN)**: Missed actual survivor | **True Negative (TN)**: Non-survivor correctly cleared |

### Key Performance Metrics:
* **True Positive Rate (TPR)** (Sensitivity / Recall): The proportion of actual survivors correctly predicted by the model:
  
  $$\text{TPR} = \frac{\text{TP}}{\text{TP} + \text{FN}}$$

* **False Positive Rate (FPR)**: The proportion of actual perishers incorrectly predicted to survive:
  
  $$\text{FPR} = \frac{\text{FP}}{\text{FP} + \text{TN}}$$

* **Specificity** (True Negative Rate): The proportion of actual perishers correctly predicted by the model:
  
  $$\text{Specificity} = \frac{\text{TN}}{\text{TN} + \text{FP}} = 1 - \text{FPR}$$

Let's evaluate `TP`, `FP`, `TN`, `FN`, `TPR`, and `FPR` on our multi-variable Titanic model across several thresholds (`0.1` to `0.9`) using `map_dfr()`:

```r
titanic_pred <- titanic_df |>
  add_predictions(multi_model, type = "response")

map_dfr(c(0.1, 0.3, 0.5, 0.7, 0.9), function(thresh) {
  titanic_pred |>
    mutate(
      pred_class = pred >= thresh,
      tp = pred_class & Survived,
      fp = pred_class & !Survived,
      tn = !pred_class & !Survived,
      fn = !pred_class & Survived
    ) |>
    summarize(
      threshold = thresh,
      accuracy = mean(pred_class == Survived),
      tpr = sum(tp) / (sum(tp) + sum(fn)),
      fpr = sum(fp) / (sum(fp) + sum(tn))
    )
})
```

---

## Part 5: The Threshold Trade-off & Train/Test Validation

Choosing a classification threshold involves a fundamental trade-off:

| Threshold Choice | Effect on False Positive Rate (FPR) | Effect on True Positive Rate (TPR) |
| :--- | :--- | :--- |
| **High Threshold (e.g., `0.8`)** | Low FPR (very few false alarms) | Low TPR (misses many actual positives) |
| **Low Threshold (e.g., `0.2`)** | High FPR (many false alarms) | High TPR (captures most actual positives) |

### Splitting Data for Robust Validation
To assess how well our model generalizes to unseen data, we divide our dataset into **Training** (70%) and **Test** (30%) subsets using base R index sampling (or optionally `caTools::sample.split()` when installed locally):

```r
# Set seed for reproducibility
set.seed(123)

# 70% training / 30% testing split
train_idx  <- sample(seq_len(nrow(titanic_df)), size = floor(0.7 * nrow(titanic_df)))
train_data <- titanic_df[train_idx, ]
test_data  <- titanic_df[-train_idx, ]

# Fit model on training data
log_model <- glm(Survived ~ Class + Age + Sex, data = train_data, family = "binomial")

# Compute predicted probabilities on test data
test_predictions <- test_data |>
  mutate(predicted_prob = predict(log_model, newdata = test_data, type = "response"))

# Calculate test classification accuracy
accuracy <- test_predictions |>
  mutate(pred_outcome = if_else(predicted_prob >= 0.5, TRUE, FALSE)) |>
  summarize(acc = mean(pred_outcome == Survived))

cat("Validation Accuracy on Unseen Test Data:", round(accuracy$acc * 100, 2), "%\n")
```

---

## Hands-on Exercises

### Exercise 1 (Warmup): Probability, Odds, Log-Odds & Sigmoid Conversions
**How do probabilities, odds, and log-odds relate mathematically, and how do we verify that the sigmoid function $\sigma(x)$ recovers the original probabilities?**

*Analytical Guidance*:
Implement and test the logit and sigmoid transforms:
1. Write `to_log_odds <- function(p) log(p / (1 - p))` and `sigma <- function(x) 1 / (1 + exp(-x))`.
2. Build a tibble with `p = c(0.1, 0.25, 0.5, 0.75, 0.9)`, `odds = p / (1 - p)`, `log_odds = to_log_odds(p)`, and `recovered_p = sigma(log_odds)`.
3. Print the tibble to verify `recovered_p` equals `p`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)

to_log_odds <- function(p) log(p / (1 - p))
sigma <- function(x) 1 / (1 + exp(-x))

tibble(
  p = c(0.1, 0.25, 0.5, 0.75, 0.9),
  odds = p / (1 - p),
  log_odds = to_log_odds(p),
  recovered_p = sigma(log_odds)
)
```
</details>

---

### Exercise 2 (Basic): Fuel Efficiency Logistic Classifier (`glm`)
**How can we use engine displacement and cylinder counts to predict whether a vehicle is fuel-efficient (achieving more than 25 MPG)?**

*Analytical Guidance*:
Fit a logistic regression model. Your analysis should:
1. Load `library(tidyverse)`.
2. Mutate the `mpg` dataset to add a binary column: `is_efficient = if_else(hwy > 25, 1, 0)`.
3. Fit a logistic model predicting `is_efficient` based on engine size (`displ`) and cylinders (`cyl`) using `glm()`, specifying `family = "binomial"`. Store it in `efficiency_model`.
4. Print `summary(efficiency_model)` and inspect the slope signs.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)

# Prepare binary column
mpg_binary <- mpg |>
  mutate(is_efficient = if_else(hwy > 25, 1, 0))

# Fit model
efficiency_model <- glm(is_efficient ~ displ + cyl, family = "binomial", data = mpg_binary)

# Inspect summary
summary(efficiency_model)

# Observe: Both displacement and cylinder count have negative slope coefficients.
# As engine size or cylinder count increases, the probability of being fuel-efficient declines.
```
</details>

---

### Exercise 3 (Applied): Predicting Log-Odds vs. Response Probabilities
**What is the difference between `predict()` without `type` vs. `predict(..., type = "response")`, and how do we convert default log-odds predictions manually?**

*Analytical Guidance*:
Compare prediction scales on candidate vehicles:
1. Build `mpg_binary` and fit `efficiency_model <- glm(is_efficient ~ displ + cyl, family = "binomial", data = mpg_binary)`.
2. Create `candidates <- tibble(displ = c(1.8, 3.0, 5.2), cyl = c(4, 6, 8))`.
3. Add `log_odds = predict(efficiency_model, newdata = candidates)`, `prob_response = predict(efficiency_model, newdata = candidates, type = "response")`, and `prob_manual = 1 / (1 + exp(-log_odds))`, and confirm `prob_response` matches `prob_manual`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)

mpg_binary <- mpg |>
  mutate(is_efficient = if_else(hwy > 25, 1, 0))

efficiency_model <- glm(is_efficient ~ displ + cyl, family = "binomial", data = mpg_binary)

candidates <- tibble(
  displ = c(1.8, 3.0, 5.2),
  cyl   = c(4, 6, 8)
)

candidates |>
  mutate(
    log_odds = predict(efficiency_model, newdata = candidates),
    prob_response = predict(efficiency_model, newdata = candidates, type = "response"),
    prob_manual = 1 / (1 + exp(-log_odds))
  )
```
</details>

---

### Exercise 4 (Intermediate): Evaluating Classifier Accuracy on Test Data
**How do we assess the predictive performance of our vehicle fuel-efficiency classifier on an unseen 30% validation split?**

*Analytical Guidance*:
Generate predictions and calculate test accuracy:
1. Prepare `mpg_binary <- mpg |> mutate(is_efficient = if_else(hwy > 25, 1, 0))`.
2. Split `mpg_binary` into a 70% training set and 30% testing set using `set.seed(42)` and `sample(seq_len(nrow(mpg_binary)), size = floor(0.7 * nrow(mpg_binary)))`.
3. Fit `glm(is_efficient ~ displ + cyl, family = "binomial", data = train_mpg)`.
4. Compute predicted probabilities on `test_mpg` with `type = "response"` and compute classification accuracy at threshold `0.5`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)

mpg_binary <- mpg |>
  mutate(is_efficient = if_else(hwy > 25, 1, 0))

# Set seed and split data (70% train / 30% test)
set.seed(42)
train_idx <- sample(seq_len(nrow(mpg_binary)), size = floor(0.7 * nrow(mpg_binary)))
train_mpg <- mpg_binary[train_idx, ]
test_mpg  <- mpg_binary[-train_idx, ]

# Fit model on training data
mpg_model <- glm(is_efficient ~ displ + cyl, family = "binomial", data = train_mpg)

# Compute probabilities and accuracy on test data
accuracy_summary <- test_mpg |>
  mutate(
    pred_prob = predict(mpg_model, newdata = test_mpg, type = "response"),
    pred_class = if_else(pred_prob >= 0.5, 1, 0)
  ) |>
  summarize(accuracy = mean(pred_class == is_efficient))

print(accuracy_summary)
```
</details>

---

### Exercise 5 (Challenge): Confusion Matrix & Threshold Trade-off Sweep on Titanic
**How do classification accuracy, True Positive Rate (TPR), and False Positive Rate (FPR) shift as we vary our decision threshold on a trained Titanic survival classifier?**

*Analytical Guidance*:
Build and sweep a multi-predictor logistic classifier using built-in `datasets::Titanic`:
1. Expand `Titanic` into `titanic_df` (`Survived = Survived == "Yes"`, replicating each row by `n`).
2. Split `titanic_df` 70%/30% (`set.seed(123)`) and fit `glm(Survived ~ Class + Sex + Age, data = train_df, family = "binomial")`.
3. Add test-set probabilities using `add_predictions(..., type = "response")`, then use `map_dfr(c(0.3, 0.5, 0.7), ...)` to report `threshold`, `accuracy`, `tpr`, and `fpr`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)
library(modelr)

data(Titanic)
titanic_tbl <- Titanic |>
  as_tibble() |>
  mutate(Survived = Survived == "Yes")

titanic_df <- titanic_tbl[rep(seq_len(nrow(titanic_tbl)), titanic_tbl$n), -5]

set.seed(123)
train_idx <- sample(seq_len(nrow(titanic_df)), size = floor(0.7 * nrow(titanic_df)))
train_df <- titanic_df[train_idx, ]
test_df  <- titanic_df[-train_idx, ]

titanic_mdl <- glm(Survived ~ Class + Sex + Age, data = train_df, family = "binomial")
test_scored <- test_df |> add_predictions(titanic_mdl, type = "response")

map_dfr(c(0.3, 0.5, 0.7), function(thresh) {
  test_scored |>
    mutate(
      pred_class = pred >= thresh,
      tp = pred_class & Survived,
      fp = pred_class & !Survived,
      tn = !pred_class & !Survived,
      fn = !pred_class & Survived
    ) |>
    summarize(
      threshold = thresh,
      accuracy = mean(pred_class == Survived),
      tpr = sum(tp) / (sum(tp) + sum(fn)),
      fpr = sum(fp) / (sum(fp) + sum(tn))
    )
})
```
</details>
