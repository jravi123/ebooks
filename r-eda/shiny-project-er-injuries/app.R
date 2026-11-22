# ER Injuries Explorer — Introductory Shiny Dashboard (NEISS 2017 Data)

# 1. Load required packages ---------------------------------------------------
library(shiny)           # Core web app framework
library(shinydashboard)  # Dashboard layout (header, sidebar, boxes, valueBoxes)
library(tidyverse)       # Data manipulation (dplyr, readr, stringr) + ggplot2

# 2. Load datasets once when the app starts -----------------------------------
if (!exists("injuries")) {
  injuries <- read_tsv("data/injuries.tsv.gz", show_col_types = FALSE)
  products <- read_tsv("data/products.tsv", show_col_types = FALSE)
  population <- read_tsv("data/population.tsv", show_col_types = FALSE)
}

# Create named vector for dropdown: display title -> numeric product code
prod_codes <- setNames(products$prod_code, str_to_title(products$title))
max_age <- max(injuries$age, na.rm = TRUE)

# Helper function: summarize the top 5 categories weighted by survey weight
top_summary <- function(df, col_name, label) {
  df |>
    count(Category = df[[col_name]], wt = weight, sort = TRUE) |>
    slice_head(n = 5) |>
    mutate(n = format(round(n), big.mark = ",")) |>
    setNames(c(label, "Est. Injuries"))
}

# 3. User Interface (UI) ------------------------------------------------------
ui <- dashboardPage(
  skin = "blue",

  # Top bar
  dashboardHeader(title = "ER Injuries Explorer", titleWidth = 250),

  # Left navigation & filter controls
  dashboardSidebar(
    width = 250,
    sidebarMenu(
      menuItem("Overview", tabName = "overview", icon = icon("chart-line")),
      menuItem("Case Narratives", tabName = "narratives", icon = icon("file-medical"))
    ),
    hr(),
    selectInput("code", "Product", choices = prod_codes),
    radioButtons(
      "y",
      "Y-Axis Metric",
      choices = c("Rate per 10,000" = "rate", "Estimated Count" = "count")
    ),
    sliderInput("age_range", "Age Range", min = 0, max = max_age, value = c(0, max_age)),
    helpText("Source: NEISS 2017 ER Injury Data", style = "padding: 0 15px; color: #b8c7ce;")
  ),

  # Main right-hand dashboard pane
  dashboardBody(
    # Right-pane header showing the currently selected product
    fluidRow(
      box(
        width = 12,
        status = "primary",
        h3(textOutput("product_title"), style = "margin-top: 0; font-weight: 600;"),
        p(
          "National Electronic Injury Surveillance System (NEISS) · 2017 Emergency Room Visits",
          style = "margin-bottom: 0; color: #666;"
        )
      )
    ),

    # Top row of 3 KPI summary cards
    fluidRow(
      valueBoxOutput("total_est", width = 4),
      valueBoxOutput("raw_cases", width = 4),
      valueBoxOutput("median_age", width = 4)
    ),

    # Switchable page content matching the sidebar menu items
    tabItems(
      # Tab 1: Plot + 3 top-5 summary tables
      tabItem(
        tabName = "overview",
        fluidRow(
          box(
            title = "Injury Trend by Age and Sex",
            status = "primary",
            solidHeader = TRUE,
            width = 12,
            plotOutput("age_sex", height = 320)
          )
        ),
        fluidRow(
          box(title = "Top Diagnoses", status = "primary", solidHeader = TRUE, width = 4, tableOutput("diag")),
          box(title = "Top Body Parts", status = "primary", solidHeader = TRUE, width = 4, tableOutput("body_part")),
          box(title = "Top Locations", status = "primary", solidHeader = TRUE, width = 4, tableOutput("location"))
        )
      ),

      # Tab 2: Sample ER visit notes
      tabItem(
        tabName = "narratives",
        fluidRow(
          box(
            title = "Sample ER Case Narratives (First 15)",
            status = "info",
            solidHeader = TRUE,
            width = 12,
            tableOutput("cases_table")
          )
        )
      )
    )
  )
)

# 4. Server Logic -------------------------------------------------------------
server <- function(input, output, session) {

  # Reactive dataset: filters injuries once and shares the result across outputs
  selected <- reactive({
    injuries |>
      filter(
        prod_code == input$code,
        age >= input$age_range[1],
        age <= input$age_range[2]
      )
  })

  # Right-pane header title matching the selected product code
  output$product_title <- renderText({
    req(input$code)
    names(prod_codes)[match(input$code, prod_codes)]
  })

  # KPI cards
  output$total_est <- renderValueBox({
    est <- round(sum(selected()$weight, na.rm = TRUE))
    valueBox(format(est, big.mark = ","), "Estimated U.S. Injuries", icon = icon("hospital"), color = "light-blue")
  })

  output$raw_cases <- renderValueBox({
    valueBox(format(nrow(selected()), big.mark = ","), "Sampled Hospital Cases", icon = icon("notes-medical"), color = "teal")
  })

  output$median_age <- renderValueBox({
    med <- if (nrow(selected()) > 0) round(median(selected()$age, na.rm = TRUE), 1) else NA
    valueBox(if (is.na(med)) "—" else paste(med, "yrs"), "Median Patient Age", icon = icon("user"), color = "purple")
  })

  # Top-5 summary tables (reusing our top_summary helper)
  output$diag <- renderTable(top_summary(selected(), "diag", "Diagnosis"), striped = TRUE, width = "100%")
  output$body_part <- renderTable(top_summary(selected(), "body_part", "Body Part"), striped = TRUE, width = "100%")
  output$location <- renderTable(top_summary(selected(), "location", "Location"), striped = TRUE, width = "100%")

  # Aggregate injuries by age and sex, then join population to compute rates per 10,000
  df_summary <- reactive({
    selected() |>
      count(age, sex, wt = weight) |>
      left_join(population, by = c("age", "sex")) |>
      mutate(rate = n / population * 1e4)
  })

  # Line plot switching between injury rate and estimated count
  output$age_sex <- renderPlot({
    validate(need(nrow(selected()) > 0, "No matching injuries for the selected age range."))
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

  # First 15 matching ER case narratives
  output$cases_table <- renderTable({
    validate(need(nrow(selected()) > 0, "No matching cases for the selected age range."))
    selected() |>
      slice_head(n = 15) |>
      transmute(
        Date = as.character(trmt_date),
        Age = as.integer(age),
        Sex = str_to_title(sex),
        Diagnosis = diag,
        Narrative = narrative
      )
  }, striped = TRUE, width = "100%")
}

# 5. Launch the App -----------------------------------------------------------
shinyApp(ui, server)
