# ==============================================================================
# cv95_stack.R -- "Districts at 95%+ coverage, by country and month" (Explorer > Charts)
# Same chart as the AFRO-Dash IM overview (im_cv95_stack_gg): one column per campaign month, one
# named box per country, coloured by the share of its monitored districts that reached 95% coverage
# or more (children found vaccinated / children present, per district); best at the bottom.
# Auto-sourced by Shiny (R/ folder).   Author: Gorgui Ba Toure
# ==============================================================================

IM_CV95_COL <- list(green = "#3D8B6E", gold = "#E3B23C", red = "#B83B5E", ink = "#1A2637", grey = "#66737A")

# text sizes of the dashboard charts (the same 1.4 scale as AFRO-Dash)
im_tsz <- function(x) x * (1 + 0.4 * pmin(1, 10 / x))

# Month names are always English (the computer's language must not change them: "nov.", "juil.")
im_mon  <- function(d) paste(month.abb[as.integer(format(d, "%m"))], format(d, "%Y"))
im_monf <- function(d) paste(month.name[as.integer(format(d, "%m"))], format(d, "%Y"))

# Upper-case first letters, small words in lower case; CAR written in full
im_nice_name <- function(x) {
  x <- as.character(x)
  vapply(x, function(s) {
    if (is.na(s)) return(NA_character_)
    if (toupper(trimws(s)) == "CAR") return("Central African Republic")
    s2 <- gsub("\\b([a-z])", "\\U\\1", tolower(s), perl = TRUE)
    gsub("(?<= )(Of|The|And|De|Du|Des)(?= )", "\\L\\1", s2, perl = TRUE)
  }, character(1), USE.NAMES = FALSE)
}

# Short names for the small boxes (the full name stays in the hover text): DRC, CAR, Tanzania
im_short_country <- function(x) {
  x <- as.character(x); k <- tolower(trimws(x))
  ifelse(is.na(x), x,
    ifelse(k %in% c("drc", "dr congo", "democratic republic of the congo", "democratic republic of congo"), "DRC",
    ifelse(k %in% c("car", "central african republic"), "CAR",
    ifelse(grepl("tanzania", k), "Tanzania", x))))
}

# One row per country and campaign month: districts monitored and districts at 95%+ coverage.
# `df` is the filtered IM data (u5_present, u5_fm, country, province, district and a campaign date).
im_cv95_country_month <- function(df, date_col) {
  if (is.null(df) || !nrow(df) || is.na(date_col) || !date_col %in% names(df)) return(NULL)
  if (!all(c("country", "u5_present", "u5_fm") %in% names(df))) return(NULL)
  uid <- intersect(c("country", "province", "district"), names(df))
  d <- data.frame(country = as.character(df$country),
                  cam_date = suppressWarnings(as.Date(df[[date_col]])),
                  present = suppressWarnings(as.numeric(df$u5_present)),
                  fm = suppressWarnings(as.numeric(df$u5_fm)),
                  district_id = do.call(paste, c(as.list(df[uid]), list(sep = "|"))),
                  stringsAsFactors = FALSE)
  d <- d[!is.na(d$country) & nzchar(d$country) & !is.na(d$cam_date), , drop = FALSE]
  if (!nrow(d)) return(NULL)
  d$period_key <- format(d$cam_date, "%Y%m")
  per_dist <- stats::aggregate(cbind(present, fm) ~ country + period_key + district_id, data = d,
                               FUN = function(v) sum(v, na.rm = TRUE), na.action = stats::na.pass)
  per_dist$dist_cv <- per_dist$fm / pmax(per_dist$present, 1)
  per_dist$n_one   <- 1
  per_dist$hit95   <- as.numeric(per_dist$dist_cv >= 0.95)
  per_dist$missed  <- pmax(per_dist$present - per_dist$fm, 0)
  out <- stats::aggregate(cbind(n_dist = n_one, n_cv95 = hit95, missed = missed) ~ country + period_key,
                          data = per_dist, FUN = sum)
  out$prop_cv95 <- out$n_cv95 / out$n_dist
  out[order(out$period_key, out$country), , drop = FALSE]
}

im_cv95_stack_data <- function(tbl) {
  if (is.null(tbl) || !nrow(tbl)) return(NULL)
  d <- tbl
  d$mdate <- as.Date(paste0(d$period_key, "01"), format = "%Y%m%d")
  d <- d[!is.na(d$mdate) & !is.na(d$prop_cv95), , drop = FALSE]
  if (!nrow(d)) return(NULL)
  months <- seq(min(d$mdate), max(d$mdate), by = "month")
  d$mlab <- factor(im_mon(d$mdate), levels = im_mon(months))
  d$share <- round(100 * d$prop_cv95)
  d$band <- factor(ifelse(d$share >= 95, "95% or more", ifelse(d$share >= 80, "80 to 94%", "Below 80%")),
                   levels = c("95% or more", "80 to 94%", "Below 80%"))
  d$cname <- im_nice_name(d$country)
  d <- d[order(d$mlab, -d$share, d$cname), , drop = FALSE]
  d$k <- stats::ave(seq_len(nrow(d)), d$mlab, FUN = seq_along)
  d$name <- paste0(vapply(im_short_country(d$cname), function(x) paste(strwrap(x, 13), collapse = "\n"), character(1)),
                   "\n", d$share, "%")
  d$tip <- paste0(d$cname, " | ", im_monf(d$mdate), "\n", d$share,
                  "% of districts at 95% coverage or more\n(", d$n_cv95, " of ", d$n_dist, " districts)")
  d
}

im_cv95_stack_gg <- function(tbl) {
  K <- IM_CV95_COL
  d <- im_cv95_stack_data(tbl); if (is.null(d)) return(NULL)
  cnt <- as.data.frame(table(mlab = d$mlab), stringsAsFactors = FALSE)
  cnt$mlab <- factor(cnt$mlab, levels = levels(d$mlab)); cnt$nc <- cnt$Freq; cnt <- cnt[cnt$Freq > 0, , drop = FALSE]   # no "0 countries" over a month without a campaign
  fills <- c("95% or more" = K$green, "80 to 94%" = K$gold, "Below 80%" = K$red)
  ggplot2::ggplot(d, ggplot2::aes(mlab, k, fill = band, text = tip)) +
    ggplot2::geom_tile(width = 0.94, height = 0.92) +
    ggplot2::geom_text(ggplot2::aes(label = name, colour = band == "80 to 94%"), size = im_tsz(2.35),
                       lineheight = 0.88, fontface = "bold", show.legend = FALSE) +
    ggplot2::geom_text(data = cnt, ggplot2::aes(mlab, nc + 0.9, label = paste0(nc, ifelse(nc == 1, " country", " countries"))),
                       inherit.aes = FALSE, size = im_tsz(3), colour = K$grey) +
    ggplot2::scale_colour_manual(values = c("TRUE" = K$ink, "FALSE" = "white"), guide = "none") +
    ggplot2::scale_fill_manual(values = fills, drop = FALSE, name = NULL) +
    ggplot2::scale_x_discrete(drop = FALSE) +
    ggplot2::scale_y_continuous(breaks = NULL, expand = ggplot2::expansion(add = c(0.3, 0.8))) +
    ggplot2::labs(x = NULL, y = NULL) +
    ggplot2::theme_minimal(base_size = im_tsz(11)) +
    ggplot2::theme(
      axis.text.x = ggplot2::element_text(colour = K$ink, size = im_tsz(10), face = "bold"),
      panel.grid = ggplot2::element_blank(), legend.position = "none",
      plot.margin = ggplot2::margin(10, 14, 8, 10),
      plot.background = ggplot2::element_rect(fill = "white", colour = NA))
}

im_cv95_stack_height <- function(tbl) {
  d <- im_cv95_stack_data(tbl)
  if (is.null(d)) return(360)
  round(max(4, 0.52 * max(table(d$mlab)) + 2.2) * 85)
}

# Main reason children were missed in ONE country and campaign month (reason columns r_non_fm_*), or NULL
im_top_reason <- function(df, date_col, country, period_key) {
  rc <- grep("^r_non_fm_|^r_non_", names(df), value = TRUE)
  rc <- rc[vapply(df[rc], is.numeric, logical(1))]
  if (!length(rc)) return(NULL)
  m <- as.character(df$country) == country & format(suppressWarnings(as.Date(df[[date_col]])), "%Y%m") == period_key
  m[is.na(m)] <- FALSE
  if (!any(m)) return(NULL)
  tot <- colSums(df[m, rc, drop = FALSE], na.rm = TRUE)
  tot <- tot[tot > 0]
  if (!length(tot)) return(NULL)
  top <- sub("^r_non_fm_|^r_non_", "", names(which.max(tot)))
  k <- tolower(top)
  lab <- if (grepl("vaccinated", k) && grepl("routine", k)) "already vaccinated (routine)"
         else if (grepl("vaccinated", k)) "already vaccinated"
         else if (k == "absent") "child absent"
         else if (grepl("^refus", k)) "refusal"
         else gsub("_", " ", top)
  lab
}

# Plain-language reading of the chart: what is fine, what needs review, and where to look.
# Built from the same country-month table as the chart, so it always agrees with the boxes.
im_cv95_narrative <- function(df, date_col, tbl, heading = TRUE) {
  d <- im_cv95_stack_data(tbl); if (is.null(d)) return(NULL)
  fmt <- function(x) format(round(x), big.mark = ",", scientific = FALSE)
  n <- nrow(d); n95 <- sum(d$band == "95% or more"); nmid <- sum(d$band == "80 to 94%"); nlow <- sum(d$band == "Below 80%")
  pc <- function(k) paste0(round(100 * k / max(n, 1)), "%")
  span <- paste(unique(im_mon(range(d$mdate))), collapse = " to ")
  line <- function(r) {
    why <- im_top_reason(df, date_col, r$country, r$period_key)
    shiny::tags$li(shiny::tags$b(paste0(r$cname, ", ", im_mon(r$mdate), ": ", r$share, "%")),
      paste0(" of districts reached 95% (", r$n_cv95, " of ", r$n_dist, "); ", r$n_dist - r$n_cv95, " district",
             ifelse(r$n_dist - r$n_cv95 == 1, "", "s"), " below target, about ", fmt(r$missed), " children missed",
             if (!is.null(why)) paste0("; main reason: ", why) else "",
             if (r$n_dist < 5) paste0(" (only ", r$n_dist, " district", ifelse(r$n_dist == 1, "", "s"), " monitored: read with care)") else "", "."))
  }
  low <- d[d$band == "Below 80%", , drop = FALSE]
  low <- low[order(-as.numeric(low$mdate), low$share), , drop = FALSE]
  items <- lapply(seq_len(min(nrow(low), 8)), function(i) line(low[i, , drop = FALSE]))
  last_m <- max(d$mdate); lm <- d[d$mdate == last_m, , drop = FALSE]
  lm_txt <- paste0("In the latest month (", im_mon(last_m), ") ", nrow(lm), " ", ifelse(nrow(lm) == 1, "country was", "countries were"),
                   " monitored: ", sum(lm$band == "95% or more"), " at 95% or more, ", sum(lm$band == "80 to 94%"), " between 80 and 94%, ",
                   sum(lm$band == "Below 80%"), " below 80%.")
  mid <- d[d$band == "80 to 94%" & d$mdate == last_m, , drop = FALSE]
  shiny::div(class = "im-narr", style = "margin:8px 14px 4px;padding:10px 14px;border-left:4px solid #B83B5E;background:#faf6f7;border-radius:8px;font-size:.88rem;color:#2b3a4a;",
    if (heading) shiny::tags$p(style = "margin:0 0 6px;font-weight:700;color:#1A2637;", "What to review"),
    shiny::tags$p(style = "margin:0 0 6px;",
      paste0("Each box is a country in a campaign month, coloured by the share of its monitored districts that reached 95% coverage. From ", span,
             " there were ", n, " country-months with IM results: ", n95, " (", pc(n95), ") at 95% or more, ", nmid, " (", pc(nmid),
             ") close to target (80 to 94%) and ", nlow, " (", pc(nlow), ") below 80%. ", lm_txt)),
    if (nlow > 0) shiny::tagList(
      shiny::tags$p(style = "margin:6px 0 2px;font-weight:600;",
        paste0("Review first: below 80% (most recent first", if (nlow > 8) paste0("; ", 8, " of ", nlow, " shown, hover the red boxes for the rest") else "", ")")),
      shiny::tags$ul(style = "margin:0 0 6px;padding-left:20px;", items))
    else shiny::tags$p(style = "margin:6px 0;", "No country-month is below 80%: nothing urgent to review."),
    if (nrow(mid) > 0) shiny::tags$p(style = "margin:0 0 6px;",
      paste0("Watch in ", im_mon(last_m), " (80 to 94%): ", paste0(mid$cname, " ", mid$share, "%", collapse = ", "), ".")),
    shiny::tags$p(style = "margin:0;color:#5b6675;font-size:.82rem;",
      "How to review: open the Explore tab (Records), filter the country and campaign month, and sort by children missed to find the districts below 95%; the Charts sub-tab shows the boxes and the reasons chart shows why children were missed. A box built on very few districts can swing widely (hover to see the district counts), and the latest month may still be incomplete."))
}

# The three bands, as a one-line key above the chart
im_cv95_legend <- function() {
  K <- IM_CV95_COL
  sw <- function(col, txt) shiny::tags$span(style = "display:inline-flex;align-items:center;gap:6px;margin-right:16px;",
    shiny::tags$span(style = paste0("display:inline-block;width:12px;height:12px;border-radius:3px;background:", col, ";")), txt)
  shiny::div(class = "px-3 pt-2", style = "font-size:.82rem;color:#4a5a6a;",
    "Share of the monitored districts of each country that reached 95% coverage:  ",
    sw(K$green, "95% or more"), sw(K$gold, "80 to 94%"), sw(K$red, "Below 80%"))
}
