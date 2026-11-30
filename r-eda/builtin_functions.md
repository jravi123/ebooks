# Built-in Functions

## Why Learn Built-in Functions in Data Analytics?

Imagine you are analyzing product reviews for an e-commerce website. You have a customer rating stored as a text string: `"4.8"`. Additionally, another review has a typo storing the rating as a negative number: `-3.5` (which should be positive `3.5`).

To use these ratings in your analytics model, you need to:
1. Convert the text `"4.8"` into a real decimal number.
2. Convert the negative `-3.5` to its absolute value `3.5`.
3. Round a long average rating like `4.166667` to a clean `4.2` for display.

Instead of writing complex math formulas to achieve this, R provides pre-built solutions called **built-in functions**. Knowing these functions allows you to clean and format data in seconds.

---

## 1. What is a Function? (Positional vs. Named Arguments)
A function is a reusable block of code that takes one or more inputs (**arguments**), processes them, and returns an output:

| Call | Style | Input Arguments | Returned Output |
| :--- | :--- | :--- | :--- |
| `round(3.14159, 2)` | Positional (order matters) | `x = 3.14159`, `digits = 2` | `3.14` (`numeric`) |
| `round(digits = 2, x = 3.14159)` | Named / Keyword (order flexible) | `digits = 2`, `x = 3.14159` | `3.14` (`numeric`) |

You can pass arguments in two ways:
* **By position**: R matches arguments in the order they appear (`round(3.14159, 2)`).
* **By name (keyword)**: You explicitly name each parameter, so order no longer matters (`round(digits = 2, x = 3.14159)`). Always use `=` (never `<-`) for named arguments.

```r
# Positional vs. named arguments return the exact same result
print(round(3.14159, 2))              # 3.14
print(round(digits = 2, x = 3.14159)) # 3.14
```

---

## 2. R Built-in Data Type Conversions
Since data importing often reads values as text (character class), you must frequently convert them to numbers or logicals. In R, these functions are prefixed with `as.`:

* **`as.numeric()`**: Converts to decimal/numeric.
* **`as.integer()`**: Converts to integer.
* **`as.character()`**: Converts to character text.
* **`as.logical()`**: Converts to logical (`TRUE`/`FALSE`).

```r
# Data cleaning example
raw_rating <- "4.8"
clean_rating <- as.numeric(raw_rating)

print(class(raw_rating))     # "character"
print(class(clean_rating))   # "numeric"
print(clean_rating * 2)      # 9.6 (Now mathematical calculations work!)
```

---

## 3. Handy Mathematical Built-in Functions
R is built for statistics, so it includes outstanding math functions out-of-the-box:

* **`abs(x)`**: Returns the absolute value of `x`.
* **`sqrt(x)`**: Returns the square root of `x`.
* **`round(x, digits)`**: Rounds `x` to a specified number of decimal places.
* **`ceiling(x)`**: Rounds `x` *up* to the nearest integer.
* **`floor(x)`**: Rounds `x` *down* to the nearest integer.

```r
# Cleaning a negative rating and rounding
bad_entry <- -3.567
clean_entry <- abs(bad_entry)
rounded_entry <- round(clean_entry, digits = 1)

print(clean_entry)    # 3.567
print(rounded_entry)  # 3.6
```

---

## 4. Built-in Statistical Summary Functions
Data analysts frequently need to summarize entire lists (vectors) of numbers to calculate key metrics. R includes highly optimized base statistical functions out-of-the-box:

* **`sum(x)`**: Adds all elements in a vector.
* **`mean(x)`**: Calculates the arithmetic average.
* **`median(x)`**: Finds the middle value (50th percentile).
* **`sd(x)`**: Computes the standard deviation (how spread out the values are).
* **`min(x)`** and **`max(x)`**: Finds the minimum and maximum values.

### Handling Missing Data: The `na.rm = TRUE` Argument
In real-world data science, missing values are extremely common and are represented by the reserved value `NA` (Not Available). If a vector contains even a single `NA` value, R's statistical summary functions will return `NA` by default!

To bypass this, base R statistical functions include a special argument: **`na.rm = TRUE`** (which stands for "NA remove = TRUE").

Let's look at a practical weekly analytics summary:

```r
# Daily store customer count (with one missing day due to sensor error)
daily_customers <- c(120, 150, NA, 190, 110, 140, 175)

# Summary functions fail by default if NA is present:
print(mean(daily_customers)) # Output: NA

# Clean calculation using the na.rm = TRUE argument
total_customers <- sum(daily_customers, na.rm = TRUE)
avg_customers   <- mean(daily_customers, na.rm = TRUE)
variation       <- sd(daily_customers, na.rm = TRUE)

print(paste("Total Weekly Customers:", total_customers))
print(paste("Average Daily Customers:", round(avg_customers, digits = 1)))
print(paste("Standard Deviation:", round(variation, digits = 2)))
```

---

## 5. Combining Character Strings: `paste()` and `paste0()`
When writing scripts, we often need to join multiple text elements and computed numbers together to display clear outputs. R's primary built-in tools for this are `paste()` and `paste0()`:

* **`paste(..., sep = " ")`**: Combines elements separated by a space (default) or a custom separator (`sep = "-"`).
* **`paste0(...)`**: A faster shortcut that joins elements with no separator at all (equivalent to `paste(..., sep = "")`).

```r
first <- "Ann"
last  <- "Arbor"

print(paste(first, last))            # "Ann Arbor" (space separated)
print(paste(first, last, sep = "-")) # "Ann-Arbor" (dash separated)
print(paste0(first, last))           # "AnnArbor" (no separator)

# Combining type conversion, math, and string concatenation
user_age <- "25"
years_to_retire <- 65L - as.integer(user_age)
message <- paste0("You have ", years_to_retire, " years left until retirement.")
print(message)
```

> **Note**: R also has a dedicated suite of text-cleaning helpers (such as `str_trim()`, `str_to_lower()`, and `str_length()` from `stringr`), which we will cover in depth later in the **Strings** chapter.

---

## Hands-on Exercises

### Exercise 1: Cleanup and Compute (Warmup)
You receive a sensor temperature value as a text string: `"102.73"`. Write R code to:
1. Store `"102.73"` in a variable.
2. Convert it to a numeric data type using `as.numeric()`.
3. Calculate the square root using `sqrt()`.
4. Round the square root to 2 decimal places using `round(..., digits = 2)` and print it.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
temp_str <- "102.73"
temp_num <- as.numeric(temp_str)
temp_sqrt <- sqrt(temp_num)
temp_rounded <- round(temp_sqrt, digits = 2)

print(temp_rounded) # 10.14
```
</details>

---

### Exercise 2: Absolute Growth Target (Basic)
A company had a sales change metric of `-12.4%`.
Write R code to:
1. Store `-12.4` in a variable.
2. Convert it to its absolute value with `abs()` to get the **magnitude** of change.
3. Round up to the next whole integer using `ceiling()` and print the result.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
sales_change <- -12.4
absolute_magnitude <- abs(sales_change)
target_change <- ceiling(absolute_magnitude)

print(target_change) # 13
```
</details>

---

### Exercise 3: Missing-Value Safe Statistics (Applied)
A store logged daily orders for one week, but Thursday's log was lost:
`orders <- c(42, 55, 48, NA, 61, 73, 68)`

Write R code to:
1. Compute `mean(orders)` without `na.rm = TRUE` to verify it returns `NA`.
2. Compute `avg_orders`, `med_orders`, and `sd_orders` using `mean()`, `median()`, and `sd()` with `na.rm = TRUE`.
3. Round `avg_orders` and `sd_orders` to 1 decimal place and print all three statistics.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
orders <- c(42, 55, 48, NA, 61, 73, 68)

print(mean(orders)) # NA

avg_orders <- round(mean(orders, na.rm = TRUE), 1)
med_orders <- median(orders, na.rm = TRUE)
sd_orders  <- round(sd(orders, na.rm = TRUE), 1)

print(paste("Mean:", avg_orders, "| Median:", med_orders, "| SD:", sd_orders))
```
</details>

---

### Exercise 4: Web Form Conversion & Personalized Message (Intermediate)
A web registration form captured three character inputs:
`user_first <- "John"`, `user_last <- "Doe"`, and `user_age <- "25"`.

Write R code to:
1. Convert `user_age` to an integer with `as.integer()` and compute `years_to_retire <- 65L - age_int`.
2. Build `greeting <- paste("Hello", user_first, user_last)` and print it.
3. Build `msg <- paste0("You have ", years_to_retire, " years left until retirement.")` and print it.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
user_first <- "John"
user_last  <- "Doe"
user_age   <- "25"

age_int <- as.integer(user_age)
years_to_retire <- 65L - age_int

greeting <- paste("Hello", user_first, user_last)
msg <- paste0("You have ", years_to_retire, " years left until retirement.")

print(greeting) # "Hello John Doe"
print(msg)      # "You have 40 years left until retirement."
```
</details>

---

### Exercise 5: End-to-End Ratings Cleanup & Summary (Challenge)
An e-commerce export returned product ratings as character strings, including one negative sign typo and one missing (`NA`) value:
`raw_ratings <- c("4.8", "4.2", "-3.5", NA, "5.0", "3.9")`

Write R code to:
1. Convert `raw_ratings` to numeric with `as.numeric()`.
2. Fix the negative typo using `abs()`.
3. Compute `avg_r`, `sd_r`, `min_r`, and `max_r` with `na.rm = TRUE`, rounding `avg_r` and `sd_r` to 2 decimal places using `round(..., 2)`.
4. Format and print `"Avg: <avg> | SD: <sd> (Range: <min> to <max>)"` using `paste0()`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
raw_ratings <- c("4.8", "4.2", "-3.5", NA, "5.0", "3.9")

num_ratings <- as.numeric(raw_ratings)
clean_ratings <- abs(num_ratings)

avg_r <- round(mean(clean_ratings, na.rm = TRUE), 2)
sd_r  <- round(sd(clean_ratings, na.rm = TRUE), 2)
min_r <- min(clean_ratings, na.rm = TRUE)
max_r <- max(clean_ratings, na.rm = TRUE)

summary_text <- paste0("Avg: ", avg_r, " | SD: ", sd_r, " (Range: ", min_r, " to ", max_r, ")")
print(summary_text)
```
</details>
