# _setup.R — simAFE book
library(psych)
library(EFAtools)
library(EGAnet)
library(lavaan)
library(ggplot2)
library(corrplot)
library(kableExtra)
library(patchwork)
library(dplyr)

# Couleurs
col_bleu   <- "#185fa5"
col_vert   <- "#27ae60"
col_rouge  <- "#c0392b"
col_orange <- "#f39c12"
col_violet <- "#8e44ad"
col_gris   <- "#7f8c8d"

# Thème ggplot
theme_afe <- function(base_size=12) {
  theme_minimal(base_size=base_size) +
  theme(
    plot.title    = element_text(face="bold", color="#1a1a2e"),
    plot.subtitle = element_text(color="#555"),
    panel.grid.minor = element_blank(),
    legend.position  = "bottom"
  )
}

# Helper kable
afe_kable <- function(df, cap=NULL, digits=3, ...) {
  kable(df, caption=cap, booktabs=TRUE, digits=digits, ...) |>
    kable_styling(bootstrap_options=c("striped","hover","condensed"),
                  full_width=FALSE, font_size=12)
}
