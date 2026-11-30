# Interactive Web Apps with Shiny
## Building Dynamic User Interfaces, Reactive Graphs, and Real-World Dashboards in R

```r-setup
library(tidyverse)
products <- read_tsv(
  "https://raw.githubusercontent.com/jravi123/ebooks/main/r-eda/dataset/products.tsv",
  show_col_types = FALSE
)
population <- read_tsv(
  "https://raw.githubusercontent.com/jravi123/ebooks/main/r-eda/dataset/population.tsv",
  show_col_types = FALSE
)
injuries <- read_tsv(
  "https://raw.githubusercontent.com/jravi123/ebooks/main/r-eda/dataset/injuries.tsv.gz",
  show_col_types = FALSE
)
```

---

# What Is Shiny?

- **Shiny** is an R package and framework for creating interactive web applications and dashboards directly from R code.
- It empowers data scientists to create interactive web applications **without requiring knowledge of HTML, CSS, or JavaScript**.
- You can explore real-world, award-winning Shiny dashboards here:
  - [Posit Shiny Contest Winners](https://posit.co/blog/winners-of-the-3rd-annual-shiny-contest/)
- [Mastering Shiny (Hadley Wickham)](https://mastering-shiny.org/)
- [Posit Shiny Cheatsheet (PDF)](https://rstudio.github.io/cheatsheets/shiny.pdf)

> **Note on Running Shiny**: A live Shiny web server (`shinyApp(ui, server)`) runs inside RStudio or on a Shiny server.

If you are viewing this on the Learning Buddy website, you have to download the `.Rmd` file and open that in your RStudio to get it working.

---

# Main Building Blocks of a Shiny App

Every Shiny application consists of **three core structural components** connected by **reactive expressions**:

1. **User Interface (`ui`)**: Controls the layout, appearance, input widgets, and output placeholders of the web page (`fluidPage(...)` or `dashboardPage(...)`).
2. **Server Function (`server`)**: Defines the R instructions (`function(input, output, session) { ... }`) that compute outputs from user inputs.
3. **App Launcher (`shinyApp(ui, server)`)**: Combines the `ui` and `server` objects and starts the web application.
4. **Reactive Expressions**: Special expressions that automatically re-evaluate only when their upstream dependencies change.

---

# A Minimal `app.R` ("Hello, World!")

The simplest way to create a Shiny app is to create a new directory for your project and place a single file named **`app.R`** inside it *(keep the exact name `app.R` so RStudio shows the **Run App** button and hosting services like Posit Connect Cloud recognize it automatically)*:

```r-norun
# Structure of a minimal app.R (run locally in RStudio)
if (FALSE) {
  library(shiny)

  ui <- fluidPage(
    "Hello, world!"
  )

  server <- function(input, output, session) {
  }

  shinyApp(ui, server)
}
```

---

# How to Run Shiny Examples Locally in RStudio

Ensure you have installed `shiny` (and `shinydashboard` for the ER Injuries dashboard) first: `install.packages(c("shiny", "shinydashboard"))` (or run `source("setup.R")` inside the project folder).

The `if (FALSE) { ... }` guard prevents Shiny's blocking web server from hanging **Run All** / **Knit** (or WebR in the browser), so running the whole chunk as-is will not open an app.

## Quick test (directly from the `.Rmd`)

Highlight only the lines _inside_ `if (FALSE) { ... }` (from `library(shiny)` through `shinyApp(ui, server)`) and press **`Cmd + Enter`** (Mac) / **`Ctrl + Enter`** (Windows/Linux). *(Run the setup chunk first if the app uses `products`, `population`, or `injuries`.)*

## Recommended way (standalone `app.R`)

Open or copy the project's **`app.R`** (along with its `data/` folder) in RStudio and click **Run App**. *(Because `app.R` checks `if (!exists("injuries"))`, it loads the datasets automatically from `data/` when launched in a fresh session.)*

---

# What `app.R` Does (Four Steps)

Looking closely at the `app.R` file on the previous slide, it performs four things:

1. **Calls `library(shiny)`** to load the Shiny package.
2. **Defines the user interface (`ui`)**: in this case, an HTML page (`fluidPage()`) displaying the words `"Hello, world!"`.
3. **Specifies the behavior of our app by defining a `server` function**: currently empty, so our app doesn't compute anything yet, though we will fill it in shortly.
4. **Executes `shinyApp(ui, server)`** to construct and start the Shiny application from the UI and server definitions.

---

# Ways to Run a Shiny App in RStudio

There are several convenient ways to launch `app.R` in RStudio:

1. Click the **Run App** button in the top-right toolbar of the RStudio document editor.
2. Use the keyboard shortcut **`Cmd/Ctrl + Shift + Enter`** while viewing `app.R`.
3. Run `shiny::runApp("path/to/app_folder")` from the R console.

Before closing a running app, always check the RStudio console. While a Shiny app is active, the R session is busy listening for browser events (`Listening on http://127.0.0.1:...`) until you click the red **Stop** button or press `Esc`.

---

# Imperative vs. Declarative Programming

Understanding Shiny requires shifting from **imperative** to **declarative** thinking:

- **Imperative programming**: You issue a specific command and it is carried out *immediately* (e.g., running a standard R script from top to bottom).
- **Declarative programming**: You express high-level goals or constraints and rely on something else (Shiny's reactive engine) to decide *how* and *when* to translate that into action.

| Imperative | Declarative |
| :--- | :--- |
| *"Make me a sandwich."* | *"Ensure there is a sandwich in the refrigerator whenever I look inside."* |
| Assertive, immediate execution | Passive-aggressive, lazy/on-demand execution |

---

# Reactivity in Shiny

How does declarative programming work in Shiny? Through **reactivity**:

- In Shiny, you express the logic of your server using **reactive programming**.
- Normally, reading a variable in R is a simple lookup of its current value.
- In reactive programming, reading a reactive input (`input$name`) or reactive expression (`dataset()`) automatically registers a **dependency**: whenever that input changes in the browser, Shiny knows which outputs depend on it and automatically recomputes them!

---

# Common UI Input Widgets

Shiny provides rich input widgets for every data type. Every input widget takes `inputId` as its first argument and `label` as its second argument:

| Function | Widget Created | Value Returned (`input$id`) |
| :--- | :--- | :--- |
| `textInput("id", "Label")` | Single-line text box | Character string |
| `numericInput("id", "Label", value = 10)` | Number spinner box | Numeric value |
| `sliderInput("id", "Label", min, max, value)` | Draggable slider / range slider | Numeric value (or length-2 vector) |
| `selectInput("id", "Label", choices = ...)` | Dropdown menu | Selected item value |
| `radioButtons("id", "Label", choices = ...)` | Radio button group (pick one) | Selected item value |
| `checkboxGroupInput("id", "Label", choices = ...)` | Checkbox group (pick many) | Character vector of selected values |
| `actionButton("id", "Label")` | Clickable button | Integer click counter |

---

# Matching UI Outputs with Server Render Functions

Every `*Output()` placeholder in `ui` must be paired with a corresponding `render*()` function in `server`:

| UI Output Function (`ui`) | Server Render Function (`server`) | What It Displays |
| :--- | :--- | :--- |
| `textOutput("id")` | `renderText({ ... })` | Plain text string |
| `verbatimTextOutput("id")` | `renderPrint({ ... })` | Console output (e.g., `summary(mdl)`) |
| `tableOutput("id")` | `renderTable({ ... })` | Static HTML table |
| `dataTableOutput("id")` | `renderDataTable({ ... })` | Interactive sortable/searchable table |
| `plotOutput("id")` | `renderPlot({ ... })` | Any base R or `ggplot2` graphic |
| `valueBoxOutput("id")` *(shinydashboard)* | `renderValueBox({ ... })` | Styled KPI metric card with icon |

---

# Working with a Reactive Program

Let's look at a reactive greeting app where typing a name into a `textInput` immediately updates a `textOutput`:

```r-norun
if (FALSE) {
  library(shiny)

  ui <- fluidPage(
    textInput("name", "What's your name?"),
    textOutput("greeting")
  )

  server <- function(input, output, session) {
    output$greeting <- renderText({
      paste0("Hello ", input$name, "!")
    })
  }

  shinyApp(ui, server)
}

# Simulating the reactive logic in R:
input <- list(name = "Data Scientist")
paste0("Hello ", input$name, "!")
```

---

# How `renderText()` Works

In the greeting app:

```r-norun
output$greeting <- renderText({
  paste0("Hello ", input$name, "!")
})
```

- We do **not** assign a static string to `output$greeting` once.
- Instead, we wrap the code block inside `renderText({ ... })`, which gives Shiny a **recipe** for how to compute `greeting`.
- Every time the user types a new character into the `"name"` text box, `input$name` changes, and Shiny automatically re-runs the recipe inside `renderText()` and updates the browser!

---

# Lazy Evaluation in Shiny

Shiny apps are **lazy** by design:

- An app will never do more work than it strictly needs to in order to update the currently visible outputs.
- What happens if you misspell an output name in `server` (e.g., `output$greting <- renderText(...)` instead of `output$greeting`)?
  - Shiny will **not** throw an error!
  - Because no UI element asks for `"greting"`, the `renderText()` block is simply **never executed**, and the greeting stays blank.
- **Debugging Tip**: If a Shiny output stays blank without an error, always check that every `output$id` in `server` matches the exact `Output("id")` string in `ui`!

---

# Reactive Expressions (`reactive({})`)

What if multiple outputs (e.g., KPI cards, a plot, and summary tables) depend on the **same filtered dataset** or expensive computation?

- Without a reactive expression, putting the filter inside every `render*()` block (even via a regular R helper function) forces Shiny to re-filter the entire dataset **separately for each output** every time an input changes.
- Wrapping shared computations inside **`reactive({ ... })`** solves this:
  - **Computes once & caches:** Evaluates a single time when its upstream inputs change, then reuses the cached result across all downstream outputs.
  - **Stays consistent:** Every output reads from the exact same cached result (and the filtering logic lives in one place).
  - **Called like a function:** Retrieve its cached value with parentheses (e.g., `selected()` or `df_summary()`).

---

# The Reactive Graph

Shiny tracks dependencies using a directed **Reactive Graph** with three node types:

1. **Reactive Source (`input$x`)**: User inputs coming from the browser UI. Has outgoing arrows (dependents).
2. **Reactive Conductor (`reactive({})`)**: Intermediate cached computation. Has both incoming arrows (dependencies) and outgoing arrows (dependents).
3. **Reactive Endpoint (`output$y`)**: Displayed KPI cards, tables, plots, or text in the browser. Has incoming arrows (dependencies).

<img src="https://raw.githubusercontent.com/jravi123/ebooks/main/r-eda/images/lecture22_graph_simple.png" alt="Simple Reactive Graph" width="650" style="max-width: 100%; height: auto;" />

---

# Structuring Page Layouts

Shiny arranges elements on a **12-column grid** inside rows (`fluidRow()`). Every row's column widths add up to **12** (for example, `4 + 4 + 4 = 12` or one full-width `12`).

- **Basic Shiny (`fluidPage`)**: Use `sidebarLayout(sidebarPanel(...), mainPanel(...))` (defaults to `4 + 8 = 12` grid columns), or build custom rows with `fluidRow(column(width, ...))`.
- **Dashboard layout (`shinydashboard`)**: Used in our ER Injuries app, `dashboardPage()` organizes the page into three parts, with 12-column `fluidRow()` sections inside the body:

```text
+-------------------------------------------------------------------+
| dashboardHeader(title = "ER Injuries Explorer", titleWidth = 260) |
+------------------+------------------------------------------------+
|                  | dashboardBody() (fills remaining width):       |
| dashboardSidebar |  fluidRow: [ box (width = 12)                ] |
|  (width = 260px) |  fluidRow: [ KPI (4) ] [ KPI (4) ] [ KPI (4) ] |
|  inputs/filters  |  fluidRow: [ box: plotOutput (width = 12)    ] |
|                  |  fluidRow: [ box (4) ] [ box (4) ] [ box (4) ] |
+------------------+------------------------------------------------+
```

*(Note: `dashboardSidebar(width = 260)` and `dashboardHeader(titleWidth = 260)` are in **pixels** so they line up cleanly, while `dashboardBody()` fills the remaining space and uses the **1 to 12 column grid** for `box()` and `valueBoxOutput()`.)*

---

# Project Template & Working Directory (`shiny-project-er-injuries`)

You can download the complete example Shiny project from GitHub or explore the live deployed app:

- **GitHub Project:** [shiny-project-er-injuries](https://github.com/jravi123/ebooks/tree/main/r-eda/shiny-project-er-injuries)
- **Live Demo (Posit Connect Cloud):** [ER Injuries Explorer](https://connect.posit.cloud/jravi123/content/01a204fc-7f04-0149-2390-5e7ab630b838)

```text
shiny-project-er-injuries/
├── app.R          # Complete Shiny + shinydashboard UI & Server application
├── setup.R        # One-step script: installs missing packages & updates renv.lock
├── renv.lock      # Locked R version & CRAN dependencies for Posit Connect Cloud
├── README.md      # Local setup & Posit Connect Cloud deployment guide
└── data/
    ├── injuries.tsv.gz
    ├── population.tsv
    └── products.tsv
```

When running locally in RStudio, make sure your working directory points to the `shiny-project-er-injuries/` folder (containing `app.R` and `data/`), run `source("setup.R")` once to install any missing packages (`shiny`, `shinydashboard`, `tidyverse`), and click **Run App**.

---

# Case Study: Exploring US Emergency Room Injuries (NEISS)

Let's walk through the complete **ER Injuries Explorer** dashboard (`shiny-project-er-injuries/app.R`), inspired by Chapter 4 of Hadley Wickham's *Mastering Shiny* and built with `shiny`, `shinydashboard`, and `tidyverse`.

The data comes from the **National Electronic Injury Surveillance System (NEISS)**, collected by the US Consumer Product Safety Commission (CPSC). It contains three linked tables in `data/`:

1. **`products.tsv`**: Product codes (`prod_code`) and titles (`title`, e.g., `"toilets"`, `"skateboards"`).
2. **`population.tsv`**: Total US population by `age` ($0$ to $85$) and `sex` (`"male"`, `"female"`) in 2017.
3. **`injuries.tsv.gz`**: Over $250,000$ emergency room visits in 2017, including `trmt_date`, `age`, `sex`, `prod_code`, `weight` (statistical survey weight estimating total national injuries), `narrative`, `diag` (diagnosis), `body_part`, and `location`.

---

# Inspecting the NEISS Datasets (`products`, `population`, `injuries`)

Let's inspect the three datasets loaded from our repository:

```r
cat("Products rows:", nrow(products), "\n")
products |> head(4)

cat("\nPopulation rows:", nrow(population), "\n")
population |> head(4)

cat("\nInjuries rows:", nrow(injuries), "\n")
injuries |> select(trmt_date, age, sex, prod_code, body_part, diag, location, weight) |> head(4)
```

> **Why do the first rows share the same `weight` (`77.6641`)?** `weight` is **not** patient body weight. Because NEISS samples roughly 100 U.S. hospitals grouped by hospital size/type, `weight` is a **survey weight** showing how many nationwide ER visits each sampled case represents (every visit from the same hospital stratum shares the same weight). Summing `weight` gives estimated U.S. totals, while counting rows gives raw sampled hospital cases.

---

# Step 1 of `app.R`: Data Loading, Choices & Helper Function

Before defining `ui` and `server`, `app.R` loads the three datasets once at startup, prepares dropdown/slider values, and defines a reusable `top_summary()` helper:

```r-norun
# Load datasets once when the app starts
if (!exists("injuries")) {
  injuries <- read_tsv("data/injuries.tsv.gz", show_col_types = FALSE)
  products <- read_tsv("data/products.tsv", show_col_types = FALSE)
  population <- read_tsv("data/population.tsv", show_col_types = FALSE)
}

# Named vector for dropdown: Title-Case display label -> numeric product code
prod_codes <- setNames(products$prod_code, str_to_title(products$title))
max_age <- max(injuries$age, na.rm = TRUE)

# Helper function: summarize the top 5 categories weighted by a survey-weight column
# Uses embracing `{{ col }}` and `{{ wt_col }}` so it works with any dataset and column names
top_summary <- function(df, col, wt_col, label) {
  df |>
    count({{ col }}, wt = {{ wt_col }}, sort = TRUE) |>
    slice_head(n = 5) |>
    mutate(n = format(round(n), big.mark = ",")) |>
    setNames(c(label, "Est. Injuries"))
}
```

- Using `setNames(products$prod_code, str_to_title(products$title))`, the dropdown shows `"Toilets"` while `input$code` returns `649`.
- Embracing both `{{ col }}` and `{{ wt_col }}` lets us pass unquoted column names (`diag`, `weight`) so `top_summary()` works on any dataset without hardcoding column names (pass `NULL` for `wt_col` for unweighted row counts).

---

# Step 2a of `app.R`: Dashboard UI (Header & Sidebar Filters)

Our `ui` uses `shinydashboard::dashboardPage()` with a top `dashboardHeader()` and a left `dashboardSidebar()` holding **five interactive filters**:

```r-norun
if (FALSE) {
  ui <- dashboardPage(
    skin = "blue",

    dashboardHeader(title = "ER Injuries Explorer", titleWidth = 260),

    dashboardSidebar(
      width = 260,
      div(
        style = "padding: 15px 15px 5px 15px; font-weight: 600; color: #b8c7ce;",
        icon("sliders-h"), " Dashboard Filters"
      ),
      selectInput("code", "Product", choices = prod_codes),
      radioButtons(
        "y", "Y-Axis Metric",
        choices = c("Rate per 10,000" = "rate", "Estimated Count" = "count")
      ),
      sliderInput("age_range", "Age Range", min = 0, max = max_age, value = c(0, max_age)),
      checkboxGroupInput(
        "sex_filter", "Sex",
        choices = c("Female" = "female", "Male" = "male"),
        selected = c("female", "male"),
        inline = TRUE
      ),
      numericInput("num_cases", "Sample Narratives to Show", value = 10, min = 5, max = 25, step = 5),
      hr(style = "border-color: #3c4b57; margin: 12px 15px;"),
      helpText(
        "Source: NEISS 2017 ER Injury Data. Weighted estimates represent U.S. totals.",
        style = "padding: 0 15px; color: #b8c7ce;"
      )
    ),
    dashboardBody(...) # Shown on the next slide
  )
}
```

---

# Step 2b of `app.R`: Dashboard UI (Main Body)

Inside `dashboardBody()`, five `fluidRow()` rows organize all outputs using Bootstrap's 12-column grid:

```r-norun
if (FALSE) {
  dashboardBody(
    # Row 1: Dynamic header showing the selected product (width = 12)
    fluidRow(
      box(
        width = 12, status = "primary",
        h3(textOutput("product_title"), style = "margin-top: 0; font-weight: 600;"),
        p("National Electronic Injury Surveillance System (NEISS) · 2017 Emergency Room Visits",
          style = "margin-bottom: 0; color: #666;")
      )
    ),
    # Row 2: Three KPI summary cards (4 + 4 + 4 = 12)
    fluidRow(
      valueBoxOutput("total_est", width = 4),
      valueBoxOutput("raw_cases", width = 4),
      valueBoxOutput("median_age", width = 4)
    ),
    # Row 3: Age and sex injury trend chart (width = 12)
    fluidRow(
      box(title = "Injury Trend by Age and Sex", status = "primary",
          solidHeader = TRUE, width = 12, plotOutput("age_sex", height = 320))
    ),
    # Row 4: Three top-5 summary tables side by side (4 + 4 + 4 = 12)
    fluidRow(
      box(title = "Top Diagnoses",  status = "primary", solidHeader = TRUE, width = 4, tableOutput("diag")),
      box(title = "Top Body Parts", status = "primary", solidHeader = TRUE, width = 4, tableOutput("body_part")),
      box(title = "Top Locations",  status = "primary", solidHeader = TRUE, width = 4, tableOutput("location"))
    ),
    # Row 5: Sample ER visit narratives table (width = 12)
    fluidRow(
      box(title = "Sample ER Case Narratives", status = "info",
          solidHeader = TRUE, width = 12, tableOutput("cases_table"))
    )
  )
}
```

---

# Step 3 of `app.R`: Reactive Conductors in `server`

Inside `server`, two **reactive conductors** (`selected` and `df_summary`) filter and aggregate the data once and share cached results across all eight outputs:

```r-norun
if (FALSE) {
  # REACTIVE EXPRESSION #1: selected()
  # Filters injuries ONCE when Product, Age Range, or Sex changes and caches the result
  selected <- reactive({
    injuries |>
      filter(
        prod_code == input$code,
        age >= input$age_range[1],
        age <= input$age_range[2],
        sex %in% input$sex_filter
      )
  })

  # REACTIVE EXPRESSION #2: df_summary()
  # Aggregates & joins population ONCE per filter change (toggling input$y reuses this cache!)
  df_summary <- reactive({
    selected() |>
      count(age, sex, wt = weight) |>
      left_join(population, by = c("age", "sex")) |>
      mutate(rate = n / population * 1e4)
  })
}
```

Notice how `selected()` reacts to **three** inputs (`input$code`, `input$age_range`, `input$sex_filter`). Whenever any of those changes, `selected()` updates once and automatically invalidates the KPI boxes, the three top-5 tables, the narratives table, and `df_summary()`!

---

# Step 4 of `app.R`: Product Header & KPI Value Boxes

Using `selected()`, the top of `server` updates the selected product heading and three `shinydashboard` KPI cards (`renderValueBox()`):

```r-norun
if (FALSE) {
  # Right-pane header title matching the selected product code
  output$product_title <- renderText({
    req(input$code) # shiny::req() ("require"): silently pause if NULL/empty instead of showing an error
    # match() finds the position of input$code in prod_codes to reverse-look up its Title-Case name
    names(prod_codes)[match(input$code, prod_codes)]
  })

  # KPI cards
  output$total_est <- renderValueBox({
    est <- round(sum(selected()$weight, na.rm = TRUE))
    valueBox(format(est, big.mark = ","), "Estimated U.S. Injuries",
             icon = icon("hospital"), color = "light-blue")
  })

  output$raw_cases <- renderValueBox({
    valueBox(format(nrow(selected()), big.mark = ","), "Sampled Hospital Cases",
             icon = icon("notes-medical"), color = "teal")
  })

  output$median_age <- renderValueBox({
    med <- if (nrow(selected()) > 0) round(median(selected()$age, na.rm = TRUE), 1) else NA
    valueBox(if (is.na(med)) "—" else paste(med, "yrs"), "Median Patient Age",
             icon = icon("user"), color = "purple")
  })
}
```

- **`req(input$code)`** (*"require"*, `shiny::req()`): silently pauses execution if an input is `NULL`, `""`, or `NA` (e.g., on startup or when cleared) instead of flashing an R error. *(By contrast, `validate(need(...))` pauses and displays a friendly message.)*
- **`match(input$code, prod_codes)`**: returns the index of `input$code` inside `prod_codes`, letting `names(prod_codes)[...]` reverse-look up the human-readable product title (e.g., `"649"` -> `"Toilets"`). Equivalent tidyverse pipeline: `products |> filter(prod_code == input$code) |> pull(title) |> str_to_title()`.
- Checking `nrow(selected()) > 0` safely displays `"—"` if the user unchecks both sexes or chooses an empty age range.

---

# Step 5 of `app.R`: Top-5 Summary Tables (`diag`, `body_part`, `location`)

In `server`, all three summary tables reuse our `top_summary()` helper with `striped = TRUE, width = "100%"`:

```r-norun
if (FALSE) {
  output$diag      <- renderTable(top_summary(selected(), diag, weight, "Diagnosis"), striped = TRUE, width = "100%")
  output$body_part <- renderTable(top_summary(selected(), body_part, weight, "Body Part"), striped = TRUE, width = "100%")
  output$location  <- renderTable(top_summary(selected(), location, weight, "Location"), striped = TRUE, width = "100%")
}

# Simulating input$code = 649 ("Toilets"), all ages, both sexes (after defining top_summary in Step 1):
selected_df <- injuries |> filter(prod_code == 649)

top_summary(selected_df, diag, weight, "Diagnosis")
top_summary(selected_df, body_part, weight, "Body Part")
top_summary(selected_df, location, weight, "Location")
```

---

# Running the `df_summary()` Reactive Pipeline

Outside of Shiny, we can test the exact `df_summary()` pipeline from `app.R` using plain data frames before wrapping it in `reactive({ ... })`. It joins the weighted injury count `n` with `population` to compute the injury rate per $10,000$ people (`rate = n / population * 1e4`):

```r-norun
# Simulate selected() and df_summary() for prod_code == 649 ("Toilets")
selected_df <- injuries |> filter(prod_code == 649)

df_summary <- selected_df |>
  count(age, sex, wt = weight) |>
  left_join(population, by = c("age", "sex")) |>
  mutate(rate = n / population * 1e4)

df_summary |> head(10)
```

---

# Why Compare Injury Rate vs. Raw Count?

Why does `app.R` include `radioButtons("y", "Y-Axis Metric", choices = c("Rate per 10,000" = "rate", "Estimated Count" = "count"))` in the sidebar?

- There are far fewer 80-year-olds in the total US population than 20-year-olds.
- Looking only at the **estimated count (`n`)** might hide how dangerous a product is for older adults.
- Looking at the **injury rate per 10,000 people (`rate`)** normalizes by age-and-sex population size!

Let's look at how `output$age_sex` switches smoothly between both metrics in `app.R`.

---

# Step 6 of `app.R`: Rendering `output$age_sex` (Rate vs. Count)

Instead of duplicating the `ggplot()` code in an `if`/`else` block, `app.R` computes `y_val` and `y_label` dynamically and uses `validate(need(...))` to show a friendly message when no rows match:

```r-norun
if (FALSE) {
  output$age_sex <- renderPlot({
    validate(need(nrow(selected()) > 0, "No matching injuries for the selected filters."))
    is_rate <- input$y == "rate"
    y_label <- if (is_rate) "Injuries per 10,000 People" else "Estimated Number of Injuries"

    df_summary() |>
      mutate(y_val = if (is_rate) rate else n) |>
      filter(!is.na(y_val)) |>
      ggplot(aes(age, y_val, colour = str_to_title(sex))) +
      geom_line(linewidth = 1) +
      scale_colour_manual(values = c("Female" = "#e05a47", "Male" = "#2b6cb0")) +
      labs(x = "Patient Age (years)", y = y_label, colour = "Sex") +
      theme_minimal(base_size = 13) +
      theme(legend.position = "top")
  }, res = 96)
}
```

---

# Visualizing `output$age_sex`: Count vs. Rate (`prod_code == 649`)

Let's compare the two Y-axis options for `"Toilets"` (`prod_code == 649`) using the exact plotting pipeline from `app.R`:

```r-norun
df_summary <- injuries |>
  filter(prod_code == 649) |>
  count(age, sex, wt = weight) |>
  left_join(population, by = c("age", "sex")) |>
  mutate(rate = n / population * 1e4)

# 1. Estimated Count (input$y == "count")
df_summary |>
  filter(!is.na(n)) |>
  ggplot(aes(age, n, colour = str_to_title(sex))) +
  geom_line(linewidth = 1) +
  scale_colour_manual(values = c("Female" = "#e05a47", "Male" = "#2b6cb0")) +
  labs(title = "Toilets: Estimated Number of Injuries", x = "Patient Age (years)",
       y = "Estimated Number of Injuries", colour = "Sex") +
  theme_minimal(base_size = 13) + theme(legend.position = "top")

# 2. Rate per 10,000 (input$y == "rate")
df_summary |>
  filter(!is.na(rate)) |>
  ggplot(aes(age, rate, colour = str_to_title(sex))) +
  geom_line(linewidth = 1) +
  scale_colour_manual(values = c("Female" = "#e05a47", "Male" = "#2b6cb0")) +
  labs(title = "Toilets: Injuries per 10,000 People", x = "Patient Age (years)",
       y = "Injuries per 10,000 People", colour = "Sex") +
  theme_minimal(base_size = 13) + theme(legend.position = "top")
```

Notice the dramatic spike in injury rate per $10,000$ people after age 65!

---

# Step 7 of `app.R`: Sample ER Case Narratives (`cases_table`)

At the bottom of `dashboardBody()`, `output$cases_table` displays a clean table of ER visit notes whose row count is controlled by the sidebar's `numericInput("num_cases", ...)`:

```r-norun
if (FALSE) {
  output$cases_table <- renderTable({
    validate(need(nrow(selected()) > 0, "No matching cases for the selected filters."))
    req(input$num_cases) # Silently pause if the numeric box is temporarily cleared (NA)
    n_rows <- max(1, min(25, as.integer(input$num_cases)))
    selected() |>
      slice_head(n = n_rows) |>
      transmute(
        Date = as.character(trmt_date),
        Age = as.integer(age),
        Sex = str_to_title(sex),
        Diagnosis = diag,
        Narrative = narrative
      )
  }, striped = TRUE, width = "100%")
}

# Simulate showing the first 3 narratives for product 649 ("Toilets"):
injuries |>
  filter(prod_code == 649) |>
  slice_head(n = 3) |>
  transmute(
    Date = as.character(trmt_date),
    Age = as.integer(age),
    Sex = str_to_title(sex),
    Diagnosis = diag,
    Narrative = narrative
  )
```

- **Server-side clamping:** Even though `numericInput()` sets `min = 5, max = 25` for the spinner arrows, users can still manually type out-of-range values (like `0` or `9999`), so `max(1, min(25, as.integer(input$num_cases)))` safely bounds the row count between `1` and `25`.
- **Preview & formatting:** `slice_head(n = n_rows)` shows the first `n_rows` matching cases (deterministic preview rather than random sampling), and `transmute()` keeps only the five formatted display columns.

---

# Deploying Your Shiny Project to Posit Connect Cloud

The `shiny-project-er-injuries` folder is also a ready-to-use deployment template (see [`README.md`](https://github.com/jravi123/ebooks/blob/main/r-eda/shiny-project-er-injuries/README.md) for full steps):

1. **Copy the template** (`app.R`, `setup.R`, `renv.lock`, and `data/`) into your own public GitHub repository and customize `app.R` and `data/` for your dataset. *(Never put `install.packages()` inside `app.R`.)*
2. **If you add new packages**, run `source("setup.R")` inside the app folder. It installs any missing packages locally and updates `renv.lock` right next to `app.R`.
3. **Commit and push** (`app.R`, `data/`, `renv.lock`, `setup.R`) to GitHub.
4. On **[Posit Connect Cloud](https://connect.posit.cloud/)**, click **Publish** → choose **Shiny** → select your GitHub repo and `app.R` → click **Publish** to get a live public URL!
