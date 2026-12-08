
# ============================================================
# WORLD BANK WGI 2026 - SHINY APPLICATION
# DOWNLOAD AND EXTRACT GOVERNANCE ESTIMATES AND SCORES
# Coverage: 1996-2025
# Output: SPC:DF_WBWGI(1.0)
# ============================================================


# 1. LOAD REQUIRED PACKAGES -----------------------------------

packages <- c(
  "shiny",
  "shinydashboard",
  "DT",
  "readxl",
  "dplyr",
  "purrr",
  "tidyr",
  "readr",
  "tibble"
)

missing_packages <- packages[
  !packages %in% installed.packages()[, "Package"]
]

if (length(missing_packages) > 0) {
  stop(
    paste(
      "Please install the following packages before running the app:",
      paste(missing_packages, collapse = ", ")
    )
  )
}

invisible(
  lapply(packages, library, character.only = TRUE)
)


# 2. DEFINE CONSTANTS -----------------------------------------

# World Bank WGI 2026 Excel dataset

wgi_url <- paste0(
  "https://datacatalogfiles.worldbank.org/",
  "ddh-published/0038026/DR0095947/",
  "WGI%202026%20Governance%20Estimates%20and%20Scores%20",
  "(1996-2025).xlsx"
)

# Pacific Island countries and territories

pacific_countries <- tibble::tribble(
  ~COUNTRY_CODE, ~GEO_PICT, ~COUNTRY_NAME,

  "ASM", "AS", "American Samoa",
  "COK", "CK", "Cook Islands",
  "FJI", "FJ", "Fiji",
  "FSM", "FM", "Federated States of Micronesia",
  "GUM", "GU", "Guam",
  "KIR", "KI", "Kiribati",
  "MHL", "MH", "Marshall Islands",
  "MNP", "MP", "Northern Mariana Islands",
  "NCL", "NC", "New Caledonia",
  "NRU", "NR", "Nauru",
  "NIU", "NU", "Niue",
  "PYF", "PF", "French Polynesia",
  "PNG", "PG", "Papua New Guinea",
  "PCN", "PN", "Pitcairn Islands",
  "PLW", "PW", "Palau",
  "SLB", "SB", "Solomon Islands",
  "TKL", "TK", "Tokelau",
  "TON", "TO", "Tonga",
  "TUV", "TV", "Tuvalu",
  "VUT", "VU", "Vanuatu",
  "WLF", "WF", "Wallis and Futuna",
  "WSM", "WS", "Samoa"
)

required_columns <- c(
  "Economy (code)",
  "Year",
  "Governance estimate (approx. -2.5 to +2.5)",
  "Governance score (0-100)"
)


# 3. USER INTERFACE -------------------------------------------

ui <- dashboardPage(

  skin = "blue",

  dashboardHeader(
    title = "World Bank WGI 2026"
  ),

  dashboardSidebar(

    sidebarMenu(
      menuItem(
        "WGI Data Extraction",
        tabName = "extraction",
        icon = icon("database")
      ),

      menuItem(
        "Data Preview",
        tabName = "preview",
        icon = icon("table")
      ),

      menuItem(
        "Download Data",
        tabName = "downloads",
        icon = icon("download")
      ),

      menuItem(
        "About",
        tabName = "about",
        icon = icon("info-circle")
      )
    )

  ),

  dashboardBody(

    tags$head(
      tags$style(HTML("
        .content-wrapper {
          background-color: #f4f6f9;
        }

        .box {
          border-radius: 5px;
        }

        .small-box {
          border-radius: 5px;
        }

        .main-header .logo {
          font-weight: bold;
        }

        .log-output {
          background-color: #20252b;
          color: #d8e6d8;
          padding: 12px;
          border-radius: 5px;
          font-family: monospace;
          height: 280px;
          overflow-y: auto;
          white-space: pre-wrap;
        }
      "))
    ),

    tabItems(

      # ------------------------------------------------------
      # TAB 1: EXTRACTION
      # ------------------------------------------------------

      tabItem(

        tabName = "extraction",

        fluidRow(

          shinydashboard::box(
            width = 12,
            title = "World Bank Worldwide Governance Indicators",
            status = "primary",
            solidHeader = TRUE,

            h4("WGI 2026 - Governance Estimates and Scores"),

            p(
              "Download and extract all governance dimensions ",
              "from the official World Bank Excel dataset."
            ),

            p(
              strong("Data coverage: "),
              "1996-2025"
            ),

            p(
              strong("Geographical coverage: "),
              "22 Pacific Island countries and territories"
            ),

            p(
              strong("Output dataflow: "),
              "SPC:DF_WBWGI(1.0)"
            ),

            br(),

            actionButton(
              inputId = "process_data",
              label = "Download and Process WGI Data",
              icon = icon("cloud-download"),
              class = "btn-primary btn-lg",
              width = "100%"
            ),

            br(),
            br(),

            uiOutput("processing_status")

          )

        ),

        fluidRow(

          valueBoxOutput("total_records", width = 3),

          valueBoxOutput("total_countries", width = 3),

          valueBoxOutput("total_indicators", width = 3),

          valueBoxOutput("total_years", width = 3)

        ),

        fluidRow(

          shinydashboard::box(
            width = 12,
            title = "Processing Log",
            status = "primary",
            solidHeader = TRUE,

            verbatimTextOutput("processing_log")

          )

        )

      ),


      # ------------------------------------------------------
      # TAB 2: DATA PREVIEW
      # ------------------------------------------------------

      tabItem(

        tabName = "preview",

        fluidRow(

          shinydashboard::box(
            width = 12,
            title = "Extracted SDMX Data",
            status = "primary",
            solidHeader = TRUE,

            p(
              "Preview of the final World Bank WGI dataset ",
              "filtered to Pacific Island countries and territories."
            ),

            DT::dataTableOutput("wgi_table")

          )

        )

      ),


      # ------------------------------------------------------
      # TAB 3: DOWNLOAD DATA
      # ------------------------------------------------------

      tabItem(

        tabName = "downloads",

        fluidRow(

          shinydashboard::box(
            width = 12,
            title = "Download Extracted Data",
            status = "primary",
            solidHeader = TRUE,

            h4("1. SDMX CSV"),

            p(
              "Download the final SDMX CSV file ready for ",
              "the SPC .STAT dissemination environment."
            ),

            downloadButton(
              "download_csv",
              "Download WGI SDMX CSV",
              class = "btn-success"
            ),

            hr(),

            h4("2. Original World Bank Excel Dataset"),

            p(
              "Download the original WGI 2026 Excel workbook."
            ),

            downloadButton(
              "download_excel",
              "Download Original WGI Excel",
              class = "btn-primary"
            )

          )

        )

      ),


      # ------------------------------------------------------
      # TAB 4: ABOUT
      # ------------------------------------------------------

      tabItem(

        tabName = "about",

        fluidRow(

          shinydashboard::box(
            width = 12,
            title = "About the Application",
            status = "primary",
            solidHeader = TRUE,

            h3("World Bank Worldwide Governance Indicators"),

            p(
              "This application automatically downloads the ",
              "World Bank WGI 2026 Excel dataset and extracts ",
              "governance estimates and governance scores."
            ),

            h4("Governance measures"),

            tags$ul(
              tags$li(
                strong("EST: "),
                "Governance estimate (approximately -2.5 to +2.5)"
              ),

              tags$li(
                strong("SCR: "),
                "Governance score (0-100)"
              )
            ),

            h4("Output dimensions"),

            tags$ul(
              tags$li("DATAFLOW"),
              tags$li("FREQ"),
              tags$li("TIME_PERIOD"),
              tags$li("GEO_PICT"),
              tags$li("INDICATOR"),
              tags$li("OBS_VALUE"),
              tags$li("UNIT_MEASURE"),
              tags$li("UNIT_MULT"),
              tags$li("OBS_STATUS"),
              tags$li("DATA_SOURCE"),
              tags$li("OBS_COMMENT")
            ),

            h4("Output filename"),

            code("wgi_data_final.csv"),

            br(),
            br(),

            p(
              "Source: World Bank - Worldwide Governance Indicators"
            ),

            a(
              "World Bank WGI Data",
              href = "https://www.worldbank.org/en/publication/worldwide-governance-indicators",
              target = "_blank"
            )

          )

        )

      )

    )

  )

)


# 4. SERVER ----------------------------------------------------

server <- function(input, output, session) {


  # Reactive storage

  wgi_data <- reactiveVal(NULL)

  excel_path <- reactiveVal(NULL)

  processing_log <- reactiveVal(
    "Ready. Click 'Download and Process WGI Data' to begin."
  )

  processing_error <- reactiveVal(NULL)

  is_processing <- reactiveVal(FALSE)


  # ----------------------------------------------------------
  # PROCESSING FUNCTION
  # ----------------------------------------------------------

  observeEvent(input$process_data, {

    req(!is_processing())

    is_processing(TRUE)

    processing_error(NULL)

    wgi_data(NULL)

    excel_path(NULL)

    log_messages <- character(0)

    add_log <- function(message) {

      timestamp <- format(
        Sys.time(),
        "%Y-%m-%d %H:%M:%S"
      )

      log_messages <<- c(
        log_messages,
        paste0("[", timestamp, "] ", message)
      )

      processing_log(
        paste(log_messages, collapse = "\n")
      )

    }


    tryCatch({

      withProgress(

        message = "Processing World Bank WGI data",

        value = 0,

        {

          # STEP 1: DOWNLOAD EXCEL ---------------------------

          incProgress(
            0.05,
            detail = "Preparing download..."
          )

          add_log("Starting WGI 2026 Excel download.")

          session_dir <- tempfile(
            pattern = "WGI_"
          )

          dir.create(
            session_dir,
            recursive = TRUE
          )

          downloaded_file <- file.path(
            session_dir,
            "WGIEXCEL.xlsx"
          )

          download_result <- download.file(
            url = wgi_url,
            destfile = downloaded_file,
            mode = "wb",
            method = "libcurl",
            quiet = TRUE
          )

          if (
            !file.exists(downloaded_file) ||
            file.info(downloaded_file)$size == 0 ||
            download_result != 0
          ) {
            stop(
              "Download failed or the downloaded file is empty."
            )
          }

          excel_path(downloaded_file)

          file_size <- round(
            file.info(downloaded_file)$size / 1024^2,
            2
          )

          add_log(
            paste0(
              "Download completed successfully. File size: ",
              file_size,
              " MB."
            )
          )


          # STEP 2: IDENTIFY WORKSHEETS ----------------------

          incProgress(
            0.10,
            detail = "Identifying worksheets..."
          )

          sheets <- readxl::excel_sheets(
            downloaded_file
          )

          add_log(
            paste0(
              "Worksheets identified: ",
              length(sheets),
              " - ",
              paste(sheets, collapse = ", ")
            )
          )


          # STEP 3: PROCESS EACH WORKSHEET -------------------

          wgi_list <- vector(
            "list",
            length(sheets)
          )

          for (i in seq_along(sheets)) {

            sheet_name <- sheets[i]

            add_log(
              paste(
                "Processing worksheet:",
                sheet_name
              )
            )

            data <- readxl::read_excel(
              path = downloaded_file,
              sheet = sheet_name
            )

            missing_columns <- setdiff(
              required_columns,
              names(data)
            )

            if (length(missing_columns) > 0) {

              add_log(
                paste0(
                  "WARNING: Skipping worksheet ",
                  sheet_name,
                  ". Missing columns: ",
                  paste(
                    missing_columns,
                    collapse = ", "
                  )
                )
              )

              wgi_list[[i]] <- NULL

            } else {

              data_selected <- data %>%

                dplyr::select(
                  dplyr::all_of(required_columns)
                ) %>%

                dplyr::mutate(

                  `Economy (code)` = as.character(
                    `Economy (code)`
                  ),

                  Year = suppressWarnings(
                    as.integer(Year)
                  ),

                  `Governance estimate (approx. -2.5 to +2.5)` =
                    suppressWarnings(
                      as.numeric(
                        `Governance estimate (approx. -2.5 to +2.5)`
                      )
                    ),

                  `Governance score (0-100)` =
                    suppressWarnings(
                      as.numeric(
                        `Governance score (0-100)`
                      )
                    ),

                  WGI_DIMENSION = toupper(
                    sheet_name
                  ),

                  .before = 1

                )

              wgi_list[[i]] <- data_selected

              add_log(
                paste0(
                  "Records extracted: ",
                  nrow(data_selected)
                )
              )

            }

            incProgress(
              0.55 / length(sheets),
              detail = paste(
                "Processing worksheet",
                i,
                "of",
                length(sheets)
              )
            )

          }


          # STEP 4: COMBINE WORKSHEETS -----------------------

          add_log("Combining all worksheets.")

          wgi_data_all <- dplyr::bind_rows(
            Filter(
              Negate(is.null),
              wgi_list
            )
          )

          if (nrow(wgi_data_all) == 0) {
            stop(
              "No data were extracted. Check the Excel worksheet headers."
            )
          }

          add_log(
            paste(
              "Total records extracted from workbook:",
              nrow(wgi_data_all)
            )
          )


          # STEP 5: RENAME AND ARRANGE -----------------------

          wgi_data_all <- wgi_data_all %>%

            dplyr::arrange(
              WGI_DIMENSION,
              `Economy (code)`,
              Year
            ) %>%

            dplyr::rename(

              COUNTRY_CODE = `Economy (code)`,

              TIME_PERIOD = Year,

              SCR = `Governance score (0-100)`,

              EST = `Governance estimate (approx. -2.5 to +2.5)`

            )


          # STEP 6: FILTER PACIFIC COUNTRIES -----------------

          add_log(
            "Filtering data to Pacific Island countries and territories."
          )

          wgi_data_cty <- wgi_data_all %>%

            dplyr::inner_join(
              pacific_countries,
              by = "COUNTRY_CODE"
            ) %>%

            dplyr::select(
              WGI_DIMENSION,
              GEO_PICT,
              TIME_PERIOD,
              SCR,
              EST
            )

          if (nrow(wgi_data_cty) == 0) {
            stop(
              "No Pacific country records found. Check country codes."
            )
          }

          add_log(
            paste(
              "Pacific records identified:",
              nrow(wgi_data_cty)
            )
          )


          # STEP 7: PIVOT TO LONG FORMAT ---------------------

          add_log(
            "Converting governance estimates and scores to long format."
          )

          wgi_data_longer <- wgi_data_cty %>%

            tidyr::pivot_longer(

              cols = c("EST", "SCR"),

              names_to = "tempIndicator",

              values_to = "OBS_VALUE"

            ) %>%

            dplyr::mutate(

              INDICATOR = paste0(
                WGI_DIMENSION,
                "_",
                tempIndicator
              ),

              UNIT_MEASURE = "INDEX",

              FREQ = "A",

              DATAFLOW = "SPC:DF_WBWGI(1.0)",

              UNIT_MULT = "",

              OBS_STATUS = "",

              DATA_SOURCE = "",

              OBS_COMMENT = "",

              OBS_VALUE = round(
                OBS_VALUE,
                2
              )

            ) %>%

            dplyr::select(

              DATAFLOW,
              FREQ,
              TIME_PERIOD,
              GEO_PICT,
              INDICATOR,
              OBS_VALUE,
              UNIT_MEASURE,
              UNIT_MULT,
              OBS_STATUS,
              DATA_SOURCE,
              OBS_COMMENT

            ) %>%

            dplyr::filter(
              !is.na(OBS_VALUE)
            ) %>%

            dplyr::arrange(
              GEO_PICT,
              INDICATOR,
              TIME_PERIOD
            )


          if (nrow(wgi_data_longer) == 0) {
            stop(
              "No non-missing observations were found."
            )
          }


          # STEP 8: SAVE FINAL CSV ---------------------------

          incProgress(
            0.15,
            detail = "Preparing final SDMX CSV..."
          )

          csv_file <- file.path(
            session_dir,
            "wgi_data_final.csv"
          )

          readr::write_csv(
            wgi_data_longer,
            csv_file,
            na = ""
          )

          add_log(
            paste(
              "Final SDMX CSV created:",
              csv_file
            )
          )

          add_log(
            paste(
              "Final records:",
              nrow(wgi_data_longer)
            )
          )

          add_log(
            paste(
              "Countries:",
              dplyr::n_distinct(
                wgi_data_cty$GEO_PICT
              )
            )
          )

          add_log(
            paste(
              "Indicators:",
              dplyr::n_distinct(
                wgi_data_longer$INDICATOR
              )
            )
          )

          add_log(
            paste(
              "Years:",
              min(wgi_data_longer$TIME_PERIOD, na.rm = TRUE),
              "-",
              max(wgi_data_longer$TIME_PERIOD, na.rm = TRUE)
            )
          )

          add_log(
            "WGI data extraction completed successfully."
          )


          # STEP 9: STORE REACTIVE DATA ----------------------

          wgi_data(wgi_data_longer)

          incProgress(
            0.15,
            detail = "Finalising results..."
          )

        }

      )

    }, error = function(e) {

      processing_error(
        conditionMessage(e)
      )

      add_log(
        paste(
          "ERROR:",
          conditionMessage(e)
        )
      )

      showNotification(
        paste(
          "Processing failed:",
          conditionMessage(e)
        ),
        type = "error",
        duration = NULL
      )

    }, finally = {

      is_processing(FALSE)

    })

    if (!is.null(wgi_data())) {

      showNotification(
        "WGI data extraction completed successfully!",
        type = "message",
        duration = 8
      )

    }

  })


  # ----------------------------------------------------------
  # PROCESSING STATUS
  # ----------------------------------------------------------

  output$processing_status <- renderUI({

    if (is_processing()) {

      tags$div(
        class = "alert alert-info",
        icon("spinner", class = "fa-spin"),
        " Processing WGI data. Please wait..."
      )

    } else if (!is.null(processing_error())) {

      tags$div(
        class = "alert alert-danger",
        icon("exclamation-triangle"),
        paste(
          "Processing failed:",
          processing_error()
        )
      )

    } else if (!is.null(wgi_data())) {

      tags$div(
        class = "alert alert-success",
        icon("check-circle"),
        "WGI data successfully extracted and ready for download."
      )

    } else {

      tags$div(
        class = "alert alert-info",
        "Ready to download and process the WGI 2026 dataset."
      )

    }

  })


  # ----------------------------------------------------------
  # PROCESSING LOG
  # ----------------------------------------------------------

  output$processing_log <- renderText({

    processing_log()

  })


  # ----------------------------------------------------------
  # SUMMARY STATISTICS
  # ----------------------------------------------------------

  output$total_records <- renderValueBox({

    data <- wgi_data()

    value <- if (is.null(data)) {
      0
    } else {
      nrow(data)
    }

    valueBox(
      value = format(value, big.mark = ","),
      subtitle = "Total observations",
      icon = icon("database"),
      color = "blue"
    )

  })


  output$total_countries <- renderValueBox({

    data <- wgi_data()

    value <- if (is.null(data)) {
      0
    } else {
      dplyr::n_distinct(data$GEO_PICT)
    }

    valueBox(
      value = value,
      subtitle = "Pacific countries and territories",
      icon = icon("globe"),
      color = "green"
    )

  })


  output$total_indicators <- renderValueBox({

    data <- wgi_data()

    value <- if (is.null(data)) {
      0
    } else {
      dplyr::n_distinct(data$INDICATOR)
    }

    valueBox(
      value = value,
      subtitle = "WGI indicators",
      icon = icon("chart-bar"),
      color = "yellow"
    )

  })


  output$total_years <- renderValueBox({

    data <- wgi_data()

    value <- if (is.null(data)) {
      0
    } else {
      dplyr::n_distinct(data$TIME_PERIOD)
    }

    valueBox(
      value = value,
      subtitle = "Reference years",
      icon = icon("calendar"),
      color = "purple"
    )

  })


  # ----------------------------------------------------------
  # DATA PREVIEW
  # ----------------------------------------------------------

  output$wgi_table <- DT::renderDataTable({

    req(wgi_data())

    DT::datatable(

      wgi_data(),

      rownames = FALSE,

      filter = "top",

      extensions = c("Buttons"),

      options = list(

        pageLength = 25,

        scrollX = TRUE,

        autoWidth = TRUE,

        dom = "Bfrtip",

        buttons = c(
          "copy",
          "csv",
          "excel"
        )

      )

    )

  })


  # ----------------------------------------------------------
  # DOWNLOAD FINAL SDMX CSV
  # ----------------------------------------------------------

  output$download_csv <- downloadHandler(

    filename = function() {

      "wgi_data_final.csv"

    },

    content = function(file) {

      req(wgi_data())

      readr::write_csv(
        wgi_data(),
        file,
        na = ""
      )

    }

  )


  # ----------------------------------------------------------
  # DOWNLOAD ORIGINAL WORLD BANK EXCEL
  # ----------------------------------------------------------

  output$download_excel <- downloadHandler(

    filename = function() {

      "WGIEXCEL.xlsx"

    },

    content = function(file) {

      req(excel_path())

      file.copy(
        from = excel_path(),
        to = file,
        overwrite = TRUE
      )

    }

  )

}


# 5. RUN APPLICATION ------------------------------------------

shinyApp(
  ui = ui,
  server = server
)
