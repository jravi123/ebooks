# Interactive Dashboards & Reactive Programming with Shiny

> [!IMPORTANT]
> **R Shiny applications cannot be executed directly inside the built-in browser-based R environment of this workbook.** Because Shiny requires a continuous background R session and active network socket communication to process reactive inputs, **all Shiny code must be run locally in RStudio**.

## Why Learn Shiny in Exploratory Data Analysis?

In professional data science, your final step is communicating results to stakeholders. These stakeholders (such as business executives, medical administrators, or policy-makers) are rarely programmers.
* If you send them a static chart showing flight delays for three specific airports, they will inevitably ask: *"What about the other fifty airports?"*
* If you tell them to write R code to filter the raw dataset themselves, they cannot do it.

To bridge this gap, you need **Shiny**. Shiny is an R package that allows you to build interactive web applications and dashboards directly in R, with no HTML, CSS, or JavaScript required.

With Shiny, you can create slide bars, drop-down menus, and reactive plots that allow users to explore datasets dynamically. Rather than delivering a single static answer, you deliver an **exploratory dashboard** that empowers stakeholders to find their own answers.

---

## Part 1: The Core Architecture of a Shiny App

Every Shiny application is structured as a single `app.R` file consisting of three primary components:

| Component | Purpose | Example Constructor |
| :--- | :--- | :--- |
| **UI (User Interface)** | Defines the webpage layout, styles, and input/output widgets humans interact with | `fluidPage(...)` |
| **Server Function** | Contains the R code and reactive logic that filters data, builds plots, and computes summaries | `function(input, output, session) { ... }` |
| **`shinyApp()`** | Combines the UI and Server into a running interactive web application | `shinyApp(ui = ui, server = server)` |

### The "Hello World" App Structure
The simplest possible Shiny application is shown below:

```r-norun
library(shiny)

# 1. Define the User Interface
ui <- fluidPage(
  titlePanel("Hello World Dashboard"),
  textInput(inputId = "name_input", label = "What is your name?"),
  textOutput(outputId = "greeting_output")
)

# 2. Define the Server Logic
server <- function(input, output, session) {
  # Connect input to output using a reactive rendering function
  output$greeting_output <- renderText({
    paste0("Hello, ", input$name_input, "!")
  })
}

# 3. Combine and Launch
shinyApp(ui = ui, server = server)
```

---

## Part 2: Declarative vs. Imperative Programming

To master Shiny, you must understand a fundamental shift in programming paradigms:

| Paradigm | Execution Behavior | Typical Context |
| :--- | :--- | :--- |
| **Imperative** | You issue explicit, step-by-step commands carried out immediately from top to bottom | Standard R data analysis scripts |
| **Declarative** | You define reactive relationships and dependency rules; the framework decides when to re-run | Shiny server logic (`render*()`, `reactive()`) |

In standard R scripts (imperative), you write:

```r
# Executed once, immediately
x <- 5
y <- x + 10
print(y) # Output: 15
```

If `x` changes later, `y` does not update unless you run the line again.

In Shiny (declarative), you establish a **reactive relationship**:

```r-norun
# Establishing a dependency rule
output$greeting_output <- renderText({
  paste0("Hello, ", input$name_input, "!")
})
```
This line does not execute once and stop. Instead, it remains active, listening for changes to `input$name_input`. When the input changes, Shiny automatically triggers a re-evaluation of the render block.

---

## Part 3: Reactive Programming & Caching Conductors

Reactivity relies on a directed acyclic graph (the **reactive graph**) connecting sources through conductors to endpoints:

| Graph Node | Role in Reactivity | Examples |
| :--- | :--- | :--- |
| **1. Reactive Source** | User-controlled inputs that trigger downstream updates when changed | `input$x`, `input$slider`, `input$selected_diag` |
| **2. Reactive Conductor** | Cached intermediate computation shared by multiple outputs (called like a function) | `filtered_data <- reactive({ ... })` then `filtered_data()` |
| **3. Reactive Endpoint** | Output observer that renders results back into the webpage UI | `output$plot <- renderPlot({ ... })`, `renderTable({ ... })` |

1. **Reactive Sources**: User-generated inputs (such as text boxes or sliders).
2. **Reactive Conductors**: Intermediate computations defined via **`reactive({ ... })`**.
3. **Reactive Endpoints**: Rendering blocks that display output on the webpage (such as `renderPlot` or `renderTable`).

### The Power of `reactive()` Caching
Imagine you have a dashboard filtering a large dataset of $1,000,000$ rows. If you need to show both a scatter plot and a summary table of this filtered data, you might write:

```r-norun
# Bad practice: Filtering the same large dataset twice!
server <- function(input, output) {
  output$plot <- renderPlot({
    filtered <- big_data |> filter(category == input$cat)
    ggplot(filtered, aes(x, y)) + geom_point()
  })
  
  output$table <- renderTable({
    filtered <- big_data |> filter(category == input$cat)
    filtered |> summarize(mean_val = mean(value))
  })
}
```

This code is highly inefficient. Every time the user changes `input$cat`, the server performs the expensive filter operation twice!

To solve this, use a **reactive expression** as a caching conductor:

```r-norun
# Best practice: Filter once, cache results, and share across endpoints!
server <- function(input, output) {
  
  # Define reactive expression (note: no output$ prefix)
  filtered_data <- reactive({
    big_data |> filter(category == input$cat)
  })
  
  output$plot <- renderPlot({
    # Call the reactive conductor as a function!
    ggplot(filtered_data(), aes(x, y)) + geom_point()
  })
  
  output$table <- renderTable({
    # Reuses cached results without re-filtering!
    filtered_data() |> summarize(mean_val = mean(value))
  })
}
```

*Crucial rule*: Reactive conductors are evaluated lazily. They only execute when called by an active endpoint, and they **cache their results**. If `input$cat` has not changed, calling `filtered_data()` reuses the cached value instantly!

---

## Part 4: Designing High-Fidelity UI Layouts

Shiny provides layout templates to structure dashboards cleanly. The most common is the **`sidebarLayout`**, which splits the page into a side panel for inputs and a main panel for outputs:

```r-norun
ui <- fluidPage(
  titlePanel("Interactive Explorer"),
  sidebarLayout(
    sidebarPanel(
      # Input Widgets go here
    ),
    mainPanel(
      # Output Placeholders go here
    )
  )
)
```

### Essential Input Widgets
* **`textInput(id, label)`**: Text input box.
* **`numericInput(id, label, value)`**: Numeric selector.
* **`sliderInput(id, label, min, max, value)`**: Slide bar.
* **`selectInput(id, label, choices)`**: Dropdown selection menu.
* **`radioButtons(id, label, choices)`**: Multiple choice radio list.
* **`checkboxInput(id, label)`**: Binary true/false checkbox.

### Essential Output & Render Pairings

Every UI `*Output(id)` placeholder must match a corresponding server `render*(...)` function:

| UI Output Placeholder | Server Render Function | Rendered Output Type |
| :--- | :--- | :--- |
| **`textOutput(id)`** | `renderText({ ... })` | Inline paragraph or status text |
| **`verbatimTextOutput(id)`** | `renderPrint({ ... })` | Monospaced console summaries (e.g., `summary()`) |
| **`plotOutput(id)`** | `renderPlot({ ... })` | Static or `ggplot2` visualizations |
| **`tableOutput(id)`** | `renderTable({ ... })` | Clean formatted HTML data tables |
| **`DT::DTOutput(id)`** | `DT::renderDT({ ... })` | Interactive, searchable, sortable tables |

### Guarding Inputs with `req()` & Multi-Column Grid Layouts
In production Shiny apps, wrap input checks in **`req(input$...)`** inside `reactive()` or `render*()` blocks so Shiny silently pauses until the input has a valid non-empty value rather than throwing transient red error messages. For richer multi-column dashboards, arrange panels using **`fluidRow()`** and **`column(width, ...)`** (each row totals 12 Bootstrap grid columns), or upgrade to `shinydashboard::dashboardPage()`:

```r-norun
ui <- fluidPage(
  titlePanel("Multi-Column Grid Layout"),
  fluidRow(
    column(4, selectInput("cut", "Diamond Cut:", choices = levels(diamonds$cut))),
    column(4, sliderInput("carat", "Max Carat:", min = 0.5, max = 5, value = 2)),
    column(4, numericInput("top_n", "Rows to Show:", value = 5, min = 1, max = 20))
  ),
  fluidRow(
    column(7, plotOutput("price_plot")),
    column(5, tableOutput("top_gems"))
  )
)
```

---

## Part 5: Practical Case Study: ER Injuries Dashboard

Let's design a complete, production-ready Shiny dashboard to analyze Emergency Room injuries using the National Electronic Injury Surveillance System (NEISS) data. 

The dashboard allows administrators to select an injury category and filters records to plot top injury locations and display summary metrics:

```r-norun
library(shiny)
library(tidyverse)

# Sample injuries dataset
injury_data <- tibble(
  age = sample(1:90, 500, replace = TRUE),
  sex = sample(c("Male", "Female"), 500, replace = TRUE),
  body_part = sample(c("Head", "Arm", "Leg", "Hand", "Foot"), 500, replace = TRUE),
  diagnosis = sample(c("Fracture", "Cut", "Sprain", "Burn", "Bruise"), 500, replace = TRUE)
)

# 1. Define UI Layout
ui <- fluidPage(
  titlePanel("ER Injury Diagnosis Dashboard"),
  
  sidebarLayout(
    sidebarPanel(
      selectInput(
        inputId = "selected_diag",
        label = "Choose Injury Diagnosis:",
        choices = unique(injury_data$diagnosis)
      ),
      sliderInput(
        inputId = "age_limit",
        label = "Maximum Patient Age:",
        min = 5, max = 90, value = 50
      )
    ),
    
    mainPanel(
      # Render plots and summary statistics side by side
      plotOutput(outputId = "part_plot"),
      verbatimTextOutput(outputId = "summary_stats")
    )
  )
)

# 2. Define Server Logic with Reactive Caching
server <- function(input, output, session) {
  
  # Filter data once and cache the results
  filtered_injuries <- reactive({
    injury_data |>
      filter(
        diagnosis == input$selected_diag,
        age <= input$age_limit
      )
  })
  
  # Render the categorical body-part plot
  output$part_plot <- renderPlot({
    ggplot(filtered_injuries(), aes(x = body_part, fill = sex)) +
      geom_bar(position = "dodge") +
      theme_minimal() +
      labs(title = "Injuries by Body Part and Gender", x = "Body Part", y = "Count")
  })
  
  # Render the monospaced summary table
  output$summary_stats <- renderPrint({
    filtered_injuries() |>
      summarize(
        Total_Injuries = n(),
        Average_Age = mean(age, na.rm = TRUE)
      )
  })
}

# 3. Launch Application
shinyApp(ui, server)
```

---

## Hands-on Exercises

### Exercise 1 (Warmup): Building a Dynamic Text Display
**How do we construct a reactive web interface that processes user-submitted text inputs and renders responsive, personalized findings in real time?**

> **Note:** Solve and run this exercise locally in **RStudio** (not in the browser).

*Analytical Guidance*:
Write a simple Shiny app. Your analysis should:
1. Define a UI containing a text input box with ID `"username"` and a text output placeholder with ID `"greeting"`.
2. Define a Server that uses `renderText()` to create a greeting string: `paste0("Welcome, ", input$username, "!")`.
3. Launch the app using `shinyApp()`.

```r-norun
# Solve and run this in RStudio (not in the browser):
library(shiny)

```

<details>
<summary>Click to view Answer</summary>

```r-norun
library(shiny)

# Define UI
ui <- fluidPage(
  titlePanel("Personalized Welcome Portal"),
  textInput(inputId = "username", label = "Type your name:", value = "Analyst"),
  textOutput(outputId = "greeting")
)

# Define Server
server <- function(input, output, session) {
  output$greeting <- renderText({
    req(input$username)
    paste0("Welcome, ", input$username, "!")
  })
}

# Launch App
shinyApp(ui = ui, server = server)
```
</details>

---

### Exercise 2 (Basic): Prototyping a Reactive Pipeline Locally (`mtcars`)
**How do we test a reactive filtering and summary pipeline in R before wiring it into a Shiny `server` function?**

> **Note:** Solve and run this exercise locally in **RStudio** (or inspect the data logic directly in R).

*Analytical Guidance*:
Before wiring up a Shiny `server` function, it is best practice to test your reactive filtering and summary logic with simulated inputs in RStudio. Your analysis should:
1. Load `tidyverse` and simulate user inputs `input_cyl <- 6` and `input_max_wt <- 3.5`.
2. Filter `mtcars` to rows where `cyl == input_cyl` and `wt <= input_max_wt`.
3. Compute the count of matching cars (`n_cars`), mean `mpg` (`mean_mpg`), and mean `hp` (`mean_hp`).

```r-norun
# Solve and run this in RStudio (not in the browser):
library(tidyverse)

```

<details>
<summary>Click to view Answer</summary>

```r-norun
library(tidyverse)

input_cyl <- 6
input_max_wt <- 3.5

filtered_cars <- mtcars |>
  filter(cyl == input_cyl, wt <= input_max_wt)

filtered_cars |>
  summarize(
    n_cars = n(),
    mean_mpg = mean(mpg),
    mean_hp = mean(hp)
  )
```
</details>

---

### Exercise 3 (Applied): Scatter Plot Filter Panel with Reactive Caching (`mpg`)
**How do we build a reactive vehicle dashboard that filters performance metrics by manufacturer and displays both scatter plots and summary stats without repeating expensive filtering steps?**

> **Note:** Solve and run this exercise locally in **RStudio** (not in the browser).

*Analytical Guidance*:
Develop a Shiny dashboard using `mpg`. Your analysis should:
1. Define a UI with a sidebar layout containing a dropdown menu (`selectInput`) with ID `"mfg"` to select the manufacturer (choices: `unique(mpg$manufacturer)`), a `plotOutput` placeholder with ID `"scatter"`, and a `verbatimTextOutput` with ID `"stats"`.
2. Define a Server that utilizes **`req(input$mfg)`** and a **`reactive()`** conductor to filter the `mpg` dataset dynamically.
3. Render a scatter plot of `cty` vs `hwy` in `output$scatter`.
4. Render a summary printout showing row counts and mean highway MPG in `output$stats`.

```r-norun
# Solve and run this in RStudio (not in the browser):
library(shiny)
library(tidyverse)

```

<details>
<summary>Click to view Answer</summary>

```r-norun
library(shiny)
library(tidyverse)

# Define UI
ui <- fluidPage(
  titlePanel("Manufacturer Performance Explorer"),
  sidebarLayout(
    sidebarPanel(
      selectInput(
        inputId = "mfg",
        label = "Select Manufacturer:",
        choices = unique(mpg$manufacturer)
      )
    ),
    mainPanel(
      plotOutput(outputId = "scatter"),
      verbatimTextOutput(outputId = "stats")
    )
  )
)

# Define Server
server <- function(input, output, session) {
  
  # Caching conductor guards input and filters data once
  mfg_data <- reactive({
    req(input$mfg)
    mpg |> filter(manufacturer == input$mfg)
  })
  
  # Render plot using cached reactive source
  output$scatter <- renderPlot({
    ggplot(mfg_data(), aes(x = cty, y = hwy)) +
      geom_point(size = 3, color = "darkorange") +
      theme_light() +
      labs(x = "City Mileage (MPG)", y = "Highway Mileage (MPG)")
  })
  
  # Render statistics summary
  output$stats <- renderPrint({
    mfg_data() |>
      summarize(
        Models_Count = n(),
        Mean_Highway_MPG = mean(hwy)
      )
  })
}

# Launch App
shinyApp(ui = ui, server = server)
```
</details>

---

### Exercise 4 (Intermediate): Exploring Another NEISS Product (`skateboards`)
**How do we compute and visualize age-and-sex injury rates per 10,000 people for a specific NEISS product before integrating it into a Shiny dashboard?**

> **Note:** Solve and run this exercise locally in **RStudio** (not in the browser).

*Analytical Guidance*:
Using the NEISS `products`, `population`, and `injuries` datasets (loaded below via `read_tsv()` or from `shiny-project-er-injuries/data/`):
1. Find the `prod_code` in `products` whose `title` is `"skateboards"`.
2. Filter `injuries` to that `prod_code`, compute the weighted injury count by `age` and `sex`, join with `population`, and compute the injury rate per $10,000$ people (`rate = n / population * 1e4`).
3. Plot `rate` vs. `age` colored by `sex` using `ggplot2`.

```r-norun
# Solve and run this in RStudio (not in the browser):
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

# Write your solution below:

```

<details>
<summary>Click to view Answer</summary>

```r-norun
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

skateboard_code <- products |>
  filter(title == "skateboards") |>
  pull(prod_code)

cat("Skateboard product code:", skateboard_code, "\n")

injuries |>
  filter(prod_code == skateboard_code) |>
  count(age, sex, wt = weight) |>
  left_join(population, by = c("age", "sex")) |>
  mutate(rate = n / population * 1e4) |>
  filter(!is.na(rate)) |>
  ggplot(aes(age, rate, colour = str_to_title(sex))) +
  geom_line(linewidth = 1) +
  scale_colour_manual(values = c("Female" = "#e05a47", "Male" = "#2b6cb0")) +
  labs(
    title = "Skateboard ER Injuries per 10,000 People by Age and Sex",
    x = "Patient Age (years)",
    y = "Injuries per 10,000 People",
    colour = "Sex"
  ) +
  theme_minimal(base_size = 13) +
  theme(legend.position = "top")
```
</details>

---

### Exercise 5 (Challenge): Multi-Control Diamonds Dashboard with `fluidRow()` & Top-N Table
**How do we combine multiple reactive inputs (`selectInput`, range `sliderInput`, and `numericInput`), `req()`, reactive caching, and a `fluidRow()` layout into a responsive `diamonds` explorer?**

> **Note:** Solve and run this exercise locally in **RStudio** (not in the browser).

*Analytical Guidance*:
Design a multi-input Shiny app on `ggplot2::diamonds`:
1. Build a `fluidPage()` UI containing:
   * A control `fluidRow()` with `selectInput("cut", "Cut Quality:", choices = levels(diamonds$cut))`, a range slider `sliderInput("carat_range", "Carat Range:", min = 0.2, max = 5.0, value = c(0.5, 2.0), step = 0.1)`, and `numericInput("top_n", "Top Rows to Display:", value = 5, min = 1, max = 20)`.
   * An output `fluidRow()` with `column(7, plotOutput("price_plot"))` and `column(5, tableOutput("top_gems"))`.
2. In `server`, use `reactive()` guarded by `req(input$cut, input$carat_range)` to filter `diamonds` once, then render a carat-vs-price scatter plot (`color = clarity`) and the top `input$top_n` highest-priced matching diamonds.

```r-norun
# Solve and run this in RStudio (not in the browser):
library(shiny)
library(tidyverse)

```

<details>
<summary>Click to view Answer</summary>

```r-norun
library(shiny)
library(tidyverse)

ui <- fluidPage(
  titlePanel("Interactive Diamond Market Explorer"),
  fluidRow(
    column(
      4,
      selectInput("cut", "Cut Quality:", choices = levels(diamonds$cut))
    ),
    column(
      4,
      sliderInput(
        "carat_range",
        "Carat Range:",
        min = 0.2,
        max = 5.0,
        value = c(0.5, 2.0),
        step = 0.1
      )
    ),
    column(
      4,
      numericInput("top_n", "Top Rows to Show:", value = 5, min = 1, max = 20)
    )
  ),
  fluidRow(
    column(7, plotOutput("price_plot")),
    column(5, tableOutput("top_gems"))
  )
)

server <- function(input, output, session) {
  filtered_gems <- reactive({
    req(input$cut, input$carat_range)
    diamonds |>
      filter(
        cut == input$cut,
        carat >= input$carat_range[1],
        carat <= input$carat_range[2]
      )
  })

  output$price_plot <- renderPlot({
    ggplot(filtered_gems(), aes(x = carat, y = price, color = clarity)) +
      geom_point(alpha = 0.45) +
      theme_minimal() +
      labs(
        title = paste("Diamond Prices for", input$cut, "Cut"),
        x = "Carat Weight",
        y = "Price (USD)"
      )
  })

  output$top_gems <- renderTable({
    req(input$top_n)
    filtered_gems() |>
      slice_max(price, n = input$top_n) |>
      select(carat, cut, color, clarity, price)
  })
}

shinyApp(ui = ui, server = server)
```
</details>
