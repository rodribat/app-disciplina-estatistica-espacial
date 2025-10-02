# ---- Pacotes ----
# install.packages(c("shiny","leaflet","dplyr","readr","stringr"))
library(shiny)
library(leaflet)
library(dplyr)
library(readr)
library(stringr)
library(stringi)
library(RColorBrewer)

# ---- Caminho do CSV ----
csv_path <- "./MDIP_2013-19.csv"

# ---- Leitura e tratamento de encoding/nomes ----
raw <- read_delim(
  file = csv_path,
  delim = ";",
  locale = locale(encoding = "UTF-8"),
  show_col_types = FALSE,
  progress = FALSE
)

# Corrige BOM em ANO_BO, se houver
# if ("ï»¿ANO_BO" %in% names(raw)) {
#   names(raw)[names(raw) == "ï»¿ANO_BO"] <- "ANO_BO"
# }

# Padroniza colunas de interesse (presentes no dataset)
col_lat   <- if ("LATITUDE"            %in% names(raw)) "LATITUDE" else NA
col_lon   <- if ("LONGITUDE"           %in% names(raw)) "LONGITUDE" else NA
col_deleg <- if ("NOME_DELEGACIA"      %in% names(raw)) "NOME_DELEGACIA" else
  if ("DELEGACIA_NOME"      %in% names(raw)) "DELEGACIA_NOME" else NA
col_ano   <- if ("ANO_BO"              %in% names(raw)) "ANO_BO" else NA
col_numbo <- if ("NUM_BO"              %in% names(raw)) "NUM_BO" else NA
col_rubr  <- if ("RUBRICA"             %in% names(raw)) "RUBRICA" else NA
col_stat  <- if ("FLAG_STATUS"         %in% names(raw)) "FLAG_STATUS" else
  if ("STATUS"              %in% names(raw)) "STATUS" else NA

# Garante ANO_BO inteiro
if (!is.na(col_ano)) {
  raw[[col_ano]] <- suppressWarnings(as.integer(raw[[col_ano]]))
}

# Remove registros sem coordenadas válidas
dat <- raw %>%
  filter(
    !is.na(.data[[col_lat]])  & is.finite(suppressWarnings(as.numeric(.data[[col_lat]]))),
    !is.na(.data[[col_lon]])  & is.finite(suppressWarnings(as.numeric(.data[[col_lon]])))
  )

# Remove duplicidades por NOME_DELEGACIA/DELEGACIA_NOME + ANO_BO + NUM_BO
dup_keys <- c(na.omit(c(col_deleg, col_ano, col_numbo)))
if (length(dup_keys) == 3) {
  dat <- dat %>% distinct(across(all_of(dup_keys)), .keep_all = TRUE)
}

# Faixa de anos para o slider (inteiro)
yr_min <- if (!is.na(col_ano)) suppressWarnings(min(dat[[col_ano]], na.rm = TRUE)) else 2010
yr_max <- if (!is.na(col_ano)) suppressWarnings(max(dat[[col_ano]], na.rm = TRUE)) else 2025
if (!is.finite(yr_min) || !is.finite(yr_max)) { yr_min <- 2010; yr_max <- 2025 }

# Opções para filtros
rubrica_choices <- if (!is.na(col_rubr)) sort(unique(na.omit(dat[[col_rubr]]))) else character(0)
status_choices  <- if (!is.na(col_stat)) sort(unique(na.omit(dat[[col_stat]]))) else character(0)

# Campos para o popup (mostra só os que existirem)
cols_popup <- c(
  "NUMERO_BOLETIM", "NUM_BO", "ANO_BO", "RUBRICA", "STATUS", "FLAG_STATUS",
  "DATAOCORRENCIA", "HORAOCORRENCIA", "LOGRADOURO", "BAIRRO",
  "DELEGACIA_NOME", "NOME_DELEGACIA"
)
cols_popup <- cols_popup[cols_popup %in% names(dat)]

# ---- UI ----
ui <- fluidPage(
  titlePanel("Ocorrências Policiais no Estado de São Paulo entre os anos de 2013 e 2019 (Fonte: SSP-SP)"),
  div(class = "subtitle", "Autor: Rodrigo A. Batista"),
  sidebarLayout(
    sidebarPanel(
      sliderInput(
        inputId = "ano_range",
        label   = "Ano do BO:",
        min     = yr_min,
        max     = yr_max,
        value   = c(yr_min, yr_max),
        step    = 1,
        round   = TRUE,
        sep     = ""
      ),
      if (length(rubrica_choices)) {
        selectizeInput(
          "rubrica",
          "RUBRICA (tipo de crime):",
          choices  = rubrica_choices,
          multiple = TRUE,
          options  = list(placeholder = "Selecione um ou mais tipos…")
        )
      },
      if (length(status_choices)) {
        selectizeInput(
          "flagstatus",
          "FLAG_STATUS / STATUS:",
          choices  = status_choices,
          multiple = TRUE,
          options  = list(placeholder = "Consumado / Tentado…")
        )
      },
      checkboxInput("cluster_on", "Agrupar marcadores (clustering)", value = TRUE),
      width = 3
    ),
    mainPanel(
      leafletOutput("map", height = 700)
    )
  )
)

# ---- SERVER ----
server <- function(input, output, session) {
  
  # Dados filtrados por ano, rubrica e status
  filtered <- reactive({
    d <- dat
    
    if (!is.na(col_ano)) {
      d <- d %>% filter(.data[[col_ano]] >= input$ano_range[1],
                        .data[[col_ano]] <= input$ano_range[2])
    }
    if (!is.na(col_rubr) && length(input$rubrica)) {
      d <- d %>% filter(.data[[col_rubr]] %in% input$rubrica)
    }
    if (!is.na(col_stat) && length(input$flagstatus)) {
      d <- d %>% filter(.data[[col_stat]] %in% input$flagstatus)
    }
    d
  })
  
  # Paleta dinâmica por RUBRICA (apenas as selecionadas/visíveis)
  rubrica_palette <- reactive({
    d <- filtered()
    if (is.na(col_rubr) || !nrow(d)) return(NULL)
    
    # Domínio: rubricas atualmente visíveis (se nada selecionado, usa as do filtro)
    domain <- sort(unique(na.omit(d[[col_rubr]])))
    
    # Gera vetor de cores suficientemente grande e estável
    base_cols <- brewer.pal(8, "Set2")
    if (length(domain) <= length(base_cols)) {
      cols <- base_cols[seq_along(domain)]
    } else {
      cols <- colorRampPalette(base_cols)(length(domain))
    }
    
    leaflet::colorFactor(palette = cols, domain = domain, ordered = TRUE)
  })
  
  # Mapa base
  output$map <- renderLeaflet({
    leaflet() %>%
      addProviderTiles(providers$CartoDB.Positron) %>%
      setView(lng = -51.2, lat = -30.0, zoom = 6)
  })
  
  # Atualiza pontos, cores e legenda
  observe({
    d <- filtered()
    pal <- rubrica_palette()
    
    leafletProxy("map") %>%
      clearMarkers() %>%
      clearMarkerClusters() %>%
      clearControls()
    
    if (!nrow(d) || is.null(pal)) return(invisible(NULL))
    
    lng <- suppressWarnings(as.numeric(d[[col_lon]]))
    lat <- suppressWarnings(as.numeric(d[[col_lat]]))
    
    # Popup
    popup_html <- apply(d[, cols_popup, drop = FALSE], 1, function(r) {
      linhas <- mapply(function(k, v) {
        if (is.na(v) || v == "") return(NULL)
        paste0("<b>", htmltools::htmlEscape(k), ":</b> ",
               htmltools::htmlEscape(as.character(v)))
      }, names(r), r, SIMPLIFY = FALSE)
      paste(linhas[!vapply(linhas, is.null, logical(1))], collapse = "<br/>")
    })
    
    # Adiciona marcadores coloridos por RUBRICA, com ou sem clustering
    if (isTRUE(input$cluster_on)) {
      leafletProxy("map") %>%
        addCircleMarkers(
          lng = lng, lat = lat,
          radius = 5, stroke = FALSE, fillOpacity = 0.8,
          color = pal(d[[col_rubr]]),
          popup = popup_html,
          clusterOptions = markerClusterOptions(spiderfyOnMaxZoom = TRUE)
        )
    } else {
      leafletProxy("map") %>%
        addCircleMarkers(
          lng = lng, lat = lat,
          radius = 5, stroke = FALSE, fillOpacity = 0.8,
          color = pal(d[[col_rubr]]),
          popup = popup_html
        )
    }
    
    # Legenda dinâmica: só mostra se houver até 5 rubricas visíveis
    domain_now <- sort(unique(na.omit(d[[col_rubr]])))
    if (length(domain_now) > 0 && length(domain_now) <= 5) {
      leafletProxy("map") %>%
        addLegend(position = "bottomright",
                  pal = pal, values = domain_now,
                  title = "RUBRICA",
                  opacity = 1)
    }
  })
}

shinyApp(ui, server)

# Executar em outro terminal
# shiny::runApp("app.R", launch.browser = TRUE)
