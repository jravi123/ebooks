# Environment Setup: R, RStudio & the Command Line

Before writing data science workflows, you need two things: a reproducible way to organize your files and a properly configured R environment. While general software development often uses plain text editors, Data Science in R thrives inside **RStudio**, the premier Integrated Development Environment (IDE) built specifically for R.

In this chapter, you will learn why programmatic analysis beats point-and-click spreadsheets, how to install **R** and **RStudio Desktop**, how to navigate folders from the **Command Line Interface (CLI)**, and how to run your very first R expressions and statements.

---

## 1. Why Program in Data Science? (Reproducibility)

Spreadsheets like Excel are convenient for quick lookups, but point-and-click edits are hard to audit: if you delete a row, drag a formula, or filter a column, there is no automatic record of what happened.

Programmatic data science treats your **code script as a recipe**:

| Aspect | Point-and-Click Spreadsheet (GUI) | Programmatic R Script (Reproducible) |
| :--- | :--- | :--- |
| **Inputs** | Manual clicks and cell edits mixed with data | Untouched raw data + explicit R script |
| **Auditability** | Unrecorded and hard to verify later | Every step is documented line by line |
| **Repeatability** | Error-prone to repeat next month | Produces identical tables and charts on any machine |
| **Error Detection** | Silent formula or copy-paste mistakes | Code can be inspected, tested, and re-run cleanly |

An analysis is **reproducible** when another person can take your untouched raw dataset and your R scripts, run them on their own computer, and obtain the exact same numbers, tables, and charts.

---

## 2. What Are CRAN and RStudio?

### What is CRAN?
R is distributed via **CRAN** (the Comprehensive R Archive Network), a global network of servers hosting official R releases and over 20,000 community packages. It is maintained by the CRAN Team under the non-profit R Foundation.

### What is RStudio?
**RStudio Desktop** is an IDE developed by **Posit** (formerly RStudio, PBC), a Public Benefit Corporation legally committed to keeping its core open-source tools (including RStudio Desktop) free for students, researchers, and analysts worldwide.

>[!CALLOUT] R vs. RStudio
> Think of **R** as the engine of a car and **RStudio** as the dashboard. The engine performs the actual calculations, while the dashboard gives you the editor, file browser, plot viewer, and console you interact with every day. Always install **R first**, then **RStudio**.

---

## 3. Installation Steps

### Step 1: Install R (The Engine)
You must install R **before** installing RStudio.

1. Go to the CRAN website: <a href="https://cran.r-project.org/" target="_blank">https://cran.r-project.org/</a>
2. Choose the link matching your operating system:
   * **Download R for macOS**
   * **Download R for Windows**
   * **Download R for Linux**
3. Download the latest installer (`.pkg` for Mac, `.exe` for Windows) and run it with default settings.

### Step 2: Install RStudio Desktop (The Dashboard)
Once R is installed, install RStudio:

1. Go to the Posit download page: <a href="https://posit.co/download/rstudio-desktop/" target="_blank">https://posit.co/download/rstudio-desktop/</a>
2. Scroll to **Step 2: Install RStudio Desktop** and download the installer for your OS.
3. Run the installer and follow the prompts.

---

## 4. The RStudio Four-Pane Workspace

When you launch RStudio (from **Applications** on macOS or the **Start menu** on Windows) and open a script (`File -> New File -> R Script`), your screen is organized into four panes:

| Left Side of RStudio | Right Side of RStudio |
| :--- | :--- |
| **1. Source Editor (Top-Left)**: Write, edit, and save reusable `.R` scripts and `.Rmd` notebooks. Run lines with `Cmd/Ctrl + Enter`. | **3. Environment / History (Top-Right)**: Inspect stored variables, datasets, and previously run commands. |
| **2. Console & Terminal (Bottom-Left)**: Console runs live interactive R code; Terminal runs POSIX CLI commands. | **4. Files / Plots / Packages / Help (Bottom-Right)**: Browse folders, view charts, manage packages, and read docs. |

>[!CAUTION] Troubleshooting Setup
>* **R not found:** If RStudio warns that R is missing, close RStudio, install R from CRAN first, and reopen RStudio.
>* **Compile from source prompt:** If asked whether to install packages from source on Windows or macOS, choose **"No"** to use faster pre-compiled binaries.

---

## 5. Basic POSIX CLI Commands (RStudio Terminal)

A **Command Line Interface (CLI)** is a text-based way to navigate folders and run tools. Inside RStudio, click the **Terminal** tab (next to the Console in the bottom-left pane) to try CLI commands.

Every CLI command follows a simple anatomy, such as `$ command -o --options argument1 argument2`:

| Component | Example | Purpose |
| :--- | :--- | :--- |
| `$` | `$` | Terminal prompt (shows the shell is ready; do not type `$` yourself) |
| `command` | `cd`, `ls`, `mkdir` | The program or action you want to run |
| `-o` / `--options` | `-la`, `-r` | Optional flags that modify how the command behaves |
| `argument1`, `argument2` | `week1_lab` | Optional targets or inputs (such as folder or file names) |

### Essential Navigation Commands

| Command | Meaning | Example |
| :--- | :--- | :--- |
| `pwd` | **P**rint **W**orking **D**irectory (where am I?) | `pwd` |
| `ls` | **L**i**s**t files and folders in the current directory | `ls` or `ls -la` |
| `mkdir` | **M**a**k**e a new **dir**ectory (folder) | `mkdir week1_lab` |
| `cd` | **C**hange **d**irectory (`cd ..` moves up one level) | `cd week1_lab` |

>[!CAUTION] The Dangerous `rm -r` Command
> Running `rm -r directory_name` recursively deletes a directory and everything inside it. There is **no Recycle Bin or Trash** in the terminal: deleted files are gone immediately. Double-check `pwd` and the folder name before ever using `rm`.

---

## 6. Your First R Code: Expressions, Statements & Program State

When an R script runs, your computer stores variables in temporary memory (RAM). The snapshot of all variables and their values at any moment is called the program's **state**.

| Type | Example | Returns a Value? | Changes Program State (RAM)? |
| :--- | :--- | :--- | :--- |
| **Expression** | `3 + 4` | Yes (`7`) | No (nothing is saved in RAM) |
| **Statement** | `a <- 3 + 4` | No (updates `a`) | Yes (RAM now stores `a = 7`) |

* **Expressions** evaluate to a value without changing saved variables (e.g., `3 + 4`, `25 * 18`).
* **Statements** change the program's state, most commonly via assignment (`a <- 3 + 4`).
* While `=` also assigns values, the Tidyverse style guide strongly recommends **`<-`** for variable assignment and reserving **`=`** for function arguments.
* You can combine multiple numbers into a vector with `c(...)` and compute totals or averages using `sum()` and `mean()`.

```r
# Expression: computes a value immediately without saving it
450 + 350

# Statements: save values into program state using <-
weekend_revenue <- 450 + 350
daily_sales <- c(120, 150, 180, 140, 210)

print(weekend_revenue)
print(sum(daily_sales))
print(mean(daily_sales))
```

---

## Hands-on Exercises

### Exercise 1: Store Arithmetic (Warmup)
Calculate three basic business metrics for a small shop using R arithmetic operators (`+`, `*`, `/`):
1. Total weekend revenue from Saturday (`$450`) and Sunday (`$350`).
2. Product revenue from selling `25` units at `$18` each.
3. Daily marketing cost for a 5-day campaign costing `$250` in total.

Store each result in a clearly named variable using `<-` and print all three.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
weekend_revenue <- 450 + 350
product_revenue <- 25 * 18
daily_ad_cost <- 250 / 5

print(weekend_revenue) # 800
print(product_revenue) # 450
print(daily_ad_cost)   # 50
```
</details>

---

### Exercise 2: Tracking Program State
Trace how assignment statements update R's memory step-by-step:
1. Assign `cash_on_hand <- 1000`.
2. Add daily sales of `320` to `cash_on_hand` and save the updated value back into `cash_on_hand`.
3. Subtract supply expenses of `145` from `cash_on_hand` and save the updated value back into `cash_on_hand`.
4. Print the final value of `cash_on_hand`.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
cash_on_hand <- 1000
cash_on_hand <- cash_on_hand + 320
cash_on_hand <- cash_on_hand - 145

print(cash_on_hand) # 1175
```
</details>

---

### Exercise 3: Weekly Sales Vector & Average
Combine a 5-day work week of store sales into a single vector using `c()` and compute summary statistics:
1. Create a vector `daily_sales` containing Monday through Friday sales: `120, 150, 180, 140, 210`.
2. Compute `total_sales` using `sum(daily_sales)` and `avg_sales` using `mean(daily_sales)`.
3. Suppose the 5-day ad campaign cost `$250`. Compute `net_revenue` (`total_sales - 250`) and print all three results.

```r
# Write your code below and click Run Code
```

<details>
<summary>Click to view Answer</summary>

```r
daily_sales <- c(120, 150, 180, 140, 210)
total_sales <- sum(daily_sales)
avg_sales <- mean(daily_sales)
net_revenue <- total_sales - 250

print(total_sales) # 800
print(avg_sales)   # 160
print(net_revenue) # 550
```
</details>

---

### Exercise 4: Reproducible Project Folders in the CLI (Challenge)
> **Note:** Practice these shell commands in your **RStudio Terminal** pane (not in the R Console or browser).

Suppose you want to organize a new reproducible R analysis folder on your computer. Write the sequence of POSIX CLI commands to:
1. Print your current working directory so you know where you are starting.
2. Create a new project folder named `store_analysis`.
3. Move into `store_analysis`.
4. Inside `store_analysis`, create two subfolders named `data` and `scripts`.
5. List the contents of `store_analysis` to verify both subfolders were created.

```r-norun
# Write the CLI commands you would run in the RStudio Terminal:

```

<details>
<summary>Click to view Answer</summary>

```r-norun
pwd
mkdir store_analysis
cd store_analysis
mkdir data
mkdir scripts
ls
```
</details>
