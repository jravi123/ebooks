# Packages and Libraries

## Why Learn Packages in Data Analytics?

Imagine you are analyzing a massive transaction log. You need to:
1. Filter out cancelled transactions.
2. Group the remaining sales by store region.
3. Compute the average sales amount per region.
4. Draw a beautiful bar chart showing region-wise sales.

If you write this in base R, you have to manage subsetting indices, use complicated aggregate formulas, and write verbose graphing code. 

Instead, you want to use a highly readable language for data manipulation like `dplyr` and a state-of-the-art charting library like `ggplot2`:
```r
# Leveraging specialized packages (Tidyverse)
library(dplyr)
library(ggplot2)

ggplot(mpg, aes(y = manufacturer)) + geom_bar()
```

R's core installation is powerful, but its true strength lies in its ecosystem of over 20,000 add-on bundles called **Packages**. Let's learn how to download, load, and manage packages in R.

---

## 1. What is CRAN?
The **Comprehensive R Archive Network (CRAN)** is a global network of servers that hosts the official R software and thousands of tested R packages. 

---

## 2. Installing and Loading Packages

Think of packages like light bulbs: you **install** a bulb into the socket **once**, and you **flip the switch (`library()`)** every time you walk into the room (start a new R session):

| Action | R Command | Quotes Required? | How Often? | Purpose |
| :--- | :--- | :--- | :--- | :--- |
| **Install** | `install.packages("dplyr")` | Yes (`"dplyr"`) | Once per computer | Downloads package from CRAN to your hard drive |
| **Load** | `library(dplyr)` | Optional (`dplyr`) | Every new R script/session | Loads package into active memory |
| **Direct Namespace Call** | `dplyr::filter(...)` | No | Whenever needed | Calls a specific package's function unambiguously |

### Installing: `install.packages()`
To download a package from CRAN to your computer, use `install.packages()`. The package name **must** be inside quotation marks. You only need to run this command **once** per computer.

```r-norun
# Download and install dplyr from CRAN (run once in local RStudio)
install.packages("dplyr")
```

### Loading: `library()`
Before you can use a package in a script, you must load it into R's memory. The package name does **not** need to be in quotes. You must run this command in **every session/script** where you use the package.

```r
# Load the package into memory
library(dplyr)
```

---

## 3. Namespace Resolution: The `::` Operator
Sometimes two packages define a function with the exact same name (for example, `dplyr::filter()` for filtering data frame rows vs. `stats::filter()` for time-series filtering). This is called a **namespace conflict**.

* By default, R uses the version from whichever package was loaded **most recently**.
* Using the double-colon **`package::function()`** operator lets you call a function unambiguously from a specific package, even without running `library()` first:

```r
# Call filter(), select(), pull(), and str_to_title() directly using package::function()
library(ggplot2)
audi_records <- dplyr::filter(mpg, manufacturer == "audi")
audi_subset <- dplyr::select(audi_records, manufacturer, model, hwy)
print(head(audi_subset, 4))

# Extract a column vector with dplyr::pull() and format text with stringr::str_to_title()
audi_makes <- dplyr::pull(audi_subset, manufacturer)
print(stringr::str_to_title(head(audi_makes, 4)))
```

---

## 4. Key R Packages for Data Analytics

In R, data analysts heavily rely on a collection of packages called the **Tidyverse**, designed specifically for data science:

| Package | Description | Key Functions |
| :--- | :--- | :--- |
| **dplyr** | The grammar of data manipulation. | `filter()`, `select()`, `mutate()`, `summarize()` |
| **ggplot2** | The industry standard for data visualization. | `ggplot()`, `geom_point()`, `geom_line()` |
| **tidyr** | Tools for cleaning and reshaping messy data. | `pivot_longer()`, `pivot_wider()`, `drop_na()` |
| **readr** | Fast, user-friendly way to import flat files (CSV, TSV). | `read_csv()`, `read_tsv()` |
| **stringr** | Expressive functions for character string manipulation. | `str_detect()`, `str_replace()` |
| **lubridate** | Makes working with dates and times simple. | `ymd()`, `hms()`, `now()` |

---

## Hands-on Exercises

### Exercise 1: Loading and Explicit Namespace Call (Warmup)
Imagine you have a data frame of employee records: `employees <- data.frame(Name = c("Alice", "Bob"), Salary = c(50000, 60000))`.
Write R code to:
1. Load the `dplyr` package using `library()`.
2. Extract the `Salary` column as a vector using `dplyr::pull(employees, Salary)`.
3. Print the resulting salary vector.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(dplyr)

employees <- data.frame(Name = c("Alice", "Bob"), Salary = c(50000, 60000))

salaries <- dplyr::pull(employees, Salary)
print(salaries) # 50000 60000
```
</details>

---

### Exercise 2: Formatting Text with `stringr::` (Basic)
The `stringr` package provides clean helpers for text formatting.
Write R code to:
1. Call `stringr::str_to_title("r programming language")` directly using the `::` operator.
2. Call `stringr::str_to_title("exploring us emergency room data")` directly using the `::` operator.
3. Print both results.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
title_one <- stringr::str_to_title("r programming language")
title_two <- stringr::str_to_title("exploring us emergency room data")

print(title_one) # "R Programming Language"
print(title_two) # "Exploring Us Emergency Room Data"
```
</details>

---

### Exercise 3: Resolving a Namespace Conflict on `mpg` (Applied)
Both `stats` (loaded automatically with R) and `dplyr` contain a function named `filter()`.
Write R code to:
1. Load `ggplot2` (which provides the `mpg` dataset).
2. Use `dplyr::filter()` with explicit namespace syntax to keep only rows where `manufacturer == "audi"` and `year == 2008`.
3. Print the number of matching rows using `nrow()` and display the first 5 rows with `head()`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(ggplot2)

audi_2008 <- dplyr::filter(mpg, manufacturer == "audi", year == 2008)
print(paste("Matching Audi 2008 models:", nrow(audi_2008)))
print(head(audi_2008, 5))
```
</details>

---

### Exercise 4: Exploring Built-in Package Datasets (Intermediate)
Many packages bundle practice datasets (such as `ggplot2::mpg` and `ggplot2::diamonds`).
Write R code to:
1. Load `dplyr` and inspect the dimensions of `ggplot2::diamonds` using `dim(ggplot2::diamonds)`.
2. Extract the `price` column using `dplyr::pull(ggplot2::diamonds, price)`.
3. Compute and print the mean and median diamond price rounded to the nearest dollar.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(dplyr)

print(dim(ggplot2::diamonds))
prices <- dplyr::pull(ggplot2::diamonds, price)

print(paste("Mean price: $", round(mean(prices))))
print(paste("Median price: $", round(median(prices))))
```
</details>

---

### Exercise 5: Combining Multiple Tidyverse Packages (Challenge)
Combine functions from `dplyr`, `stringr`, and `ggplot2` in one clean script:
1. Load `dplyr`, `stringr`, and `ggplot2`.
2. Filter `mpg` with `dplyr::filter()` to keep cars where `hwy >= 30`.
3. Select only `manufacturer`, `model`, `year`, and `hwy` with `dplyr::select()`, and print the first 6 rows.
4. Extract `manufacturer` using `dplyr::pull()` and format the first 6 makes with `stringr::str_to_title()`.
5. Extract `hwy` using `dplyr::pull()` and print the rounded mean highway mileage (`round(mean(...), 1)`).

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
library(dplyr)
library(stringr)
library(ggplot2)

top_cars <- dplyr::filter(mpg, hwy >= 30)
top_cars <- dplyr::select(top_cars, manufacturer, model, year, hwy)
print(head(top_cars, 6))

formatted_makes <- stringr::str_to_title(head(dplyr::pull(top_cars, manufacturer), 6))
print(formatted_makes)

avg_hwy <- round(mean(dplyr::pull(top_cars, hwy)), 1)
print(paste("Average highway MPG (30+ cars):", avg_hwy))
```
</details>
