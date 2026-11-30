# Custom Functions

## Why Learn Custom Functions in Data Analytics?

Imagine you are analyzing the **volatility** of monthly user growth rates across several departments (e.g., Marketing, Sales, Engineering) to see which ones experience the most dramatic fluctuations. To measure volatility, the direction of change (positive or negative) does not matter, only its scale.

Your data cleaning pipeline requires:
1. Converting growth rates to absolute values (representing absolute volatility magnitude).
2. Multiplying by 100 to convert to a percentage.
3. Rounding the result to 2 decimal places.

If you copy and paste these three math steps for every department, your code becomes bloated and hard to maintain. If you decide to change the rounding to 3 decimal places later, you must find and update every single copy!

Instead, you want to package this calculation into a reusable box:
```r
clean_growth <- function(rate) {
  rounded <- round(abs(rate) * 100, digits = 2)
  return(rounded)
}
```

In R, this is a **User-Defined Function**. It allows you to modularize your analytics, reduce duplication, and debug errors easily.

---

## 1. Defining a Custom Function
In R, functions are assigned to variables using the standard `<-` operator, followed by the `function` keyword, argument list, and braces `{ }`.

### Syntax
```r
function_name <- function(param1, param2) {
  # statements
  return(value)
}
```

---

## 2. Implicit vs. Explicit Returns
In R, you can return values in two ways:
* **Explicit**: Using the `return()` function.
* **Implicit**: R automatically returns the value of the **last statement** evaluated inside the function body.

```r
# Explicit Return
multiply_explicit <- function(x, y) {
  return(x * y)
}

# Implicit Return (Recommended R idiom for simple functions)
multiply_implicit <- function(x, y) {
  x * y # This is the last line, so it gets returned automatically!
}

print(multiply_implicit(5, 4)) # 20
```

---

## 3. Parameter Defaults
You can set default values for arguments. If a default is set, you don't have to provide that argument when calling the function:

```r
calculate_target <- function(base, growth_rate = 0.05) {
  base * (1 + growth_rate)
}

# Uses default growth_rate of 0.05
print(calculate_target(100))      # 105

# Overrides default with 0.10
print(calculate_target(100, 0.10)) # 110
```

---

## 4. Global vs. Local Environments (Variable Scope)

Whenever you call a custom function, R creates a temporary **local environment** (a private sandbox) just for that function call.

| Scope | Where Variables Are Created | Lifetime | Accessible Inside Function? | Accessible Outside Function? |
| :--- | :--- | :--- | :--- | :--- |
| **Global Environment** | Top-level R script or console (e.g., `tax_rate <- 0.05`) | Persists across your R session | Yes (can be read) | Yes |
| **Local Environment** | Inside `{ ... }` or as parameters (e.g., `discount <- 10`) | Created when called; destroyed on return | Yes | No (`object not found` error) |

* A function **can read** variables from the Global Environment (like `tax_rate`), though passing values explicitly as arguments makes functions safer and easier to test.
* Variables created **inside** a function (like `discount`) live only inside that local sandbox and disappear once the function finishes, keeping your Global Environment clean.

```r
tax_rate <- 0.05

calculate_total <- function(price) {
  discount <- 10 # Local variable: only visible inside calculate_total()
  (price - discount) * (1 + tax_rate)
}

print(calculate_total(100)) # 94.5
# Trying to run print(discount) outside would throw: object 'discount' not found
```

---

## Hands-on Exercises

### Exercise 1: Temperature Converter with Implicit Return (Warmup)
Write a custom function `c_to_f(celsius)` that converts degrees Celsius to Fahrenheit using the formula `(celsius * 9 / 5) + 32`.
1. Define `c_to_f <- function(celsius) { ... }` using **implicit return** (no `return()` needed).
2. Test it with `0` (freezing, expect `32`), `25` (room temperature, expect `77`), and `100` (boiling, expect `212`).

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
c_to_f <- function(celsius) {
  (celsius * 9 / 5) + 32
}

print(c_to_f(0))   # 32
print(c_to_f(25))  # 77
print(c_to_f(100)) # 212
```
</details>

---

### Exercise 2: Discount Calculator with Default Parameters (Basic)
Write a function `calculate_price` that takes a raw `price` and a `discount` fraction (defaulting to `0.10`).
1. Define `calculate_price <- function(price, discount = 0.10)` returning `price * (1 - discount)`.
2. Call it with `100` using the default discount (verify it returns `90`).
3. Call it with `150` and a discount of `0.20` (verify it returns `120`).

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
calculate_price <- function(price, discount = 0.10) {
  price * (1 - discount)
}

print(calculate_price(100))       # 90
print(calculate_price(150, 0.20)) # 120
```
</details>

---

### Exercise 3: Standardizing a Numeric Vector (Z-Scores) (Applied)
Write a function called `normalize_metric` that takes a numeric vector, subtracts its mean, and divides by its standard deviation (`sd()`), safely ignoring any `NA` values:
1. Define `normalize_metric <- function(vec) { ... }` using `na.rm = TRUE` inside `mean()` and `sd()`.
2. Test it on `c(10, 20, 30)` (expect `-1, 0, 1`) and on `c(10, 20, NA, 30)` (expect `-1, 0, NA, 1`).

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
normalize_metric <- function(vec) {
  (vec - mean(vec, na.rm = TRUE)) / sd(vec, na.rm = TRUE)
}

print(normalize_metric(c(10, 20, 30)))     # -1  0  1
print(normalize_metric(c(10, 20, NA, 30))) # -1  0 NA  1
```
</details>

---

### Exercise 4: Exploring Local vs. Global Scope (Intermediate)
Demonstrate how local variables inside a function do **not** overwrite variables with the same name in the Global Environment:
1. Set a global variable `fee <- 25`.
2. Write a function `apply_promo_fee(amount)` that defines a **local** variable `fee <- 5` and returns `amount + fee`.
3. Call `apply_promo_fee(100)` and print its result (expect `105`).
4. Print the global `fee` afterward to confirm it is still `25`!

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
fee <- 25

apply_promo_fee <- function(amount) {
  fee <- 5 # Local to apply_promo_fee() only!
  amount + fee
}

print(apply_promo_fee(100)) # 105
print(fee)                  # Still 25 in the Global Environment
```
</details>

---

### Exercise 5: Multi-Metric Summary Function Returning a Named List (Challenge)
In real analytics workflows, you often want a single function that returns **multiple** summary statistics at once.
Write a function `summarize_vector(x, digits = 2)` that:
1. Takes any numeric vector `x` (which may contain `NA`s) and an optional `digits = 2` parameter.
2. Computes `n_total` (`length(x)`), `avg` (`round(mean(x, na.rm = TRUE), digits)`), `med` (`round(median(x, na.rm = TRUE), digits)`), and `spread` (`round(sd(x, na.rm = TRUE), digits)`).
3. Returns all four values inside a named `list(...)`.
4. Test `summarize_vector(c(12.4, 15.8, NA, 19.2, 14.1, 22.7))` and access the `avg` and `n_total` fields using `$`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
summarize_vector <- function(x, digits = 2) {
  list(
    n_total = length(x),
    avg     = round(mean(x, na.rm = TRUE), digits),
    med     = round(median(x, na.rm = TRUE), digits),
    spread  = round(sd(x, na.rm = TRUE), digits)
  )
}

stats <- summarize_vector(c(12.4, 15.8, NA, 19.2, 14.1, 22.7))
print(stats)
print(paste("Total elements:", stats$n_total, "| Mean:", stats$avg))
```
</details>
