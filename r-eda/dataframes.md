# Data Frames (Tabular Structures)

## Why Learn Data Frames in Data Analytics?

Imagine you are analyzing customer registration data. You have the following details for three customers:
* **Names**: Alice, Bob, Charlie
* **Ages**: 25, 32, 19
* **Subscription Status**: `TRUE`, `FALSE`, `TRUE`

If you keep these as three separate vectors, filtering for "active subscribers over 20 years old" is challenging. If you sort or reorder one vector, it falls out of sync with the others.

You need a spreadsheet-like structure where columns have names, but rows represent connected records.

In R, this structure is a **Data Frame (`data.frame`)**. It is R's native 2D grid structure. In this chapter, we will learn how to create data frames, inspect their structures, extract rows or columns, and filter for target subsets.

---

## 1. Creating a Data Frame
A data frame is constructed using the `data.frame()` function, combining vectors of the **exact same length** as columns:

```r
# Create vectors
names <- c("Alice", "Bob", "Charlie")
ages <- c(25, 32, 19)
active <- c(TRUE, FALSE, TRUE)

# Combine into a data frame
customers <- data.frame(Name = names, Age = ages, ActiveStatus = active)
print(customers)
```

---

## 2. Inspecting Data Frames
When working with larger datasets, you cannot print the whole table to the console. R provides helpful functions to inspect tables:
* **`dim(df)`**: Returns dimensions (rows, columns).
* **`nrow(df)`** / **`ncol(df)`**: Returns the number of rows or columns.
* **`colnames(df)`**: Lists all column names.
* **`head(df, n)`**: Prints the first `n` rows.
* **`str(df)`**: Displays the structure of the data frame (column types, dimensions).
* **`summary(df)`**: Provides statistical summary statistics for each column.

```r
# Inspect customer data frame structure, dimensions, and column names
print(dim(customers))
print(colnames(customers))
str(customers)
```

---

## 3. Selecting Columns and Rows (Indexing)
Like vectors, data frames use square brackets `[row, column]` for indexing. Every cell sits at the intersection of a **row** (observation) and a **column** (variable):

| Row Index | Col 1: `Name` | Col 2: `Age` | Col 3: `ActiveStatus` |
| :--- | :--- | :---: | :---: |
| **Row 1** | `"Alice"` | `25` | `TRUE` |
| **Row 2** | `"Bob"` | `32` | `FALSE` |
| **Row 3** | `"Charlie"` | `19` | `TRUE` |

| Expression | What It Selects | Return Type |
| :--- | :--- | :--- |
| `customers[1, 2]` | Single cell at Row 1, Column 2 (`25`) | Scalar value (`numeric`) |
| `customers[2, ]` | Entire Row 2 (`"Bob"`, `32`, `FALSE`) | 1-row `data.frame` |
| `customers[, 1]` | Entire Column 1 (`"Alice"`, `"Bob"`, `"Charlie"`) | `character` vector |
| `customers$Age` | Entire `Age` column (`25`, `32`, `19`) | `numeric` vector |

You can also add or update a column directly with `$` (e.g., `customers$IsAdult <- customers$Age >= 21`).

```r
# Get Alice's Age (Row 1, Column 2)
print(customers[1, 2]) # 25

# Get Bob's entire record (Row 2)
print(customers[2, ]) 

# Get all Names (Column 1)
print(customers[, 1]) # "Alice" "Bob" "Charlie"

# Alternative: Get all Ages using $, and add a calculated column
print(customers$Age)  # 25 32 19
customers$IsAdult <- customers$Age >= 21
print(customers)
```

---

## 4. Subsetting / Filtering Data
In data science, we constantly filter tables based on logical conditions. We can place a logical comparison inside the row position of `df[row_condition, ]`:

```r
# Find all rows where Age is greater than 20
adult_rows <- customers[customers$Age > 20, ]
print(adult_rows)

# Find active customers
active_customers <- customers[customers$ActiveStatus == TRUE, ]
print(active_customers)
```

### Why the Comma `,` and Trailing Blank Space are Critical
Because a data frame is 2-dimensional, R always expects index queries to specify both dimensions, separated by a comma: `df[row_index, column_index]`.

* **The Trailing Blank Space (`df[condition, ]`)**: By placing the condition *before* the comma and leaving the column slot *after* the comma completely blank, you are telling R: "Filter the **rows** based on my condition, and **return all columns**."
* **Omitting the Comma (`df[condition]`)**: If you forget the comma (e.g., `customers[customers$Age > 20]`), R will fall back to treating the data frame as a 1D list of *columns* (since a data frame is internally a list of column vectors). It will try to use the condition to filter columns rather than rows, which either returns completely wrong results (such as subsetting specific columns) or triggers a confusing error!

> [!IMPORTANT]
> **Rule of thumb for square brackets `[]`:**
> * `df[condition, ]` (with comma) $\rightarrow$ filters **rows** (observations).
> * `df[columns]` (no comma) $\rightarrow$ selects **columns** (variables).

## 5. Sorting and Reordering Data: `sort()` vs. `order()`
When sorting data in R, it is critical to distinguish between `sort()` and `order()` to avoid corrupting your rectangular tables:

* **`sort(x)`**: Returns the values of vector `x` rearranged in ascending order. It works on single vectors but **cannot** be used to sort data frames.
* **`order(x)`**: Returns the **indices (row positions)** of the elements in their sorted order. This index vector is the standard way to sort matching columns or data frame rows.

### Example: Keeping Records in Sync
Imagine we have a small table of patient heart rates:

```r
patients <- data.frame(
  Name = c("Alice", "Bob", "Charlie", "David"),
  HR   = c(80, 72, 95, 68)
)
```

Using `sort(patients$HR)` yields `68 72 80 95`, but throws away which patient has which heart rate! Instead, `order(patients$HR)` returns the **row positions** needed to sort the whole table in sync (`indices = c(4, 2, 1, 3)`):

| Original Row | `Name` | `HR` | Position in `order(patients$HR)` | Resulting Sorted Row |
| :---: | :--- | :---: | :--- | :--- |
| `1` | `Alice` | `80` | 3rd smallest (index `1`) | Row 1: `David` (`68`) |
| `2` | `Bob` | `72` | 2nd smallest (index `2`) | Row 2: `Bob` (`72`) |
| `3` | `Charlie` | `95` | 4th smallest (index `3`) | Row 3: `Alice` (`80`) |
| `4` | `David` | `68` | 1st smallest (index `4`) | Row 4: `Charlie` (`95`) |

```r
indices <- order(patients$HR)
print(indices)  # Output: 4 2 1 3 (Row 4 is smallest, then 2, 1, 3)

# Pass the indices to the row position inside square brackets to sort the entire table:
sorted_patients <- patients[indices, ]
print(sorted_patients)
```

---

## 6. Modern Tables: Tibble vs. data.frame
While base R provides `data.frame`, the tidyverse package `tibble` provides a modern alternative.

```r
library(dplyr)
# Create a tibble
cust_tibble <- tibble(
  Name = c("Alice", "Bob", "Charlie"),
  Age = c(25, 32, 19)
)
print(class(cust_tibble))
# Output displays three classes: "tbl_df" "tbl" "data.frame"
```

### Why use Tibbles?
1. **Painless Printing**: A tibble only prints the first 10 rows and lists column data types (e.g., `<chr>`, `<dbl>`), preventing console flooding.
2. **Strict Subsetting**: Double brackets `[[ ]]` are required to extract single columns as vectors, avoiding silent type conversions.
3. **`glimpse()`**: A tidyverse function to view data columns transpose-style (useful for very wide tables):

```r
glimpse(cust_tibble)

# Many packages bundle ready-to-use tibbles, such as ggplot2::mpg (car fuel economy)
library(ggplot2)
print(head(mpg, 3))
```

---

## 7. Combining Tables: `rbind()` and `cbind()`
To merge different vectors or tables together, R provides two functions:

* **`rbind(...)`**: Binds/joins data frames or matrices by **row** (adds observations). The tables must have the **exact same column names**.
* **`cbind(...)`**: Binds/joins data frames, matrices, or vectors by **column** (adds new variables). The items must have the **exact same number of rows**.

```r
# rbind example (adding a row/observation)
t1 <- tibble(Name = "Alice", Age = 25)
t2 <- tibble(Name = "Bob", Age = 32)
combined_rows <- rbind(t1, t2)
print(combined_rows)

# cbind example (adding a column/variable)
new_info <- c("Boston", "Chicago")
combined_cols <- cbind(combined_rows, City = new_info)
print(combined_cols)
```

---

## 8. Importing and Exporting Data (File I/O)
In real-world data science, you rarely type datasets by hand. The tidyverse package **`readr`** is the standard way to load and save data.

### Loading Delimited Files: `read_csv()`
* **`read_csv(file)`**: Reads a Comma-Separated Values (CSV) file into a tibble. It can read files stored locally on your computer, or fetch them directly from a web URL!
* **`read_tsv(file)`**: Reads a Tab-Separated Values (TSV) file.

```r
library(readr)

# Option A: Loading from a local file path
# titanic <- read_csv("data/titanic.csv")

# Option B: Loading directly from a web URL
# (Let's load the famous Titanic passenger dataset)
titanic_url <- "https://raw.githubusercontent.com/jravi123/datasets/main/titanic.csv"
titanic <- read_csv(titanic_url)

# Display the first few rows of the loaded dataset
head(titanic)
```

> [!CAUTION] The GitHub URL Trap
> When loading a CSV file hosted on GitHub, beginners often copy the standard browser URL (e.g., `https://github.com/jravi123/datasets/blob/main/titanic.csv`). 
> 
> Passing this `/blob/` URL to `read_csv()` will trigger parsing errors or return an empty table because the URL points to the **HTML web page** that renders the table on GitHub, not the raw CSV data.
> 
> Always click the **"Raw"** button on GitHub to get the raw text URL (which begins with `https://raw.githubusercontent.com/...` and removes the `/blob/` segment). This raw URL is the one you must pass to `read_csv()`.

### Handling Common CSV Issues
Sometimes CSV files contain metadata at the top, comments, or missing value indicators. `read_csv` handles this via keyword arguments:
1. **Skipping Rows**: Use `skip = n` to skip metadata headers, or use `comment = "#"` to skip lines beginning with a comment symbol.
2. **Missing Column Headers**: If the CSV file has no header row, set `col_names = FALSE` (R will assign names like `X1`, `X2`) or pass a character vector of names: `col_names = c("Product", "Price", "Qty")`.
3. **Specifying Missing (NA) values**: If missing data is represented by special symbols like `.` or `N/A`, specify them using the `na` argument: `na = c(".", "N/A")`.
4. **Enforcing Column Types**: R tries to guess column types based on the first 1,000 rows. You can override R's guess using the `col_types` parameter:

```r
# Load file and explicitly specify column types
# df <- read_csv("sales_data.csv",
#   col_types = cols(
#     Transaction_ID = col_integer(),
#     Price = col_double(),
#     Date = col_date(format = "%Y-%m-%d")
#   )
# )
```

### Exporting / Saving Data
To write a data frame back to disk, use **`write_csv()`**:

```r
# write_csv(combined_cols, "output_data.csv")
```

### Native R Binary Files: RDS
If you want to save a complex R object (like a list, factor, or model) while preserving its exact classes (e.g. maintaining factor levels), write it to an **RDS** binary file using **`write_rds()`** and read it with **`read_rds()`**:

```r-norun
# Save to RDS
# write_rds(combined_cols, "my_dataset.rds")

# Load from RDS
# my_data <- read_rds("my_dataset.rds")
```

---

## Hands-on Exercises

### Exercise 1: Building & Inspecting a Sales Ledger (Warmup)
Create a data frame representing sales transactions with three columns: `Product` (`"Laptop"`, `"Mouse"`, `"Keyboard"`), `Price` (`1200`, `25`, `75`), and `Quantity` (`2`, `10`, `5`).
Write R code to:
1. Create and print the `ledger` data frame.
2. Calculate the average `Price` using `mean(ledger$Price)`.
3. Retrieve and print its dimensions with `dim(ledger)` and column names with `colnames(ledger)`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
ledger <- data.frame(
  Product = c("Laptop", "Mouse", "Keyboard"),
  Price = c(1200, 25, 75),
  Quantity = c(2, 10, 5)
)

print(ledger)

avg_price <- mean(ledger$Price)
print(paste("Average Price: $", avg_price))

print(dim(ledger))      # 3 rows, 3 columns
print(colnames(ledger)) # "Product" "Price" "Quantity"
```
</details>

---

### Exercise 2: Indexing Cells & Adding a Calculated Column (Basic)
Using the `ledger` table from Exercise 1:
1. Extract the price of the 3rd product (`Keyboard`) using `[row, col]` indexing (`ledger[3, 2]`).
2. Add a new column `Total` equal to `ledger$Price * ledger$Quantity`.
3. Print the updated `ledger` and compute the grand total revenue (`sum(ledger$Total)`).

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
ledger <- data.frame(
  Product = c("Laptop", "Mouse", "Keyboard"),
  Price = c(1200, 25, 75),
  Quantity = c(2, 10, 5)
)

print(ledger[3, 2]) # 75

ledger$Total <- ledger$Price * ledger$Quantity
print(ledger)
print(paste("Grand Total Revenue: $", sum(ledger$Total))) # 3025
```
</details>

---

### Exercise 3: Filtering High-Value Sales (Applied)
Using the `ledger` data frame:
1. Re-create `ledger` (with `Product`, `Price`, `Quantity`).
2. Filter and print only the rows where `Price * Quantity` (total value) is strictly greater than `$200` using `[condition, ]` (remember the trailing comma!).

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
ledger <- data.frame(
  Product = c("Laptop", "Mouse", "Keyboard"),
  Price = c(1200, 25, 75),
  Quantity = c(2, 10, 5)
)

# Calculate total value and filter rows
high_value_sales <- ledger[(ledger$Price * ledger$Quantity) > 200, ]
print(high_value_sales)
# Laptop (2400), Mouse (250), and Keyboard (375) are all > 200
```
</details>

---

### Exercise 4: Sorting Safely with `order()` & Adding Rows with `rbind()` (Intermediate)
Suppose a fourth transaction arrives: `new_sale <- data.frame(Product = "Monitor", Price = 300, Quantity = 3)`.
Write R code to:
1. Combine `ledger` and `new_sale` into `full_ledger` using `rbind()`.
2. Add a `Total` column (`full_ledger$Price * full_ledger$Quantity`).
3. Sort `full_ledger` from **highest `Total` to lowest** using `order(full_ledger$Total, decreasing = TRUE)` inside `[indices, ]`, and print the sorted table.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
ledger <- data.frame(
  Product = c("Laptop", "Mouse", "Keyboard"),
  Price = c(1200, 25, 75),
  Quantity = c(2, 10, 5)
)
new_sale <- data.frame(Product = "Monitor", Price = 300, Quantity = 3)

full_ledger <- rbind(ledger, new_sale)
full_ledger$Total <- full_ledger$Price * full_ledger$Quantity

sorted_ledger <- full_ledger[order(full_ledger$Total, decreasing = TRUE), ]
print(sorted_ledger)
```
</details>

---

### Exercise 5: Exploring & Subsetting the `mpg` Tibble (Challenge)
Load `ggplot2` (or `tidyverse`) to access the built-in `mpg` tibble of car fuel economy.
Write R code to:
1. Inspect `mpg` using `dim(mpg)` and `colnames(mpg)`.
2. Subset `mpg` to keep only cars with highway mileage `hwy >= 35` AND city mileage `cty >= 28` using `[condition, ]`.
3. Sort those fuel-efficient cars by `hwy` descending using `order(..., decreasing = TRUE)`.
4. Print the `manufacturer`, `model`, `year`, `cty`, and `hwy` columns of the top 5 rows (`head(..., 5)`).

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(ggplot2)

print(dim(mpg))
print(colnames(mpg))

efficient <- mpg[mpg$hwy >= 35 & mpg$cty >= 28, ]
efficient_sorted <- efficient[order(efficient$hwy, decreasing = TRUE), ]

cols <- c("manufacturer", "model", "year", "cty", "hwy")
print(head(efficient_sorted[, cols], 5))
```
</details>
