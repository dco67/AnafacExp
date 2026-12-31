# ============================================================
# simAFE — Analyse Factorielle Exploratoire
# global.R — packages, fonctions utilitaires, exemples
# ============================================================

library(shiny)
library(bslib)
library(psych)
library(EFAtools)
library(DT)
library(ggplot2)
library(plotly)
library(corrplot)
library(reshape2)
library(dplyr)
library(haven)
library(readxl)
library(GPArotation)   # rotations
library(EGAnet)        # EGA
library(parameters)
library(patchwork)
library(EFAfactors)  # EFAsim.data()    # indices d'ajustement
library(shinycssloaders)

# ── Couleurs ────────────────────────────────────────────────
col_bleu   <- "#185fa5"
col_vert   <- "#27ae60"
col_rouge  <- "#c0392b"
col_orange <- "#f39c12"
col_violet <- "#8e44ad"
col_gris   <- "#7f8c8d"

# ── Opérateur null-coalesce ─────────────────────────────────
`%||%` <- function(x, y) if (is.null(x) || length(x)==0) y else x

# ── Fonction helper tableau DT ───────────────────────────────
afe_kable <- function(df, digits=3, ...) {
  datatable(
    round(df, digits),
    rownames = TRUE,
    options  = list(pageLength=15, scrollX=TRUE,
                    searching=FALSE, dom="tip"),
    ...
  )
}

# ── Thème ggplot ─────────────────────────────────────────────
theme_afe <- function(base_size=12) {
  theme_minimal(base_size=base_size) +
  theme(
    plot.title    = element_text(face="bold", size=base_size+1,
                                 color="#1a1a2e"),
    plot.subtitle = element_text(color="#555", size=base_size-1),
    axis.title    = element_text(size=base_size-1),
    panel.grid.minor = element_blank(),
    legend.position  = "bottom"
  )
}

# ============================================================
# EXEMPLES RÉELS
# ============================================================
exemples_afe <- list(

  bfi = list(
    nom  = "BFI — Big Five Inventory (psych)",
    desc = "2800 répondants, 25 items mesurant les 5 grandes dimensions de la personnalité : Névrosisme, Extraversion, Ouverture, Agréabilité, Conscienciosité.",
    variables = "25 items (N1–N5, E1–E5, O1–O5, A1–A5, C1–C5) — échelle de Likert 1–6",
    question  = "Les 25 items se regroupent-ils en 5 facteurs cohérents avec le modèle théorique des Big Five ?",
    attendu   = "5 facteurs bien définis, loadings > 0.40 sur le facteur attendu, < 0.30 sur les autres.",
    taille    = "N = 2800, p = 25 variables",
    ref       = "Revelle, W. (2024). psych: Procedures for Psychological, Psychometric, and Personality Research.",
    charger   = function() {
      data(bfi, package="psych")
      # Garder uniquement les 25 items (retirer age, education, gender)
      vars <- c(paste0("N",1:5), paste0("E",1:5), paste0("O",1:5),
                paste0("A",1:5), paste0("C",1:5))
      df <- bfi[, vars]
      df <- df[complete.cases(df), ]
      df
    }
  ),

  ability = list(
    nom  = "Aptitudes cognitives (psych)",
    desc = "1525 participants, 16 tests d'aptitudes cognitives mesurant le raisonnement, la mémoire, la vitesse et la rotation mentale.",
    variables = "16 tests d'aptitudes : reason.4, letter.7, matrix.45, rotate.3, etc.",
    question  = "Combien de facteurs sous-jacents expliquent la structure des aptitudes cognitives ? Un facteur général (g) émerge-t-il ?",
    attendu   = "2 à 4 facteurs : intelligence fluide, cristallisée, vitesse de traitement, rotation spatiale.",
    taille    = "N = 1525, p = 16 variables",
    ref       = "Revelle, W. (2024). psych package.",
    charger   = function() {
      data(ability, package="psych")
      df <- as.data.frame(ability)
      df[complete.cases(df), ]
    }
  ),

  holzinger = list(
    nom  = "Holzinger & Swineford (psych)",
    desc = "301 élèves de 7e et 8e année, 9 tests mentaux. Jeu de données classique en psychométrie, utilisé depuis 1939 pour illustrer l'AFE.",
    variables = "9 tests : vitesse visuelle (x1–x3), cubiques (x4–x6), papier (x7–x9)",
    question  = "Les 9 tests reflètent-ils 1 facteur général ou plusieurs facteurs spécifiques ?",
    attendu   = "3 facteurs correspondant aux 3 groupes de tests, avec possiblement un facteur g transversal.",
    taille    = "N = 301, p = 9 variables",
    ref       = "Holzinger & Swineford (1939). A study in factor analysis. University of Chicago Press.",
    charger   = function() {
      data(HolzingerSwineford1939, package="lavaan")
      vars <- paste0("x", 1:9)
      df <- HolzingerSwineford1939[, vars]
      df[complete.cases(df), ]
    }
  ),

  sapa = list(
    nom  = "SAPA — Personnalité & Aptitudes (psych)",
    desc = "Extrait de l'étude SAPA (Synthetic Aperture Personality Assessment). 11 variables de personnalité et d'aptitude sur 1000 participants.",
    variables = "11 variables mixtes personnalité + aptitude",
    question  = "Quelle structure factorielle sous-tend la co-variation entre personnalité et aptitude ?",
    attendu   = "2-3 facteurs distincts séparant personnalité et aptitude.",
    taille    = "N = 1000, p = 11 variables",
    ref       = "Revelle et al. (2016). SAPA project.",
    charger   = function() {
      data(sapa, package="psych")
      df <- as.data.frame(sapa)
      df <- df[, sapply(df, is.numeric)]
      df[complete.cases(df), ]
    }
  ),

  wisc = list(
    nom  = "WISC — Intelligence enfants (simulé)",
    desc = "Données simulées inspirées de la structure du WISC (Wechsler Intelligence Scale for Children). 10 sous-tests mesurant l'intelligence verbale et non verbale.",
    variables = "10 sous-tests : Vocabulaire, Similitudes, Information, Compréhension (verbal) + Cubes, Matrices, Puzzles, Symboles, Code, Barrage (non verbal)",
    question  = "Les 10 sous-tests reflètent-ils 2 facteurs (verbal/non verbal) ou une structure plus fine ?",
    attendu   = "2 facteurs principaux avec possible facteur g. Loadings > 0.50 sur le facteur attendu.",
    taille    = "N = 500, p = 10 variables (simulé)",
    ref       = "Données simulées à titre pédagogique. Coulombe (2025).",
    charger   = function() {
      set.seed(2025)
      n <- 500
      # Facteur général g
      g <- rnorm(n)
      # Facteur verbal
      fv <- rnorm(n)
      # Facteur non verbal
      fnv <- rnorm(n)
      df <- data.frame(
        Vocabulaire  = 0.65*g + 0.55*fv  + rnorm(n,0,0.5),
        Similitudes  = 0.60*g + 0.58*fv  + rnorm(n,0,0.5),
        Information  = 0.62*g + 0.50*fv  + rnorm(n,0,0.5),
        Comprehension= 0.55*g + 0.52*fv  + rnorm(n,0,0.5),
        Cubes        = 0.58*g + 0.60*fnv + rnorm(n,0,0.5),
        Matrices     = 0.62*g + 0.65*fnv + rnorm(n,0,0.5),
        Puzzles      = 0.55*g + 0.58*fnv + rnorm(n,0,0.5),
        Symboles     = 0.45*g + 0.62*fnv + rnorm(n,0,0.5),
        Code         = 0.40*g + 0.55*fnv + rnorm(n,0,0.5),
        Barrage      = 0.38*g + 0.50*fnv + rnorm(n,0,0.5)
      )
      df
    }
  )
)

# ============================================================
# FONCTIONS D'ANALYSE
# ============================================================

# ── KMO et Bartlett ─────────────────────────────────────────
calc_adequation <- function(df) {
  R <- cor(df, use="complete.obs")
  list(
    kmo     = psych::KMO(R),
    bartlett= psych::cortest.bartlett(R, n=nrow(df)),
    det     = det(R),
    R       = R
  )
}

# ── Détermination du nombre de facteurs ─────────────────────
calc_nfactors <- function(df, nmax=NULL) {
  n   <- nrow(df)
  p   <- ncol(df)
  if (is.null(nmax)) nmax <- min(p-1, 10)
  R   <- cor(df, use="complete.obs")
  vp  <- eigen(R)$values

  # Analyse parallèle (psych)
  pa  <- tryCatch(
    psych::fa.parallel(df, n.iter=100, plot=FALSE, fm="pa", fa="fa"),
    error=function(e) NULL)

  # MAP test (psych)
  map_res <- tryCatch(
    psych::vss(R, n=min(nmax,8), rotate="varimax", fm="pa", plot=FALSE),
    error=function(e) NULL)

  list(vp=vp, pa=pa, map=map_res, nmax=nmax, p=p, n=n)
}

# ── AFE principale ───────────────────────────────────────────
run_afe <- function(df, nfact, method="pa", rotation="oblimin",
                    scores=TRUE) {
  tryCatch(
    psych::fa(df, nfactors=nfact, fm=method, rotate=rotation,
              scores=scores, missing=TRUE),
    error=function(e) {
      message("Erreur AFE : ", e$message); NULL
    })
}

# ── ACP pour comparaison ─────────────────────────────────────
run_acp <- function(df, ncomp=NULL) {
  p <- ncol(df)
  if (is.null(ncomp)) ncomp <- p
  tryCatch(
    psych::principal(df, nfactors=ncomp, rotate="none"),
    error=function(e) NULL)
}

# ── Formatage des loadings ───────────────────────────────────
format_loadings <- function(res_fa, seuil=0.30) {
  lam <- as.data.frame(unclass(res_fa$loadings))
  # Supprimer les loadings sous le seuil (remplacer par "")
  lam_fmt <- lam
  lam_fmt[] <- lapply(lam, function(x) {
    ifelse(abs(x) < seuil, NA_real_, round(x, 3))
  })
  lam_fmt
}
