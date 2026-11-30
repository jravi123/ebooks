# Vectorization & Functional Iteration

## Why Learn Functional Iteration and Vectorization?

Traditional loops are essential for low-level algorithms, but writing them in R is often slow, verbose, and error-prone. R's primary strength is **Vectorization**: the ability to perform operations across entire vectors in a single step without writing explicit loops.

For complex data structures (like lists, data frame columns, or nested tables), the tidyverse provides the **`purrr`** package. `purrr`'s **`map()`** family of functions provides a highly readable, type-safe, and robust alternative to writing loops.

### `purrr` Functional Iteration Reference

| Function Family | Return Type | Typical Use Case |
| :--- | :--- | :--- |
| **`map(.x, .f)`** | Always returns a `list` | Inspecting heterogeneous results (models, summaries) |
| **`map_dbl()` / `map_int()` / `map_chr()` / `map_lgl()`** | Atomic vector of that exact type | Extracting scalars cleanly without list flattening |
| **`map2(.x, .y, .f)`** & **`map2_*()`** | List or typed atomic vector | Iterating over two inputs in parallel (e.g. `map2_chr()`) |
| **`map_dfr()`** / **`imap_dfr()`** | Row-bound `tibble` | Combining per-group tables (with index/name `.y` in `imap`) |
| **`keep()`** / **`discard()`** | Filtered list or vector | Selecting or dropping elements matching a predicate |
| **`reduce()`** / **`accumulate()`** | Single scalar or running vector | Compounding products, sums, or iterative merges |
| **`safely()`** | Wrapper returning `list(result, error)` | Running long batch jobs without crashing on one bad element |

---

## Part 1: Vectorization & Element-Wise Arithmetic

In R, basic mathematical operations are performed element-by-element automatically.

```r
prices <- c(10.00, 25.50, 8.00, 120.00)

# 1. Scalar Arithmetic (Vector vs. Number)
taxed_prices <- prices * 1.08
print(taxed_prices) # 10.80 27.54  8.64 129.60

# 2. Vector-Vector Arithmetic (Vectors of Equal Length)
quantities <- c(2, 5, 10, 1)
total_costs <- taxed_prices * quantities
print(total_costs)
```

### The Vector Recycling Rule
If you operate on two vectors of different lengths, R repeats (recycles) the elements of the shorter vector to match the length of the longer vector:

```r
long_vector  <- c(1, 2, 3, 4)
short_vector <- c(10, 20)

# short_vector gets recycled to c(10, 20, 10, 20)
print(long_vector + short_vector) # 11 22 13 24
```

*Warning:* If the longer length is not an exact multiple of the shorter length, R still performs the operation but displays a warning.

---

## Part 2: Functional Mapping with `purrr::map()`

An alternative to writing a `for` loop is using **`map(seq, f)`**, which takes a sequence (list or vector) and maps a function `f` over each element.

### A. Case Study: Compound Random Variables
In traditional statistical models, sample size $n$ is assumed to be fixed. But what if the sample size itself is random? A **compound random variable** is one where a discrete random variable determines the sample size, and another distribution is drawn that many times.

Let's simulate three random samples where the sample sizes are randomized between 8 and 10:

```r
library(tidyverse)
library(purrr)

r_pois_norm <- function(n, mu = 0, sd = 1) {
  replicate(n, {
    # Generate random sample size between 8 and 10
    n_i <- sample(8:10, 1)
    rnorm(n_i, mu, sd)
  }, simplify = FALSE)
}

samples <- r_pois_norm(3)
print(samples) # Returns a list of 3 vectors of random lengths
```

---

### B. Extracting Statistics using `map()`
How can we extract the maximum value from each random sample?

```r
# map() always returns a LIST
map(samples, max)
```

To find the maximum absolute value (magnitude), we can define a helper function or chain operations:

```r
# Option 1: Custom helper function
get_max_magnitude <- function(x) {
  max(abs(x))
}
map(samples, get_max_magnitude)

# Option 2: Chained mappings
map(samples, abs) |> map(max)
```

---

### C. Type-Safe Maps: `map_*()`
Because `map()` always returns a list, you often need to flatten the output to a standard atomic vector. `purrr` provides typed map variants:
* **`map_dbl()`**: Returns a double-precision (decimal) vector.
* **`map_int()`**: Returns an integer vector.
* **`map_lgl()`**: Returns a logical (boolean) vector.
* **`map_chr()`**: Returns a character (string) vector.

```r
# Return a standard double vector directly
max_magnitudes <- map_dbl(samples, ~ max(abs(.x)))
print(max_magnitudes)

# Return a character vector of column classes across mpg
map_chr(mpg, ~ class(.x)[1])
```

---

### D. Passing Ellipsis Arguments
If the nested function accepts optional arguments, you can pass them as trailing parameters in the map function:

```r
samples_missing <- samples
samples_missing[[1]][1] <- NA # Introduce missing value

# Pass na.rm = TRUE down to mean()
map_dbl(samples_missing, mean, na.rm = TRUE)
```

---

## Part 3: Advanced Mapping Operations

### A. Parallel Mapping: `map2()` and `map2_*()`
To map over two vectors or lists in parallel, use **`map2()`** (returns a list) or typed variants **`map2_chr()`**, **`map2_dbl()`**, **`map2_int()`**, and **`map2_lgl()`**:

```r
# Generate secondary outcomes in parallel
samples_y <- map(samples, ~ runif(length(.x)))

# Calculate correlations within each sample in parallel
map2_dbl(samples, samples_y, cor)

# Calculate ratio averages with anonymous formulas: .x represents list 1, .y list 2
map2_dbl(samples, samples_y, ~ mean(.x / .y))
```

---

### B. List Filtering: `keep()` and `discard()`
Instead of using complex indexing, filter lists using predicate checks:

```r
# Retain only samples with more than 9 elements
keep(samples, ~ length(.x) > 9)

# Discard samples with average magnitudes below 1.0
discard(samples, ~ mean(abs(.x)) < 1.0)
```

---

### C. Loop Accumulations: `reduce()` and `accumulate()`
Many traditional loops accumulate values across iterations. `purrr` replaces this bookkeeping using `reduce()` (combining elements) and `accumulate()` (returning intermediate states):

```r
# Sum a vector
reduce(c(1, 10, 100, 2), `+`) # 113

# Track running sums
accumulate(c(1, 10, 100, 2), `+`) # 1 11 111 113
```

---

### D. Table-Returning Maps: `map_dfr()` and `imap_dfr()`
To bind mapped outputs together into a tidy data frame, use **`map_dfr()`** (row bind) or **`map_dfc()`** (column bind). 

To preserve group indices, use an **indexed map (`imap_dfr`)** where `.x` is the value and `.y` is the sequence index:

```r
# Row bind lists into a single dataframe preserving sample IDs
combined_df <- imap_dfr(samples, ~ tibble(value = .x, sample_id = .y))

# Perform centering on group means
combined_df |>
  group_by(sample_id) |>
  mutate(centered_value = value - mean(value))
```

---

### E. Handling Execution Errors with `safely()`
If you run `map()` over a list where a single item is corrupted, the entire process crashes:

```r
corrupt_list <- list(1, 10, "corrupted", 7)
# map(corrupt_list, log) # CRASHES!
```

To prevent crashes and capture errors gracefully, wrap your function in **`safely()`**. It returns a list containing two elements for each index: `result` and `error`.

```r
# Wrap log function safely
safe_log <- safely(log)

# Execute without crashing
outputs <- map(corrupt_list, safe_log)

# Inspect outcomes
print(outputs[[3]]) # result is NULL, error contains diagnostic message
```

---

## Hands-on Exercises

### Exercise 1 (Warmup): Vectorized Bulk Discounts & Tax Calculation
**How can we perform price-times-quantity math, apply a conditional threshold discount, and add sales tax across an entire order array without writing a `for` loop?**

*Analytical Guidance*:
Use element-wise arithmetic and vectorized `if_else()`:
1. Define `prices <- c(25, 60, 120, 15, 200)` and `qty <- c(3, 1, 2, 5, 1)`.
2. Compute `subtotals <- prices * qty`.
3. Apply a 10% discount (`* 0.9`) to items where `subtotals >= 100` using `if_else()`, then multiply by `1.06` to include 6% sales tax.
4. Print a clean summary tibble of `prices`, `qty`, `subtotals`, and `final_totals`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)

prices <- c(25, 60, 120, 15, 200)
qty    <- c(3, 1, 2, 5, 1)

subtotals <- prices * qty
discounted <- if_else(subtotals >= 100, subtotals * 0.9, subtotals)
final_totals <- discounted * 1.06

tibble(
  price = prices,
  qty = qty,
  subtotal = subtotals,
  final_total = round(final_totals, 2)
)
```
</details>

---

### Exercise 2 (Basic): Column-Wise DataFrame Inspection (`map`, `map_chr` & `map_int`)
**How can we iterate across the columns of a dataset to extract unified descriptive statistics, column types, and distinct counts without hardcoding column names?**

*Analytical Guidance*:
Generate column summaries across built-in datasets:
1. Load `library(tidyverse)` and `library(nycflights13)`.
2. Use `map(flights, summary)` to generate a summary list across every column of `flights`, and print the first 3 elements.
3. Use `map_chr(mpg, ~ class(.x)[1])` and `map_int(mpg, n_distinct)` to inspect column types and unique category counts in `mpg`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)
library(nycflights13)

# Map summary function across all columns of flights
column_summaries <- map(flights, summary)
print(column_summaries[1:3])

# Typed summaries across mpg columns
print(map_chr(mpg, ~ class(.x)[1]))
print(map_int(mpg, n_distinct))
```
</details>

---

### Exercise 3 (Applied): Extracting First Words in Parallel with `map2_chr()`
**How can we parse a list of categorical fruit labels in parallel to extract only their first words, handling single-word categories gracefully?**

*Analytical Guidance*:
Process parallel text arrays. Your analysis should:
1. Identify the position of the first space inside `stringr::fruit` using:
   `first_space <- str_locate(stringr::fruit, " ")[, 1]`.
2. Write a custom parsing function `get_first_word <- function(text, space_idx)` that:
   * Returns the entire text string if `space_idx` is `NA` (the fruit name is a single word).
   * Otherwise, extracts the text from character `1` to `space_idx - 1` using `str_sub()`.
3. Use type-safe **`map2_chr()`** directly to extract a character vector of first words, printing the first 15 results.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)

# Find first space indices
first_space <- str_locate(stringr::fruit, " ")[, 1]

# Define extraction logic
get_first_word <- function(text, space_idx) {
  if (is.na(space_idx)) {
    return(text)
  }
  return(str_sub(text, start = 1, end = space_idx - 1))
}

# Map over lists in parallel returning a character vector directly
first_words <- map2_chr(stringr::fruit, first_space, get_first_word)

# Display results
print(head(first_words, 15))
```
</details>

---

### Exercise 4 (Intermediate): Predicate Filtering & Portfolio Accumulation (`keep`, `reduce`, `accumulate`)
**How can we compute compounded portfolio balances month-by-month with `accumulate()` and `reduce()`, and filter list samples cleanly using `keep()`?**

*Analytical Guidance*:
Replace accumulator loops and manual list filtering:
1. Given `growth <- c(1.03, 0.98, 1.05, 1.02, 0.99, 1.04)`, use `reduce(growth, `*`)` to compute the overall 6-month growth multiplier, and multiply `1000 * accumulate(growth, `*`)` to track month-end balances on a `$1,000` investment.
2. Given `batches <- list(a = c(12, 15, 14), b = c(9, 11), c = c(20, 22, 19, 25))`, use `keep()` to retain only batches with at least 3 observations (`~ length(.x) >= 3`), then calculate the mean of each retained batch with `map_dbl()`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)

growth <- c(1.03, 0.98, 1.05, 1.02, 0.99, 1.04)

total_multiplier <- reduce(growth, `*`)
monthly_balances <- 1000 * accumulate(growth, `*`)

cat("Total 6-month multiplier:", round(total_multiplier, 4), "\n")
print(round(monthly_balances, 2))

batches <- list(a = c(12, 15, 14), b = c(9, 11), c = c(20, 22, 19, 25))
batches |>
  keep(~ length(.x) >= 3) |>
  map_dbl(mean)
```
</details>

---

### Exercise 5 (Challenge): Fault-Tolerant Batch Summaries with `safely()` & `imap_dfr()`
**How can we process a batch of regional datasets without crashing on corrupt text entries, inspect captured errors, and combine valid numeric regions into a tidy summary table?**

*Analytical Guidance*:
Combine error capture, predicate filtering, and indexed row binding:
1. Start with `regions <- list(North = c(10, 14, 18), South = c("bad_data"), East = c(22, 25, 19, 24))`.
2. Wrap `mean` in `safely()` and apply it across `regions` with `map()` to inspect why `"South"` failed without stopping execution.
3. Use `keep(regions, is.numeric)` to retain valid numeric vectors, and bind a tidy summary tibble (`region`, `n`, `mean_val`, `sd_val`) using `imap_dfr()`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(tidyverse)

regions <- list(
  North = c(10, 14, 18),
  South = c("bad_data"),
  East = c(22, 25, 19, 24)
)

# 1. Fault-tolerant execution capturing the error in South
safe_means <- map(regions, safely(mean))
print(safe_means$South)

# 2. Keep numeric regions and build a tidy regional summary tibble
clean_summary <- regions |>
  keep(is.numeric) |>
  imap_dfr(~ tibble(
    region = .y,
    n = length(.x),
    mean_val = mean(.x),
    sd_val = sd(.x)
  ))

print(clean_summary)
```
</details>
