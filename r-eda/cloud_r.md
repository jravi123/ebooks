# Running R in the Browser & Cloud (Learning Buddy, Google Colab & Posit Cloud)

You do not have to install R locally to practice almost everything in this course. **Learning Buddy** (this interactive workbook) already includes a built-in browser-based R environment that runs almost all R code, data wrangling, visualization, and exercises directly on the page (everything except live Shiny web apps, which require RStudio Desktop or Posit Cloud). Because reproducible R scripts are plain text, the exact same `.R` code works seamlessly across Learning Buddy, RStudio Desktop, Posit Cloud, and Google Colab.

---

## Choosing Your R Environment

| Feature | Learning Buddy (This Workbook) | RStudio Desktop | Posit Cloud | Google Colab |
| :--- | :--- | :--- | :--- | :--- |
| **Installation needed?** | No (runs directly in your browser) | Yes (R + RStudio) | No (browser IDE) | No (browser notebook) |
| **Interface style** | Interactive code blocks inside chapters | 4-pane RStudio IDE | 4-pane RStudio IDE | Cell-by-cell notebook |
| **Runs live Shiny apps?** | No (run Shiny locally or on Posit Cloud) | Yes | Yes | Limited / requires setup |
| **Works offline?** | After page/cache loads | Yes | No | No |
| **Best for** | Practicing chapters and exercises right in the workbook | Daily work, large files, Shiny apps, final projects | Classroom labs, Chromebooks, matching RStudio | Quick experiments mixing notes and code |

---

## 1. Running R Directly in Learning Buddy (This Workbook)

Every runnable R block in this workbook executes directly inside your browser-based R environment with zero setup:

* Click inside any code block to edit values or write your exercise solution, then click **Run Code** to see the output immediately below.
* Standard `r` blocks on the same page share a single R session, so variables created in one block remain available in subsequent blocks until you refresh the page.
* Almost all course topics (basics, `tidyverse`, `ggplot2`, modeling, and exercises) run right here. Only **live Shiny dashboards** (`shinyApp(ui, server)`) require RStudio Desktop or Posit Cloud because Shiny needs an active background server.

```r
# Try running this directly in Learning Buddy's browser-based R environment!
daily_cups <- c(85, 92, 78, 105, 110)
total_cups <- sum(daily_cups)
avg_cups <- mean(daily_cups)

print(paste("Total cups:", total_cups, "| Average per day:", avg_cups))
```

---

## 2. Using Google Colab for R

Google Colab is widely known for Python, but it also natively supports R! Since Colab notebooks execute on Google's cloud servers, you can run statistical analyses directly from any browser.

### The Quick Shortcut Link
The fastest way to open a brand-new R notebook in Google Colab is:
👉 **<a href="https://colab.research.google.com/#create=true&language=r" target="_blank" rel="noopener noreferrer">Colab-R</a>**

This link automatically starts a new Google Colab notebook configured with the R runtime.

### Switching an Existing Notebook from Python to R
If you already have a Google Colab notebook open, you can switch its execution engine to R:

1. Click **Runtime** in the top menu bar.
2. Select **Change runtime type**.
3. Under **Runtime type**, choose **R** (instead of Python 3).
4. Click **Save**.

### Running R Code in Colab
Once the runtime is set to R, every code cell executes standard R code (you can test the exact same code right here in the interactive browser editor below):

```r
# This same R code runs in Learning Buddy, RStudio Desktop, Posit Cloud, and Google Colab!
numbers <- c(10, 20, 30, 40, 50)
mean_val <- mean(numbers)
print(paste("The average is:", mean_val))
```

---

## 3. Using Posit Cloud (Recommended Full-IDE Cloud Option)

For a cloud setup that matches RStudio Desktop's exact four-pane layout and also supports running Shiny apps, use **Posit Cloud** (formerly RStudio Cloud):

1. Visit **<a href="https://posit.cloud/" target="_blank" rel="noopener noreferrer">https://posit.cloud/</a>** and sign up for a free account.
2. Click **New Project** -> **New RStudio Project**.
3. Wait a few seconds for the cloud RStudio workspace to launch in your browser. You can write scripts, inspect the Environment pane, open the Terminal, and generate plots just like on a local machine.

>[!CALLOUT] Which Environment Should I Pick?
>* Use **Learning Buddy** (right here in the workbook) for fast, zero-setup reading and practicing almost all R code and exercises.
>* Use **Posit Cloud** or **RStudio Desktop** when you need the full 4-pane IDE, local file/project management, or live **Shiny** web applications.
>* Use **Google Colab** if you prefer a cell-based notebook format (similar to Jupyter) for quick interactive tests.

---

## Hands-on Exercises

Test your interactive R environment with these progressive warmups (every script below works identically in Learning Buddy, Posit Cloud, Google Colab, and RStudio Desktop).

### Exercise 1: Sanity Check in Your Environment (Warmup)
Verify that R can evaluate expressions and store state cleanly:
1. Create two variables: `hours_studied <- 4` and `days <- 5`.
2. Compute `total_hours <- hours_studied * days`.
3. Print `"Total study hours:"` alongside `total_hours` using `paste()`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
hours_studied <- 4
days <- 5
total_hours <- hours_studied * days

print(paste("Total study hours:", total_hours))
```
</details>

---

### Exercise 2: Comparing Two Weeks of Coffee Sales (Basic)
A campus cafe tracks daily cups sold for two 5-day weeks:
* Week 1: `85, 92, 78, 105, 110`
* Week 2: `95, 98, 90, 112, 125`

Write R code to:
1. Store each week in a vector (`week1` and `week2`).
2. Compute the mean daily cups sold for each week (`avg_w1`, `avg_w2`).
3. Compute the increase in average daily sales (`avg_w2 - avg_w1`) and print it.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
week1 <- c(85, 92, 78, 105, 110)
week2 <- c(95, 98, 90, 112, 125)

avg_w1 <- mean(week1)
avg_w2 <- mean(week2)
avg_increase <- avg_w2 - avg_w1

print(paste("Week 1 avg:", avg_w1, "| Week 2 avg:", avg_w2))
print(paste("Average daily increase:", avg_increase, "cups"))
```
</details>

---

### Exercise 3: Checking Reproducibility Across Sessions (Applied)
A colleague sends you a script that computes a summary of monthly website visits, but the script fails in a fresh R session because a variable was defined earlier in their Console and never saved in the script!

Inspect and fix the script below so it runs cleanly from top to bottom in any fresh R session:
1. Define `visits <- c(1200, 1450, 1380, 1620)` and `conversion_rate <- 0.04` at the top of the script.
2. Compute `total_visits <- sum(visits)` and `estimated_orders <- total_visits * conversion_rate`.
3. Print both metrics.

```r
# Fix this incomplete script so it is 100% reproducible:
# total_visits <- sum(visits)
# estimated_orders <- total_visits * conversion_rate
```

<details>
<summary>Click to view Answer</summary>

```r
# All inputs defined explicitly in the script for full reproducibility
visits <- c(1200, 1450, 1380, 1620)
conversion_rate <- 0.04

total_visits <- sum(visits)
estimated_orders <- total_visits * conversion_rate

print(paste("Total visits:", total_visits))
print(paste("Estimated orders:", estimated_orders))
```
</details>

---

### Exercise 4: Portable Mini Profit Report (Challenge)
Write a self-contained, reproducible R script that computes a small online store's weekly performance:
1. Store daily unit sales in `units <- c(14, 19, 12, 22, 28, 35, 30)`.
2. Store `unit_price <- 25`, `unit_cost <- 12`, and `fixed_weekly_overhead <- 480`.
3. Calculate:
   * `total_units` (sum of `units`)
   * `gross_revenue` (`total_units * unit_price`)
   * `total_cost` (`total_units * unit_cost + fixed_weekly_overhead`)
   * `net_profit` (`gross_revenue - total_cost`)
   * `profit_margin_pct` (`(net_profit / gross_revenue) * 100`)
4. Print a clean summary showing gross revenue, net profit, and profit margin percentage using `paste()`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
units <- c(14, 19, 12, 22, 28, 35, 30)
unit_price <- 25
unit_cost <- 12
fixed_weekly_overhead <- 480

total_units <- sum(units)
gross_revenue <- total_units * unit_price
total_cost <- total_units * unit_cost + fixed_weekly_overhead
net_profit <- gross_revenue - total_cost
profit_margin_pct <- (net_profit / gross_revenue) * 100

print(paste(
  "Gross Revenue: $", gross_revenue,
  "| Net Profit: $", net_profit,
  "| Margin (%):", profit_margin_pct
))
```
</details>
