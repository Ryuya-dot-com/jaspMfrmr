.ratingFixedAnchors <- function(options, input) {
  if (!isTRUE(options$useAnchors)) return(NULL)
  text <- options$anchorCells
  if (!length(text) || !nzchar(trimws(text)))
    .quitAnalysis(gettext("Paste a tab-separated table with the headers Facet, Level and Anchor."))
  anchors <- tryCatch(.ratingWeightCells(text), error = function(e)
    .quitAnalysis(gettext("Paste a tab-separated table with the headers Facet, Level and Anchor.")))
  headers <- c("Facet", "Level", "Anchor")
  if (length(names(anchors)) != 3L || !setequal(names(anchors), headers) || !nrow(anchors))
    .quitAnalysis(gettext("Paste a tab-separated table with the headers Facet, Level and Anchor."))
  anchors <- anchors[headers]
  anchors$Level <- trimws(anchors$Level)
  anchors$Anchor <- suppressWarnings(as.numeric(anchors$Anchor))
  personKey <- if ("Person" %in% input$facets) input$person else "Person"
  anchors$Facet[anchors$Facet == input$person] <- personKey
  if (any(anchors$Facet == personKey) && !identical(options$estimationMethod, "JML"))
    .quitAnalysis(gettext("Select ordinary JML with RSM or PCM to fix a person or script ability."))
  allowed <- c(input$facets, personKey)
  if (length(setdiff(anchors$Facet, allowed)))
    .quitAnalysis(gettextf("Use a model facet name from this scoring sheet: %s.", paste(allowed, collapse = ", ")))
  if (anyNA(anchors$Level) || any(!nzchar(anchors$Level)) || any(!is.finite(anchors$Anchor)))
    .quitAnalysis(gettext("Every anchor needs a level ID and a finite location in logits."))
  if (anyDuplicated(anchors[c("Facet", "Level")]))
    .quitAnalysis(gettext("Enter each facet and level only once in the anchor table."))
  anchors
}

.ratingPanelLinks <- function(input, options) {
  if (!length(input$rater) || !length(input$response))
    stop(gettext("Assign a rater ID and an essay or recording ID to list work scored by both panels."), call. = FALSE)
  panels <- .ratingPanelMembers(options$panelA, options$panelB)
  a <- panels$a
  b <- panels$b

  d <- .ratingAuditData(input)
  used <- stats::complete.cases(d[c(input$person, input$facets, input$score)])
  id <- d[[input$rater]]
  selected <- used & id %in% c(a, b)
  unknown <- setdiff(c(a, b), id[used])
  if (length(unknown))
    stop(gettextf("No usable rating for: %s.", paste(unknown, collapse = ", ")), call. = FALSE)
  rows <- unique(data.frame(person = d[[input$person]][selected], work = d[[input$response]][selected],
                            rater = id[selected]))
  missingID <- anyNA(rows$work)
  rows <- rows[!is.na(rows$work), , drop = FALSE]
  # A local performance label may be reused by different persons.
  key <- paste(match(rows$person, unique(rows$person)), match(rows$work, unique(rows$work)), sep = ":")
  shared <- intersect(key[rows$rater %in% a], key[rows$rater %in% b])
  first <- match(shared, key)
  raters <- split(rows$rater, key)
  panel <- function(members) {
    vapply(raters[shared], function(x) paste(sort(intersect(x, members)), collapse = ", "), character(1L),
           USE.NAMES = FALSE)
  }
  list(rows = data.frame(person = rows$person[first], work = rows$work[first], A = panel(a), B = panel(b)),
       missingID = missingID)
}

.ratingShowPanelLinks <- function(jaspResults, input, options, deps) {
  title <- gettext("Essays or recordings scored by both panels")
  links <- tryCatch(.ratingPanelLinks(input, options), error = identity)
  if (inherits(links, "error")) {
    jaspResults[["panelLinks"]] <- createJaspHtml(title = title, text = htmltools::htmlEscape(conditionMessage(links)),
      dependencies = deps, position = 15)
    return()
  }
  table <- .ratingScaleTable(title, links$rows,
    c(person = gettext("Person"), work = gettext("Essay or recording ID"), A = gettext("Panel A"), B = gettext("Panel B")), deps, 15)
  table$addFootnote(gettextf("The number of essays or recordings scored by both panels is %d. Each row identifies one response from one person, scored by at least one rater in each panel. To fix its ability, supply a reference value.", nrow(links$rows)))
  if (links$missingID)
    table$addFootnote(gettext("Some selected ratings are missing an essay or recording ID. The list includes only confirmed matches. The total is unknown."))
  jaspResults[["panelLinks"]] <- table
}
