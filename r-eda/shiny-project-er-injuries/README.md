# ER Injuries Shiny Dashboard — Student Deployment Guide

This is an example R Shiny dashboard project built with `shiny`, `shinydashboard`, and the `tidyverse` (using NEISS emergency room injury datasets in `data/`). It is configured for deployment to **Posit Connect Cloud** via GitHub.

---

## Project Structure

```text
shiny-project-er-injuries/
├── app.R          # Shiny UI + Server application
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

## Running the App Locally

1. Install the required packages once in your R console (never put `install.packages()` inside `app.R`, because Posit Connect Cloud blocks runtime package installation):

   ```r
   install.packages(c("shiny", "shinydashboard", "tidyverse"))
   ```

2. Open `app.R` in RStudio / Positron and click **Run App**, or run from R inside `shiny-project-er-injuries/`:

   ```r
   shiny::runApp()
   ```

---

## Deploying to Posit Connect Cloud (via GitHub)

### Step 1: Ensure `renv.lock` (or `manifest.json`) Is Up to Date

This project already includes a valid `renv.lock` alongside `app.R`. You only need to regenerate it if you add or remove packages in `app.R`.

Choose **one** of these two dependency file options (both must sit next to `app.R`):

- **Option A — Using `renv` (`renv.lock`, used in this repo):**
  ```r
  install.packages("renv") # if not already installed
  renv::snapshot(prompt = FALSE)
  ```
- **Option B — Using `rsconnect` (`manifest.json`):**
  ```r
  install.packages("rsconnect") # if not already installed
  rsconnect::writeManifest()
  ```

### Step 2: Push Your Project to GitHub

Make sure `app.R`, the `data/` folder, and `renv.lock` (or `manifest.json`) are all committed and pushed to your GitHub repository:

```bash
git add app.R data/ renv.lock
git commit -m "Prepare Shiny app for Posit Connect Cloud"
git push origin main
```

> **Note:** On a free Posit Connect Cloud plan, your GitHub repository must be **public**.

### Step 3: Publish on Posit Connect Cloud

1. Sign in to [Posit Connect Cloud](https://connect.posit.cloud/).
2. Click **Publish** on the Home page.
3. *(First time only)* Authorize the **Posit Connect Cloud GitHub App** so it can read your repository.
4. Select **Shiny** as the framework.
5. Choose your **GitHub Repository** and **Branch** (usually `main`).
6. Set **Primary file** to `app.R` (or `shiny-project-er-injuries/app.R` if this folder is a subdirectory of your repository).
7. Leave **Automatically publish on push** enabled if you want future `git push` updates to redeploy automatically.
8. Click **Publish** and monitor the build log until your live URL appears.

---

## Common Deployment Errors

| Error | Cause | Fix |
| :--- | :--- | :--- |
| `A manifest.json specifying R dependencies or an renv.lock file is required in your R project` | Missing `renv.lock` / `manifest.json`, not pushed to GitHub, or placed in the repo root instead of the app folder | Generate `renv.lock` (`renv::snapshot()`) or `manifest.json` (`rsconnect::writeManifest()`) **inside the same folder as `app.R`**, commit, and push. |
| `there is no package called '...'` on Connect Cloud | You added `library(newpkg)` to `app.R` without updating `renv.lock` / `manifest.json` | Re-run `renv::snapshot()` (or `rsconnect::writeManifest()`), commit, and push. |
| Build fails on `install.packages(...)` | `app.R` contains `install.packages()` | Remove `install.packages()` from `app.R`; Connect Cloud installs packages only from `renv.lock` / `manifest.json`. |
| Unsupported R version error | Local `renv.lock` / `manifest.json` recorded an R version outside `4.0.0–4.6.0` | Use R `4.4.x` or `4.5.x` locally when generating `renv.lock` / `manifest.json`, or keep the provided `renv.lock` (`4.5.3`). |
