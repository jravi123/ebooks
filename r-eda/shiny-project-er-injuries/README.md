# ER Injuries Shiny Dashboard — Student Project & Deployment Template

This is an example R Shiny dashboard built with `shiny`, `shinydashboard`, and the `tidyverse` (using NEISS emergency room injury datasets in `data/`). Use it as a **starting template** to build your own Shiny project and deploy it from your own GitHub repository to your own **Posit Connect Cloud** account.

- **Live Example App (Demo):** [ER Injuries Dashboard on Posit Connect Cloud](https://connect.posit.cloud/jravi123/content/01a204fc-7f04-0149-2390-5e7ab630b838)
  (`https://connect.posit.cloud/jravi123/content/01a204fc-7f04-0149-2390-5e7ab630b838`)

---

## Project Structure

```text
shiny-project-er-injuries/
├── app.R          # Shiny UI + Server application
├── setup.R        # One-step script: installs missing packages & updates renv.lock
├── renv.lock      # Locked R version & CRAN package dependencies for Posit Connect Cloud
├── README.md      # This guide
└── data/
    ├── injuries.tsv.gz
    ├── population.tsv
    └── products.tsv
```

> **Important:** Posit Connect Cloud requires `renv.lock` (or `manifest.json`) to live in the **exact same directory as `app.R`**, even when `app.R` is inside a subdirectory of a larger GitHub repository.

---

## Which Version of R Should You Use?

Because every student may have a different version of R installed locally, here is how R versions work both **locally** and **on Posit Connect Cloud**:

1. **Minimum R version required by the code: `R >= 4.1.0`**
   - [`app.R`](app.R) uses R's native pipe operator (`|>`), which was introduced in **R 4.1.0**, and current tidyverse/Shiny packages require `R >= 4.1`.
2. **R versions supported by Posit Connect Cloud: `R 4.0.0` through `4.6.0`**
   - **Recommended for students:** **R 4.4.x or R 4.5.x** (this project's included `renv.lock` targets **R 4.5.3**).
   - Avoid older versions (`< 4.1.0`) or brand-new patch releases newer than `4.6.0` if you plan to generate your own lockfile/manifest for Connect Cloud.
3. **Do all students need the exact same local R version?**
   - **No, if deploying this template as-is:** When Connect Cloud builds your app from GitHub, it reads the R version (`4.5.3`) and package versions from `renv.lock`—not from your laptop. A student with R 4.3, 4.4, or 4.5 locally can still deploy using the provided `renv.lock`.
   - **Yes (within `4.1.0–4.6.0`), if you regenerate `renv.lock` or `manifest.json`:** If you add new packages and re-run `renv::snapshot()` or `rsconnect::writeManifest()`, the lockfile/manifest will record **your local R version**. As long as your local R is between `4.1.0` and `4.6.0` (ideally `4.4.x` or `4.5.x`), Connect Cloud will build it cleanly.
   - *Tip for students with R `> 4.6.0`:* If your machine has a newer R version (e.g., `4.6.2`) that Connect Cloud does not support yet, either keep the provided `renv.lock` (if you did not add packages) or switch your local R to `4.4.x` / `4.5.x` before regenerating `renv.lock`.

---

## How to Use This Template for Your Own Project

### Step 1: Create Your Own GitHub Repository & Customize the App

1. Create a **new repository** on your own GitHub account (set visibility to **Public** if you are using a free Posit Connect Cloud account).
2. Copy this template folder (`app.R`, `setup.R`, `renv.lock`, and `data/`) into your repository.
3. Replace the datasets in `data/` and customize `app.R` for your own project. *(Never put `install.packages()` inside `app.R`—Posit Connect Cloud blocks runtime package installation.)*

---

### Step 2: Run the Automated Setup Script (Only Needed If You Add New Packages or Run Locally)

- **If you only use the template's packages (`shiny`, `shinydashboard`, `tidyverse`):** `renv.lock` is already included, so you can skip straight to Step 3 to deploy!
- **If you want to run locally or added new `library(...)` packages to `app.R`:** Run one command in RStudio / Positron inside your project folder:

  ```r
  source("setup.R")
  ```

  [`setup.R`](setup.R) automates everything for you:
  1. Scans `app.R` and installs any missing R packages on your computer.
  2. Updates `renv.lock` automatically so Posit Connect Cloud knows which packages to install.

  Then click **Run App** (or run `shiny::runApp()`) to test your app locally.

> **Alternative (IDE Push-Button Publishing):** If you deploy directly from RStudio, Positron, or VS Code using the built-in **Publish** button (`rsconnect::deployApp()`), the IDE automatically packages your dependencies without needing `renv.lock` or GitHub.

---

### Step 3: Push to Your GitHub Repository & Deploy to Posit Connect Cloud

1. Commit and push your project files to your own GitHub repository:

   ```bash
   git add app.R data/ renv.lock setup.R
   git commit -m "Add Shiny app for Posit Connect Cloud"
   git push origin main
   ```

2. Create a free account / sign in at [Posit Connect Cloud](https://connect.posit.cloud/).
3. Click **Publish** on the Home page.
4. *(First time only)* Authorize the **Posit Connect Cloud GitHub App** so it can read your GitHub repositories.
5. Select **Shiny** as the framework.
6. Choose **your** GitHub repository and branch (usually `main`).
7. Set **Primary file** to `app.R` (or `<your-subfolder>/app.R` if your app is inside a subfolder of your repository).
8. Leave **Automatically publish on push** enabled so future `git push` updates automatically redeploy your app.
9. Click **Publish** and monitor the build log until your live app URL appears (e.g., `https://connect.posit.cloud/<your-username>/content/<content-id>`).

---

## Common Deployment Errors

| Error | Cause | Fix |
| :--- | :--- | :--- |
| `A manifest.json specifying R dependencies or an renv.lock file is required in your R project` | Missing `renv.lock` / `manifest.json`, not pushed to GitHub, or placed in the repo root instead of the app folder | Run `source("setup.R")` **inside the same folder as `app.R`** to generate `renv.lock`, then commit and push. |
| `there is no package called '...'` on Connect Cloud | You added `library(newpkg)` to `app.R` without updating `renv.lock` | Re-run `source("setup.R")`, commit `renv.lock`, and push. |
| Build fails on `install.packages(...)` | `app.R` contains `install.packages()` | Remove `install.packages()` from `app.R`; Connect Cloud installs packages only from `renv.lock` / `manifest.json`. |
| Unsupported R version error | Local `renv.lock` / `manifest.json` recorded an R version outside `4.0.0–4.6.0` | Use R `4.4.x` or `4.5.x` locally when generating `renv.lock` / `manifest.json`, or keep the provided `renv.lock` (`4.5.3`). |
