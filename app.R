# ============================================================
# simAFE — Analyse Factorielle Exploratoire & ACP
# app.R
# ============================================================
source("global.R")

# ============================================================
# UI
# ============================================================
ui <- page_navbar(
  title = "simAFE",
  theme = bs_theme(
    bootswatch = "flatly",
    primary    = "#185fa5"
  ),
  lang = "fr",

  # ── CSS ───────────────────────────────────────────────────
  header = tags$head(tags$style(HTML("
    .badge-acp { background:#185fa5;color:white;padding:2px 8px;
                 border-radius:12px;font-size:0.8rem;font-weight:600; }
    .badge-afe { background:#8e44ad;color:white;padding:2px 8px;
                 border-radius:12px;font-size:0.8rem;font-weight:600; }
    .card { margin-bottom:0.6rem; }
    .loading-flag { color:#888;font-style:italic;font-size:0.85rem; }
  "))),

  # ======================================================
  # INTRODUCTION
  # ======================================================
  nav_panel(
    "📖 Introduction",
    div(
      class = "container-fluid py-3", style = "max-width:960px;",
      navset_pill(
        # ── Qu'est-ce que l'AFE ? ────────────────────────
        # ── Qu'est-ce que l'AFE ? ────────────────────────
        nav_panel(
          "Qu'est-ce que l'AFE ?",
          br(),
          h4("Découvrir la structure cachée des données"),
          p(
            "Lorsque plusieurs variables sont corrélées entre elles, elles peuvent ",
            "refléter un nombre plus petit de dimensions communes. ",
            "L'analyse factorielle exploratoire (AFE) cherche à identifier ces ",
            tags$strong("facteurs latents"),
            " : des dimensions qui ne sont pas observées directement, mais qui ",
            "peuvent expliquer les relations entre les variables mesurées."
          ),
          div(
            style = paste0(
              "background:#f0f7ff;",
              "border-left:4px solid #185fa5;",
              "padding:0.9rem 1rem;",
              "border-radius:0 8px 8px 0;",
              "margin:1rem 0;"
            ),
            tags$strong("Question centrale : "),
            tags$em(
              "Combien de dimensions sous-jacentes sont nécessaires pour ",
              "résumer et comprendre la structure des variables observées ?"
            )
          ),
          p(
            "Par exemple, plusieurs questions d'un questionnaire peuvent mesurer ",
            "une même dimension psychologique. L'AFE permet d'examiner si certains ",
            "items se regroupent effectivement autour de facteurs communs, sans ",
            "imposer au départ une structure complètement définie."
          ),
          h4("AFE et ACP : deux objectifs différents"),
          p(
            "L'AFE et l'analyse en composantes principales (ACP) peuvent toutes ",
            "deux réduire un grand nombre de variables à quelques dimensions, mais ",
            "elles ne répondent pas exactement à la même question."
          ),
          fluidRow(
            column(
              6,
              div(
                style = paste0(
                  "background:#f0f7ff;",
                  "border:2px solid #185fa5;",
                  "border-radius:10px;",
                  "padding:1rem;",
                  "height:100%;"
                ),
                div(
                  style = "text-align:center;margin-bottom:0.6rem;",
                  tags$span(
                    class = "badge-acp",
                    style = "font-size:1rem;padding:4px 14px;",
                    "ACP"
                  )
                ),
                tags$h5(
                  style = "color:#185fa5;text-align:center;",
                  "Résumer les variables"
                ),
                tags$ul(
                  style = "font-size:0.95rem;padding-left:1.2rem;",
                  tags$li(
                    strong("Objectif : "),
                    "résumer l'information contenue dans plusieurs variables."
                  ),
                  tags$li(
                    strong("Dimensions obtenues : "),
                    "des composantes construites à partir des variables observées."
                  ),
                  tags$li(
                    strong("Variance considérée : "),
                    "la variance totale des variables."
                  ),
                  tags$li(
                    strong("Usage fréquent : "),
                    "réduction du nombre de variables et synthèse des données."
                  )
                )
              )
            ),
            column(
              6,
              div(
                style = paste0(
                  "background:#f8f0ff;",
                  "border:2px solid #8e44ad;",
                  "border-radius:10px;",
                  "padding:1rem;",
                  "height:100%;"
                ),
                div(
                  style = "text-align:center;margin-bottom:0.6rem;",
                  tags$span(
                    class = "badge-afe",
                    style = "font-size:1rem;padding:4px 14px;",
                    "AFE"
                  )
                ),
                tags$h5(
                  style = "color:#8e44ad;text-align:center;",
                  "Comprendre les dimensions communes"
                ),
                tags$ul(
                  style = "font-size:0.95rem;padding-left:1.2rem;",
                  tags$li(
                    strong("Objectif : "),
                    "identifier les facteurs communs qui structurent les variables."
                  ),
                  tags$li(
                    strong("Dimensions obtenues : "),
                    "des facteurs latents interprétés comme des construits sous-jacents."
                  ),
                  tags$li(
                    strong("Variance considérée : "),
                    "la variance partagée entre les variables."
                  ),
                  tags$li(
                    strong("Usage fréquent : "),
                    "étude de construits, questionnaires et structures de mesure."
                  )
                )
              )
            )
          ),
          br(),
          div(
            style = paste0(
              "background:#fff8e1;",
              "border-left:4px solid #f39c12;",
              "padding:0.8rem 1rem;",
              "border-radius:0 8px 8px 0;"
            ),
            tags$strong("À retenir : "),
            "l'ACP cherche surtout à ",
            tags$strong("résumer"),
            " les variables, tandis que l'AFE cherche surtout à ",
            tags$strong("comprendre les dimensions communes"),
            " qui peuvent expliquer leurs relations. Les deux méthodes peuvent ",
            "donc produire des solutions différentes."
          )
        ),

        # ── Le modèle factoriel ───────────────────────────
        nav_panel(
          "Modèle factoriel",
          br(),
          h4("Comment un facteur explique-t-il une variable ?"),
          p(
            "Dans une analyse factorielle, chaque variable observée est considérée ",
            "comme le résultat de deux sources de variation : une partie qu'elle ",
            "partage avec les autres variables et une partie qui lui est propre."
          ),
          div(
            style = paste0(
              "background:#f8f9fa;",
              "border-radius:8px;",
              "padding:1rem 1.2rem;",
              "font-size:1rem;",
              "text-align:center;",
              "margin:1rem 0;"
            ),
            div(
              style = "font-size:1.15rem;margin-bottom:0.5rem;",
              tags$strong(
                "Variable observée = partie commune + partie unique"
              )
            ),
            span(
              style = "color:#555;",
              "Les facteurs expliquent la partie commune; le reste correspond ",
              "à ce qui est propre à la variable."
            )
          ),
          p(
            "La formulation mathématique du modèle exprime la même idée :"
          ),
          div(
            style = paste0(
              "background:#f0f7ff;",
              "border-left:4px solid #185fa5;",
              "padding:0.9rem 1rem;",
              "border-radius:0 8px 8px 0;",
              "font-size:1.05rem;",
              "text-align:center;",
              "margin:0.8rem 0 1.2rem 0;"
            ),
            tags$strong(
              "Xᵢ = λᵢ₁F₁ + λᵢ₂F₂ + ... + λᵢₘFₘ + εᵢ"
            )
          ),
          h5("Les quatre notions à retenir"),
          tags$table(
            class = "table table-bordered",
            style = "font-size:0.95rem;",
            tags$thead(
              tags$tr(
                tags$th("Notion"),
                tags$th("Ce qu'elle signifie")
              )
            ),
            tags$tbody(
              tags$tr(
                tags$td(
                  tags$strong("Facteur")
                ),
                tags$td(
                  "Dimension latente commune à plusieurs variables. ",
                  "Elle n'est pas observée directement."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("Loading")
                ),
                tags$td(
                  "Indique dans quelle mesure une variable est liée à un facteur. ",
                  "Plus sa valeur absolue est élevée, plus la variable contribue ",
                  "à définir ce facteur."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("Communalité (h²)")
                ),
                tags$td(
                  "Part de la variance d'une variable expliquée par l'ensemble ",
                  "des facteurs communs retenus."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("Unicité (u²)")
                ),
                tags$td(
                  "Part de la variance qui n'est pas expliquée par les facteurs ",
                  "communs. Pour des variables standardisées, elle correspond ",
                  "à 1 − h²."
                )
              )
            )
          ),
          div(
            style = paste0(
              "background:#f0f7ee;",
              "border-left:4px solid #27ae60;",
              "padding:0.8rem 1rem;",
              "border-radius:0 8px 8px 0;",
              "margin:1rem 0;"
            ),
            tags$strong("Lecture pratique : "),
            "une variable présentant un loading élevé sur un facteur et une ",
            "communalité suffisante est généralement bien représentée par la ",
            "solution factorielle. Une faible communalité indique au contraire ",
            "que les facteurs retenus expliquent peu cette variable."
          ),
          h4("Pourquoi faire une rotation ?"),
          p(
            "Une première solution factorielle n'est pas toujours facile à ",
            "interpréter. La rotation cherche à obtenir une structure plus claire, ",
            "dans laquelle les variables sont fortement associées à certains ",
            "facteurs et faiblement associées aux autres."
          ),
          p(
            "La rotation ne sert donc pas à créer de nouveaux facteurs, mais à ",
            tags$strong("rendre la solution plus interprétable"),
            "."
          ),
          fluidRow(
            column(
              6,
              div(
                style = paste0(
                  "background:#f0f7ff;",
                  "padding:0.9rem 1rem;",
                  "border-radius:8px;",
                  "height:100%;"
                ),
                tags$h5(
                  style = "color:#185fa5;",
                  "Rotations orthogonales"
                ),
                p(
                  style = "font-size:0.95rem;",
                  "Elles imposent que les facteurs demeurent non corrélés."
                ),
                tags$ul(
                  style = "font-size:0.95rem;",
                  tags$li(
                    strong("Varimax : "),
                    "la plus courante de cette famille."
                  ),
                  tags$li(
                    "Utile lorsque l'on souhaite explicitement conserver ",
                    "des facteurs indépendants."
                  )
                )
              )
            ),
            column(
              6,
              div(
                style = paste0(
                  "background:#f8f0ff;",
                  "padding:0.9rem 1rem;",
                  "border-radius:8px;",
                  "height:100%;"
                ),
                tags$h5(
                  style = "color:#8e44ad;",
                  "Rotations obliques"
                ),
                p(
                  style = "font-size:0.95rem;",
                  "Elles permettent aux facteurs d'être corrélés."
                ),
                tags$ul(
                  style = "font-size:0.95rem;",
                  tags$li(
                    strong("Oblimin : "),
                    "choix courant pour une solution oblique."
                  ),
                  tags$li(
                    "Souvent appropriées lorsque les dimensions étudiées peuvent ",
                    "raisonnablement être liées entre elles."
                  )
                )
              )
            )
          ),
          br(),
          div(
            style = paste0(
              "background:#fff8e1;",
              "border-left:4px solid #f39c12;",
              "padding:0.8rem 1rem;",
              "border-radius:0 8px 8px 0;"
            ),
            tags$strong("À retenir : "),
            "en sciences humaines et sociales, il est fréquent que les construits ",
            "soient corrélés. Une rotation oblique constitue donc souvent un point ",
            "de départ raisonnable. Le choix final doit toutefois dépendre de la ",
            "question de recherche et de la structure observée."
          )
        ),

        # ── Méthodes d'extraction ─────────────────────────
        # ── Extraction et décision ─────────────────────────
        nav_panel(
          "Extraction & Décision",
          br(),
          h4("Deux décisions différentes"),
          p(
            "Une AFE demande notamment de répondre à deux questions : ",
            tags$strong("comment estimer les facteurs"),
            " et ",
            tags$strong("combien de facteurs retenir"),
            ". Ces décisions sont liées, mais elles ne doivent pas être confondues."
          ),

          # ==================================================
          # 1. Méthode d'extraction
          # ==================================================

          h4("1. Comment extraire les facteurs ?"),
          p(
            "La méthode d'extraction détermine comment la solution factorielle ",
            "est estimée à partir des relations observées entre les variables. ",
            "Plusieurs méthodes existent; dans la plupart des exercices, il n'est ",
            "pas nécessaire de les maîtriser toutes."
          ),
          tags$table(
            class = "table table-bordered",
            style = "font-size:0.95rem;",
            tags$thead(
              tags$tr(
                tags$th("Méthode"),
                tags$th("Quand l'utiliser ?"),
                tags$th("À retenir")
              )
            ),
            tags$tbody(
              tags$tr(
                tags$td(
                  tags$strong("Axes principaux")
                ),
                tags$td(
                  "Bon choix général lorsqu'on cherche surtout à découvrir ",
                  "la structure factorielle."
                ),
                tags$td(
                  "Méthode souple qui ne repose pas sur l'hypothèse de ",
                  "normalité multivariée."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("Maximum de vraisemblance")
                ),
                tags$td(
                  "Utile lorsque les conditions distributionnelles sont ",
                  "raisonnables et que l'on souhaite disposer d'indices ",
                  "d'ajustement supplémentaires."
                ),
                tags$td(
                  "Repose davantage sur l'hypothèse de normalité multivariée."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("Moindres carrés non pondérés")
                ),
                tags$td(
                  "Alternative lorsque l'on souhaite une méthode relativement ",
                  "peu exigeante sur le plan distributionnel."
                ),
                tags$td(
                  "Peut être utile lorsque les conditions du maximum de ",
                  "vraisemblance sont moins plausibles."
                )
              )
            )
          ),
          div(
            style = paste0(
              "background:#f0f7ff;",
              "border-left:4px solid #185fa5;",
              "padding:0.8rem 1rem;",
              "border-radius:0 8px 8px 0;",
              "margin:1rem 0;"
            ),
            tags$strong("Dans simAFE : "),
            "les noms techniques des méthodes apparaissent dans les contrôles ",
            "de l'analyse, mais l'essentiel est de comprendre le principe du ",
            "choix. Pour une première exploration, la méthode des axes principaux ",
            "constitue un point de départ raisonnable."
          ),

          # ==================================================
          # 2. Nombre de facteurs
          # ==================================================

          h4("2. Combien de facteurs retenir ?"),
          p(
            "Il n'existe généralement pas un seul indicateur capable de donner ",
            "à lui seul le nombre exact de facteurs. La décision repose plutôt ",
            "sur la convergence de plusieurs informations statistiques et sur ",
            "l'interprétabilité de la solution."
          ),
          tags$table(
            class = "table table-bordered",
            style = "font-size:0.95rem;",
            tags$thead(
              tags$tr(
                tags$th("Critère"),
                tags$th("Question posée"),
                tags$th("Rôle dans la décision")
              )
            ),
            tags$tbody(
              tags$tr(
                tags$td(
                  tags$strong("Analyse parallèle")
                ),
                tags$td(
                  "Les dimensions observées sont-elles plus importantes que ",
                  "celles obtenues avec des données aléatoires ?"
                ),
                tags$td(
                  "Critère particulièrement utile pour guider la décision."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("Scree plot")
                ),
                tags$td(
                  "À partir de quel point les valeurs propres diminuent-elles ",
                  "beaucoup plus lentement ?"
                ),
                tags$td(
                  "Permet d'examiner visuellement le « coude » de la courbe."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("Test MAP")
                ),
                tags$td(
                  "Combien de dimensions faut-il conserver pour réduire au ",
                  "minimum les corrélations partielles résiduelles ?"
                ),
                tags$td(
                  "Fournit un second critère statistique utile."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("Règle de Kaiser")
                ),
                tags$td(
                  "Combien de valeurs propres sont supérieures à 1 ?"
                ),
                tags$td(
                  "Repère simple, mais qui tend parfois à retenir trop de facteurs."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("EGA")
                ),
                tags$td(
                  "Quelle organisation dimensionnelle apparaît lorsque les ",
                  "variables sont étudiées comme un réseau ?"
                ),
                tags$td(
                  "Information complémentaire fondée sur une approche différente."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("Interprétabilité")
                ),
                tags$td(
                  "Les facteurs retenus forment-ils des dimensions cohérentes ",
                  "et compréhensibles ?"
                ),
                tags$td(
                  "Étape indispensable : une solution statistique doit aussi ",
                  "avoir un sens substantiel."
                )
              )
            )
          ),
          div(
            style = paste0(
              "background:#f0f7ee;",
              "border-left:4px solid #27ae60;",
              "padding:0.9rem 1rem;",
              "border-radius:0 8px 8px 0;",
              "margin-top:1rem;"
            ),
            tags$strong("Démarche recommandée : "),
            "accordez une attention particulière à l'analyse parallèle, puis ",
            "comparez son résultat au scree plot et au test MAP. Utilisez les ",
            "autres critères comme informations complémentaires et vérifiez ",
            "toujours que la solution retenue demeure interprétable."
          ),
          br(),
          div(
            style = paste0(
              "background:#fff8e1;",
              "border-left:4px solid #f39c12;",
              "padding:0.8rem 1rem;",
              "border-radius:0 8px 8px 0;"
            ),
            tags$strong("À retenir : "),
            "si les critères ne proposent pas exactement le même nombre de ",
            "facteurs, ce n'est pas nécessairement une erreur. Cette divergence ",
            "fait partie du raisonnement : comparez les solutions plausibles et ",
            "retenez celle qui combine le mieux les indications statistiques et ",
            "une interprétation cohérente."
          )
        ),

        # ── Guide ─────────────────────────────────────────
        # ── Guide ─────────────────────────────────────────
        nav_panel(
          "Guide d'utilisation",
          br(),
          h4("Démarche recommandée dans simAFE"),
          p(
            "L'analyse factorielle exploratoire se construit progressivement. ",
            "Il est préférable de vérifier d'abord si les données se prêtent à ",
            "une analyse factorielle, puis de déterminer le nombre de facteurs ",
            "avant d'interpréter la solution obtenue."
          ),
          tags$ol(
            style = "font-size:0.95rem;line-height:1.8;",
            tags$li(
              strong("⚙️ Préparer les données — "),
              "Choisissez un jeu de données fourni avec l'application, simulez ",
              "des données ou importez votre propre fichier."
            ),
            tags$li(
              strong("📊 Vérifier l'adéquation — "),
              "Examinez les corrélations, l'indice KMO et le test de Bartlett ",
              "pour déterminer si la structure des données justifie une AFE."
            ),
            tags$li(
              strong("🔢 Choisir le nombre de facteurs — "),
              "Comparez l'analyse parallèle, le scree plot, le test MAP et les ",
              "autres indications disponibles plutôt que de vous fier à un seul critère."
            ),
            tags$li(
              strong("🔬 Estimer la solution factorielle — "),
              "Choisissez une méthode d'extraction et une rotation, puis examinez ",
              "la solution obtenue."
            ),
            tags$li(
              strong("🔎 Interpréter les facteurs — "),
              "Repérez les variables qui définissent chaque facteur, examinez ",
              "les loadings et les communalités, puis donnez un sens aux dimensions."
            ),
            tags$li(
              strong("🔁 Comparer au besoin avec l'ACP — "),
              "Observez ce qui change lorsque l'objectif est de résumer toute la ",
              "variance plutôt que de modéliser les dimensions communes."
            ),
            tags$li(
              strong("✅ Examiner la cohérence des facteurs — "),
              "Utilisez les indices de fiabilité comme information complémentaire ",
              "lorsqu'un ensemble de variables semble définir un même facteur."
            )
          ),
          div(
            style = paste0(
              "background:#f0f7ff;",
              "border-left:4px solid #185fa5;",
              "padding:0.9rem 1rem;",
              "border-radius:0 8px 8px 0;",
              "margin:1rem 0;"
            ),
            tags$strong("Le fil conducteur : "),
            "ne cherchez pas simplement à obtenir une solution qui « fonctionne ». ",
            "À chaque étape, demandez-vous si les résultats soutiennent une ",
            "structure factorielle qui soit à la fois statistiquement raisonnable ",
            "et substantiellement interprétable."
          ),
          h4("Comment lire les loadings ?"),
          p(
            "Un loading indique la force de l'association entre une variable et ",
            "un facteur. Sa valeur absolue est généralement la plus utile pour ",
            "juger de l'intensité de cette association; son signe indique son sens."
          ),
          tags$table(
            class = "table table-bordered",
            style = "font-size:0.95rem;",
            tags$thead(
              tags$tr(
                tags$th("Repère"),
                tags$th("Lecture possible")
              )
            ),
            tags$tbody(
              tags$tr(
                tags$td(
                  tags$strong("|loading| ≥ 0,50")
                ),
                tags$td(
                  "Association relativement forte avec le facteur."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("|loading| de 0,30 à 0,49")
                ),
                tags$td(
                  "Association modérée qui peut être substantiellement utile."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("|loading| < 0,30")
                ),
                tags$td(
                  "Association relativement faible avec ce facteur."
                )
              ),
              tags$tr(
                tags$td(
                  tags$strong("Loadings sur plusieurs facteurs")
                ),
                tags$td(
                  "La variable peut contribuer à plusieurs dimensions, ce qui ",
                  "peut rendre son interprétation moins nette."
                )
              )
            )
          ),
          div(
            style = paste0(
              "background:#fff8e1;",
              "border-left:4px solid #f39c12;",
              "padding:0.9rem 1rem;",
              "border-radius:0 8px 8px 0;",
              "margin-top:1rem;"
            ),
            tags$strong("Attention aux seuils : "),
            "les valeurs de 0,30 et 0,50 sont des repères pratiques, et non des ",
            "frontières universelles entre une bonne et une mauvaise variable. ",
            "L'interprétation dépend aussi de la taille de l'échantillon, du ",
            "domaine étudié, de la communalité, des autres loadings et de la ",
            "cohérence générale du facteur."
          )
        )
      )
    )
  ),

  # ======================================================
  # PARAMÈTRES
  # ======================================================
  nav_panel(
    "⚙️ Paramètres",
    div(
      class = "container-fluid py-3",
      fluidRow(
        # Source des données
        column(
          4,
          card(
            card_header("📂 Source des données"),
            radioButtons("source_afe", NULL,
              choices = c(
                "Exemple réel" = "exemple",
                "Données simulées" = "sim",
                "Fichier" = "upload"
              ),
              selected = "exemple"
            )
          ),

          # Sélection exemple
          conditionalPanel(
            "input.source_afe == 'exemple'",
            card(
              card_header("📊 Exemple"),
              selectInput("exemple_afe", NULL,
                choices = list(
                  "── Personnalité ──" = list(
                    "BFI — Big Five Inventory" = "bfi",
                    "SAPA — Personnalité & Aptitudes" = "sapa"
                  ),
                  "── Aptitudes cognitives ──" = list(
                    "Aptitudes cognitives (psych)"    = "ability",
                    "Holzinger & Swineford (1939)"    = "holzinger",
                    "WISC — Intelligence (simulé)"    = "wisc"
                  )
                ), selected = "bfi"
              ),
              br(),
              actionButton("charger_exemple_afe",
                "▶ Charger l'exemple",
                class = "btn-primary w-100",
                style = "border-radius:20px;"
              )
            )
          ),

          # Simulation
          conditionalPanel(
            "input.source_afe == 'sim'",
            card(
              card_header("🎲 Construire une structure factorielle"),
              numericInput(
                "sim_nfact",
                "Nombre de facteurs :",
                value = 3, min = 1, max = 8, step = 1
              ),
              numericInput(
                "sim_vpf",
                "Variables par facteur :",
                value = 5, min = 3, max = 10, step = 1
              ),
              numericInput(
                "sim_N",
                "Nombre d'observations :",
                value = 300, min = 50, max = 2000, step = 50
              ),
              selectInput(
                "sim_distri",
                "Distribution des données :",
                choices = c(
                  "Normale" = "normal",
                  "Bêta" = "beta"
                ),
                selected = "normal"
              ),
              sliderInput(
                "sim_fc",
                "Force du lien principal avec le facteur :",
                min = 0.30, max = 0.90,
                value = 0.60, step = 0.05
              ),
              sliderInput(
                "sim_cl",
                "Association avec les autres facteurs :",
                min = 0.00, max = 0.40,
                value = 0.10, step = 0.05
              ),
              numericInput(
                "sim_seed",
                "Graine de simulation :",
                value = as.integer(Sys.time()) %% 9999,
                min = 1, max = 9999
              ),
              div(
                style = "margin-bottom:8px;",
                tags$strong("Scénarios proposés :"),
                br(),
                actionButton(
                  "preset_bfi",
                  "🧠 Personnalité (5 facteurs)",
                  class = "btn-sm btn-outline-primary m-1"
                ),
                actionButton(
                  "preset_cogn",
                  "⚡ Aptitudes (3 facteurs)",
                  class = "btn-sm btn-outline-success m-1"
                ),
                actionButton(
                  "preset_cl",
                  "⚠️ Structure moins nette",
                  class = "btn-sm btn-outline-warning m-1"
                )
              ),
              br(),
              actionButton(
                "generer_sim_afe",
                "▶ Générer les données",
                class = "btn-primary w-100",
                style = "border-radius:20px;"
              )
            )
          ),

          # Upload fichier
          conditionalPanel(
            "input.source_afe == 'upload'",
            card(
              card_header("📁 Importer un fichier"),
              fileInput("fichier_afe", NULL,
                accept = c(".csv", ".sav", ".dta", ".xlsx", ".xls")
              ),
              checkboxInput("header_afe", "Première ligne = noms", TRUE),
              radioButtons("sep_afe", "Séparateur (CSV) :",
                choices = c(
                  "Virgule" = ",", "Point-virgule" = ";",
                  "Tabulation" = "\t"
                ),
                selected = ",", inline = TRUE
              )
            )
          )
        ),

        # Description de l'exemple
        column(
          8,
          card(
            card_header("ℹ️ Description"),
            card_body(
              uiOutput("info_source_afe")
            )
          )
        )
      ),
    )
  ),

  # ======================================================
  # DONNÉES
  # ======================================================
  nav_panel(
    "📊 Données",
    div(
      class = "container-fluid py-3",
      uiOutput("donnees_afe_ui")
    )
  ),

  # ======================================================
  # EXAMENS PRÉLIMINAIRES
  # ======================================================
  nav_panel(
    "🔍 Préliminaires",
    div(
      class = "container-fluid py-3",
      navset_card_tab(
        nav_panel(
          "Adéquation des données",
          br(),
          uiOutput("adequation_ui")
        ),
        nav_panel(
          "Nombre de facteurs",
          br(),
          uiOutput("nfactors_ui")
        )
      )
    )
  ),

  # ======================================================
  # ANALYSE
  # ======================================================
  nav_panel(
    "🔬 Analyse",
    layout_sidebar(
      sidebar = sidebar(
        width = 280,
        open = TRUE,
        tags$h5("Définir la solution"),
        numericInput(
          "n_factors_afe",
          "Nombre de facteurs à examiner :",
          value = 2,
          min = 1,
          max = 15,
          step = 1
        ),
        selectInput(
          "method_afe",
          "Méthode d'extraction :",
          choices = list(
            "Analyse factorielle" = list(
              "Axes principaux" = "pa",
              "Maximum de vraisemblance" = "ml",
              "Moindres carrés non pondérés" = "uls",
              "Moindres carrés pondérés" = "wls"
            ),
            "Comparaison avec l'ACP" = list(
              "Composantes principales" = "pca"
            )
          ),
          selected = "pa"
        ),
        conditionalPanel(
          "input.method_afe != 'pca'",
          selectInput(
            "rotation_afe",
            "Rotation :",
            choices = list(
              "Facteurs pouvant être corrélés" = list(
                "Oblimin" = "oblimin",
                "Promax" = "promax",
                "Quartimin" = "quartimin",
                "Geomin" = "geominQ"
              ),
              "Facteurs non corrélés" = list(
                "Varimax" = "varimax",
                "Quartimax" = "quartimax",
                "Equamax" = "equamax",
                "Geomin orthogonale" = "geominT"
              ),
              "Sans rotation" = list(
                "Aucune rotation" = "none"
              )
            ),
            selected = "oblimin"
          )
        ),
        sliderInput(
          "seuil_loading",
          "Afficher les associations à partir de :",
          min = 0.10,
          max = 0.50,
          value = 0.30,
          step = 0.05
        ),
        div(
          style = paste0(
            "background:#f0f7ff;",
            "border-left:3px solid #185fa5;",
            "padding:0.7rem 0.8rem;",
            "border-radius:0 6px 6px 0;",
            "margin-top:0.5rem;",
            "font-size:0.92rem;"
          ),
          tags$strong("Repère : "),
          "le seuil d'affichage aide à lire la solution; il ne détermine pas ",
          "à lui seul si une variable appartient ou non à un facteur."
        ),
        hr(),
        actionButton(
          "lancer_afe",
          "▶ Estimer la solution",
          class = "btn-primary w-100",
          style = "border-radius:20px;"
        )
      ),
      div(
        class = "py-2",
        uiOutput("analyse_afe_ui")
      )
    )
  ),

  # ======================================================
  # ACP vs AFE
  # ======================================================
  nav_panel(
    "🔁 ACP vs AFE",
    div(
      class = "container-fluid py-3",
      uiOutput("comparaison_ui")
    )
  ),

  # ======================================================
  # FIABILITÉ
  # ======================================================
  nav_panel(
    "✅ Fiabilité",
    div(
      class = "container-fluid py-3",
      uiOutput("fiabilite_ui")
    )
  ),

  # ======================================================
  # SYNTAXE
  # ======================================================
  nav_panel(
  "📄 Rapport",

  div(
    class = "container-fluid py-3",

    navset_card_tab(

      nav_panel(
        "Rapport de l'analyse",

        div(
          style = "max-width:750px;margin:0 auto;",

          card(
            card_header("📥 Rapport de l'analyse"),

            div(
              style = "padding:0.5rem 0.5rem 0;",

              p(
                style = "font-size:0.95rem;",
                "Le rapport rassemble les principaux résultats de la solution ",
                "actuellement estimée afin de conserver une trace structurée ",
                "de votre démarche d'analyse."
              ),

              div(
                style = paste0(
                  "background:#f0f7ff;",
                  "border-left:4px solid #185fa5;",
                  "padding:0.8rem 1rem;",
                  "border-radius:0 8px 8px 0;",
                  "margin:1rem 0;",
                  "font-size:0.95rem;"
                ),

                tags$strong("Le rapport peut notamment inclure :"),

                tags$ul(
                  style = "margin:8px 0 0 0;",

                  tags$li(
                    "l'adéquation des données à l'analyse factorielle;"
                  ),

                  tags$li(
                    "les critères utilisés pour examiner le nombre de facteurs;"
                  ),

                  tags$li(
                    "les loadings et les communalités;"
                  ),

                  tags$li(
                    "la variance représentée et les relations entre facteurs;"
                  ),

                  tags$li(
                    "les graphiques utiles à l'interprétation;"
                  ),

                  tags$li(
                    "les indices d'ajustement lorsque la méthode du maximum ",
                    "de vraisemblance est utilisée;"
                  ),

                  tags$li(
                    "les éléments permettant de discuter la structure et ",
                    "l'interprétabilité de la solution."
                  )
                )
              ),

              div(
                style = paste0(
                  "background:#fff8e1;",
                  "border-left:4px solid #f39c12;",
                  "padding:0.8rem 1rem;",
                  "border-radius:0 8px 8px 0;",
                  "margin-bottom:1rem;",
                  "font-size:0.95rem;"
                ),

                tags$strong("Attention : "),

                "le rapport documente les résultats obtenus; il ne remplace ",
                "pas le jugement nécessaire pour choisir et interpréter une ",
                "solution factorielle."
              ),

              div(
                style = "text-align:center;margin:1.2rem 0;",

                downloadButton(
                  "dl_rapport_afe",
                  "📥 Générer et télécharger le rapport",
                  class = "btn-primary btn-lg",
                  style = "border-radius:20px;padding:8px 40px;"
                )
              )
            )
          )
        )
      ),

      nav_panel(
        "Reproduire l'analyse",

        div(
          style = paste0(
            "background:#f0f7ff;",
            "border-left:4px solid #185fa5;",
            "padding:0.8rem 1rem;",
            "border-radius:0 8px 8px 0;",
            "margin-bottom:1rem;",
            "font-size:0.95rem;"
          ),

          tags$strong("De l'application à votre logiciel : "),

          "les commandes ci-dessous reproduisent les principales étapes de ",
          "l'analyse avec les paramètres actuellement choisis dans l'application. ",
          "Elles permettent de poursuivre le travail dans un environnement ",
          "statistique familier."
        ),

        navset_card_tab(

          nav_panel(
            "R — psych",
            br(),

            downloadButton(
              "dl_syntaxe_r",
              "📥 Télécharger (.R)",
              class = "btn-outline-secondary btn-sm"
            ),

            br(),
            br(),

            verbatimTextOutput("syntaxe_r_afe")
          ),

          nav_panel(
            "R — EFAtools",
            br(),
            verbatimTextOutput("syntaxe_efatools")
          ),

          nav_panel(
            "Stata",
            br(),
            verbatimTextOutput("syntaxe_stata_afe")
          ),

          nav_panel(
            "SPSS",
            br(),
            verbatimTextOutput("syntaxe_spss_afe")
          )
        )
      )
    )
  )
),
  # Lien vers le manuel
  nav_spacer(),
  nav_item(tags$head(tags$style(HTML("
  a.lien-manuel { display: inline-block; padding: 8px 20px !important; border: 2px solid #0d6efd !important; border-radius: 8px !important;
    background: #fff !important; color: #0a58ca !important; font-size: 19px; font-weight: 600; line-height: 1.4; white-space: nowrap; text-decoration: none; }
  a.lien-manuel:hover, a.lien-manuel:focus { background: #0d6efd !important; color: #fff !important; }
  @media (max-width: 600px) { a.lien-manuel { padding: 6px 9px !important; font-size: 16px; } }
  li:has(> a.lien-manuel), .nav-item:has(> a.lien-manuel) { margin-left: auto; }
  .navbar a.lien-manuel, .nav a.lien-manuel { padding: 4px 14px !important; font-size: 18px; }
"))),
    tags$a("📖 Manuel", class = "lien-manuel", target = "_blank", rel = "noopener",
      title = "Ouvrir le manuel : Analyse factorielle exploratoire",
      href = "https://dcstats.org/AnafacExp/"))

)

# ============================================================
# SERVER
# ============================================================
server <- function(input, output, session) {
  # ── Réactifs principaux ───────────────────────────────────
  donnees_afe <- reactiveVal(NULL)
  res_afe_obj <- reactiveVal(NULL)
  res_acp_obj <- reactiveVal(NULL)
  source_info <- reactiveVal(list(nom = "", ref = ""))

  # Réactif unique — retourne le bon objet selon la méthode
  res_actif <- reactive({
    if (!is.null(input$method_afe) && input$method_afe == "pca") {
      res_acp_obj()
    } else {
      res_afe_obj()
    }
  })

  # ── Charger exemple ───────────────────────────────────────
  observeEvent(input$charger_exemple_afe, {
    ex <- exemples_afe[[input$exemple_afe]]
    req(!is.null(ex))
    tryCatch(
      {
        df <- ex$charger()
        donnees_afe(df)
        res_afe_obj(NULL)
        res_acp_obj(NULL)
        source_info(list(nom = ex$nom, ref = ex$ref))
        showNotification(
          tagList(
            icon("check-circle"), " ",
            tags$strong(ex$nom), " chargé — ",
            nrow(df), " obs × ", ncol(df), " variables"
          ),
          type = "message", duration = 4
        )
      },
      error = function(e) {
        showNotification(paste("Erreur :", e$message), type = "error")
      }
    )
  })

  # ── Générer données simulées ──────────────────────────────
  observeEvent(input$generer_sim_afe, {
    withProgress(message = "Génération en cours...", value = 0.5, {
      tryCatch(
        {
          set.seed(input$sim_seed)
          data_obj <- EFAsim.data(
            nfact  = input$sim_nfact,
            vpf    = input$sim_vpf,
            N      = input$sim_N,
            distri = input$sim_distri,
            fc     = input$sim_fc,
            cl     = input$sim_cl,
            vis    = FALSE
          )
          # EFAsim.data — extraire les données
          # La fonction retourne un objet dont $simulate contient les données
          df <- tryCatch(
            {
              if (is.data.frame(data_obj)) {
                data_obj
              } else if (!is.null(data_obj$response)) {
                as.data.frame(data_obj$response) # EFAdata — slot principal
              } else if (!is.null(data_obj$items)) {
                as.data.frame(data_obj$items)
              } else if (!is.null(data_obj$data)) {
                as.data.frame(data_obj$data)
              } else {
                all_dfs <- Filter(is.data.frame, as.list(data_obj))
                mats <- Filter(is.matrix, as.list(data_obj))
                if (length(all_dfs) > 0) {
                  all_dfs[[which.max(sapply(all_dfs, nrow))]]
                } else if (length(mats) > 0) {
                  as.data.frame(mats[[which.max(sapply(mats, nrow))]])
                } else {
                  stop("Aucun data.frame trouvé")
                }
              }
            },
            error = function(e) stop(e$message)
          )
          df <- df[, sapply(df, is.numeric), drop = FALSE]
          df <- df[complete.cases(df), ]

          donnees_afe(df)
          res_afe_obj(NULL)
          res_acp_obj(NULL)
          source_info(list(
            nom = sprintf(
              "Simulé — %dF × %d items, N=%d",
              input$sim_nfact, input$sim_vpf, input$sim_N
            ),
            ref = "EFAsim.data() — package EFAfactors"
          ))
          showNotification(
            sprintf(
              "✅ %d obs × %d variables générées",
              nrow(df), ncol(df)
            ),
            type = "message", duration = 4
          )
        },
        error = function(e) {
          showNotification(paste("Erreur :", e$message), type = "error")
        }
      )
    })
  })

  # ── Préréglages simulation ────────────────────────────────
  observeEvent(input$preset_bfi, {
    updateNumericInput(session, "sim_nfact", value = 5)
    updateNumericInput(session, "sim_vpf", value = 5)
    updateNumericInput(session, "sim_N", value = 500)
    updateSliderInput(session, "sim_fc", value = 0.60)
    updateSliderInput(session, "sim_cl", value = 0.10)
  })
  observeEvent(input$preset_cogn, {
    updateNumericInput(session, "sim_nfact", value = 3)
    updateNumericInput(session, "sim_vpf", value = 4)
    updateNumericInput(session, "sim_N", value = 300)
    updateSliderInput(session, "sim_fc", value = 0.70)
    updateSliderInput(session, "sim_cl", value = 0.05)
  })
  observeEvent(input$preset_cl, {
    updateNumericInput(session, "sim_nfact", value = 3)
    updateNumericInput(session, "sim_vpf", value = 5)
    updateNumericInput(session, "sim_N", value = 400)
    updateSliderInput(session, "sim_fc", value = 0.55)
    updateSliderInput(session, "sim_cl", value = 0.35)
  })

  # ── Charger fichier uploadé ───────────────────────────────
  observeEvent(input$fichier_afe, {
    req(input$fichier_afe)
    ext <- tools::file_ext(input$fichier_afe$name)
    tryCatch(
      {
        df <- switch(ext,
          csv = read.csv(input$fichier_afe$datapath,
            sep = input$sep_afe,
            header = input$header_afe,
            stringsAsFactors = FALSE
          ),
          sav = as.data.frame(haven::read_sav(input$fichier_afe$datapath)),
          dta = as.data.frame(haven::read_dta(input$fichier_afe$datapath)),
          xlsx = as.data.frame(readxl::read_excel(input$fichier_afe$datapath)),
          xls = as.data.frame(readxl::read_excel(input$fichier_afe$datapath)),
          stop("Format non supporté")
        )
        # Garder uniquement les colonnes numériques
        df <- df[, sapply(df, is.numeric), drop = FALSE]
        df <- df[complete.cases(df), ]
        donnees_afe(df)
        res_afe_obj(NULL)
        res_acp_obj(NULL)
        source_info(list(nom = input$fichier_afe$name, ref = "Données importées"))
        showNotification(
          paste0(
            nrow(df), " obs × ", ncol(df),
            " variables numériques chargées"
          ),
          type = "message", duration = 4
        )
      },
      error = function(e) {
        showNotification(paste("Erreur import :", e$message), type = "error")
      }
    )
  })

  # ── Lancer l'analyse ──────────────────────────────────────
  observeEvent(input$lancer_afe, {
    df <- donnees_afe()
    req(!is.null(df))
    withProgress(message = "Analyse en cours...", value = 0.3, {
      if (input$method_afe == "pca") {
        # Mode ACP
        res_acp <- run_acp(df, ncomp = input$n_factors_afe)
        res_acp_obj(res_acp)
        res_afe_obj(NULL)
      } else {
        # Mode AFE
        res <- run_afe(df,
          nfact    = input$n_factors_afe,
          method   = input$method_afe,
          rotation = input$rotation_afe
        )
        incProgress(0.4)
        res_afe_obj(res)
        res_acp <- run_acp(df, ncomp = input$n_factors_afe)
        res_acp_obj(res_acp)
      }
      incProgress(0.3)
    })
    if (!is.null(res_afe_obj())) {
      showNotification("✅ Analyse terminée.", type = "message", duration = 3)
    }
  })

  # Relancer si n_factors change
  observeEvent(input$n_factors_afe,
    {
      if (!is.null(donnees_afe()) && !is.null(res_afe_obj())) {
        isolate({
          res <- run_afe(
            donnees_afe(), input$n_factors_afe,
            input$method_afe, input$rotation_afe
          )
          res_afe_obj(res)
          res_acp_obj(run_acp(donnees_afe(), input$n_factors_afe))
        })
      }
    },
    ignoreInit = TRUE
  )

  # ── Description dynamique de la source de données ─────────
  output$info_source_afe <- renderUI({
    req(input$source_afe)

    # ========================================================
    # 1. Exemple réel
    # ========================================================

    if (input$source_afe == "exemple") {
      ex <- exemples_afe[[input$exemple_afe]]
      req(!is.null(ex))

      return(
        div(
          p(
            style = "font-size:0.95rem;",
            ex$desc
          ),
          div(
            style = paste0(
              "background:#f8f9fa;",
              "border-radius:6px;",
              "padding:0.6rem 0.8rem;",
              "margin:6px 0;",
              "font-size:0.92rem;"
            ),
            tags$strong("📋 Variables : "),
            ex$variables
          ),
          div(
            style = paste0(
              "background:#f0f7ff;",
              "border-left:3px solid #185fa5;",
              "padding:0.6rem 0.8rem;",
              "border-radius:0 6px 6px 0;",
              "margin:6px 0;",
              "font-size:0.92rem;"
            ),
            tags$strong("❓ Question : "),
            ex$question
          ),
          div(
            style = paste0(
              "background:#f0f7ee;",
              "border-left:3px solid #27ae60;",
              "padding:0.6rem 0.8rem;",
              "border-radius:0 6px 6px 0;",
              "margin:6px 0;",
              "font-size:0.92rem;"
            ),
            tags$strong("💡 Structure attendue : "),
            ex$attendu
          ),
          div(
            style = "font-size:0.88rem;color:#666;margin-top:6px;",
            tags$strong("Taille : "),
            ex$taille,
            tags$br(),
            tags$em(
              paste0(
                "Réf. : ",
                ex$ref
              )
            )
          )
        )
      )
    }

    # ========================================================
    # 2. Données simulées
    # ========================================================

    if (input$source_afe == "sim") {
      n_factors <- input$sim_nfact %||% 3
      vars_per_factor <- input$sim_vpf %||% 5
      n_obs <- input$sim_N %||% 300
      primary_loading <- input$sim_fc %||% 0.60
      cross_loading <- input$sim_cl %||% 0.10
      distribution <- input$sim_distri %||% "normal"

      total_vars <- n_factors * vars_per_factor

      distribution_label <- if (
        distribution == "normal"
      ) {
        "Normale"
      } else {
        "Bêta"
      }

      structure_text <- if (
        cross_loading <= 0.10 &&
          primary_loading >= 0.60
      ) {
        paste0(
          "Cette configuration devrait produire une structure ",
          "factorielle relativement nette : les variables sont ",
          "fortement associées à leur facteur principal et peu ",
          "associées aux autres facteurs."
        )
      } else if (
        cross_loading >= 0.25
      ) {
        paste0(
          "Cette configuration devrait produire une structure ",
          "moins nette : plusieurs variables pourront être associées ",
          "à plus d'un facteur, ce qui rendra l'interprétation plus ",
          "difficile."
        )
      } else {
        paste0(
          "Cette configuration devrait produire une structure ",
          "factorielle d'une netteté intermédiaire. L'analyse permettra ",
          "d'examiner si les facteurs peuvent être retrouvés clairement."
        )
      }

      current_data <- donnees_afe()
      si <- source_info()

      generated <- !is.null(current_data) &&
        grepl(
          "^Simulé",
          si$nom %||% ""
        )

      return(
        div(
          h5("Scénario actuellement défini"),
          fluidRow(
            column(
              6,
              tags$ul(
                style = "font-size:0.95rem;line-height:1.8;",
                tags$li(
                  strong("Facteurs : "),
                  n_factors
                ),
                tags$li(
                  strong("Variables par facteur : "),
                  vars_per_factor
                ),
                tags$li(
                  strong("Variables totales : "),
                  total_vars
                )
              )
            ),
            column(
              6,
              tags$ul(
                style = "font-size:0.95rem;line-height:1.8;",
                tags$li(
                  strong("Observations : "),
                  n_obs
                ),
                tags$li(
                  strong("Distribution : "),
                  distribution_label
                ),
                tags$li(
                  strong("Lien principal : "),
                  sprintf(
                    "%.2f",
                    primary_loading
                  )
                ),
                tags$li(
                  strong("Association secondaire : "),
                  sprintf(
                    "%.2f",
                    cross_loading
                  )
                )
              )
            )
          ),
          div(
            style = paste0(
              "background:#f0f7ff;",
              "border-left:3px solid #185fa5;",
              "padding:0.7rem 0.9rem;",
              "border-radius:0 6px 6px 0;",
              "margin-top:8px;",
              "font-size:0.95rem;"
            ),
            tags$strong("💡 Ce scénario implique : "),
            structure_text
          ),
          if (generated) {
            div(
              style = paste0(
                "background:#f0f7ee;",
                "border-left:3px solid #27ae60;",
                "padding:0.7rem 0.9rem;",
                "border-radius:0 6px 6px 0;",
                "margin-top:10px;",
                "font-size:0.95rem;"
              ),
              tags$strong("✅ Données générées : "),
              sprintf(
                "%d observations × %d variables.",
                nrow(current_data),
                ncol(current_data)
              ),
              tags$br(),
              "Vous pouvez maintenant poursuivre avec les onglets ",
              tags$strong("Données"),
              ", ",
              tags$strong("Adéquation"),
              " et ",
              tags$strong("Nb facteurs"),
              "."
            )
          }
        )
      )
    }

    # ========================================================
    # 3. Fichier personnel
    # ========================================================

    if (input$source_afe == "upload") {
      current_data <- donnees_afe()
      si <- source_info()

      imported <- !is.null(current_data) &&
        identical(
          si$ref %||% "",
          "Données importées"
        )

      return(
        div(
          p(
            style = "font-size:0.95rem;",
            paste0(
              "Importez un fichier contenant les variables à examiner. ",
              "L'application conservera les variables numériques pour ",
              "l'analyse factorielle."
            )
          ),
          div(
            style = paste0(
              "background:#f8f9fa;",
              "padding:0.7rem 0.9rem;",
              "border-radius:6px;",
              "font-size:0.95rem;"
            ),
            tags$strong("Formats acceptés : "),
            "CSV, SPSS (.sav), Stata (.dta) et Excel (.xlsx ou .xls)."
          ),
          if (imported) {
            div(
              style = paste0(
                "background:#f0f7ee;",
                "border-left:3px solid #27ae60;",
                "padding:0.7rem 0.9rem;",
                "border-radius:0 6px 6px 0;",
                "margin-top:10px;",
                "font-size:0.95rem;"
              ),
              tags$strong("✅ Fichier chargé : "),
              si$nom,
              tags$br(),
              sprintf(
                "%d observations × %d variables numériques retenues.",
                nrow(current_data),
                ncol(current_data)
              )
            )
          } else {
            div(
              style = paste0(
                "background:#fff8e1;",
                "border-left:3px solid #f39c12;",
                "padding:0.7rem 0.9rem;",
                "border-radius:0 6px 6px 0;",
                "margin-top:10px;",
                "font-size:0.95rem;"
              ),
              tags$strong("État actuel : "),
              "aucun fichier n'a encore été chargé."
            )
          }
        )
      )
    }
  })


  # ── Onglet Données ────────────────────────────────────────
  output$donnees_afe_ui <- renderUI({
    df <- donnees_afe()

    if (is.null(df)) {
      return(
        div(
          class = "alert alert-warning",
          "⚠️ Aucune donnée disponible. ",
          "Choisissez d'abord une source dans l'onglet ⚙️ Paramètres."
        )
      )
    }

    si <- source_info()

    tagList(
      div(
        style = paste0(
          "background:#f0f7ff;",
          "border-left:4px solid #185fa5;",
          "padding:0.8rem 1rem;",
          "border-radius:0 8px 8px 0;",
          "margin-bottom:1rem;",
          "font-size:0.95rem;"
        ),
        tags$strong(si$nom),
        tags$span(
          " — ",
          sprintf(
            "%d observations × %d variables",
            nrow(df),
            ncol(df)
          )
        )
      ),
      navset_card_tab(
        nav_panel(
          "Aperçu des données",
          DTOutput("dt_donnees_afe")
        ),
        nav_panel(
          "Statistiques descriptives",
          DTOutput("dt_stats_afe")
        ),
        nav_panel(
          "Relations entre les variables",
          p(
            style = "font-size:0.95rem;color:#555;",
            "La matrice de corrélation permet de repérer les groupes de ",
            "variables qui évoluent ensemble. Une structure de corrélations ",
            "cohérente est une première indication qu'une analyse factorielle ",
            "peut être pertinente."
          ),
          radioButtons(
            "fmt_cormat",
            NULL,
            choices = c(
              "Valeurs + couleurs" = "num",
              "Cercles + valeurs" = "circle"
            ),
            selected = "num",
            inline = TRUE
          ),
          plotOutput(
            "plot_cormat_afe",
            height = 530
          )
        ),
        nav_panel(
          "💾 Exporter",
          div(
            style = "padding:1rem;",
            p(
              style = "font-size:0.95rem;",
              "Téléchargez le jeu de données actuellement utilisé dans ",
              "l'application."
            ),
            radioButtons(
              "export_fmt_afe",
              "Format :",
              choices = c(
                "CSV" = "csv",
                "Stata (.dta)" = "dta",
                "SPSS (.sav)" = "sav"
              ),
              selected = "csv",
              inline = TRUE
            ),
            br(),
            downloadButton(
              "dl_donnees_afe",
              "📥 Télécharger les données",
              class = "btn-primary btn-lg",
              style = "border-radius:20px;"
            )
          )
        )
      )
    )
  })

  output$dt_donnees_afe <- renderDT({
    df <- donnees_afe()
    req(!is.null(df))
    df_show <- df
    num_cols <- sapply(df_show, is.numeric)
    df_show[, num_cols] <- round(df_show[, num_cols], 4)
    datatable(df_show,
      rownames = FALSE,
      options = list(pageLength = 10, scrollX = TRUE)
    )
  })

  output$dt_stats_afe <- renderDT({
    df <- donnees_afe()
    req(!is.null(df))

    desc <- psych::describe(df)

    display_df <- data.frame(
      Variable = rownames(desc),
      N = desc$n,
      Moyenne = desc$mean,
      `Écart-type` = desc$sd,
      Médiane = desc$median,
      Minimum = desc$min,
      Maximum = desc$max,
      Asymétrie = desc$skew,
      Kurtose = desc$kurtosis,
      check.names = FALSE,
      row.names = NULL
    )

    numeric_cols <- vapply(
      display_df,
      is.numeric,
      logical(1)
    )

    display_df[numeric_cols] <- lapply(
      display_df[numeric_cols],
      round,
      digits = 3
    )

    datatable(
      display_df,
      rownames = FALSE,
      options = list(
        pageLength = 15,
        searching = FALSE,
        ordering = TRUE,
        info = FALSE,
        autoWidth = TRUE
      ),
      class = "stripe hover"
    )
  })

  output$plot_cormat_afe <- renderPlot({
    df <- donnees_afe()
    req(!is.null(df))

    R <- cor(
      df,
      use = "complete.obs"
    )

    p <- ncol(R)

    fmt <- input$fmt_cormat %||% "num"

    num_cex <- if (p <= 10) {
      1.0
    } else if (p <= 20) {
      0.85
    } else {
      0.70
    }

    lbl_cex <- if (p <= 10) {
      1.05
    } else if (p <= 20) {
      0.90
    } else {
      0.78
    }

    if (fmt == "num") {
      corrplot::corrplot(
        R,
        method = "color",
        type = "upper",
        order = "hclust",
        tl.cex = lbl_cex,
        tl.col = "black",
        tl.srt = 45,
        col = corrplot::COL2(
          "RdBu",
          200
        ),
        addCoef.col = "black",
        number.cex = num_cex,
        diag = FALSE
      )
    } else {
      corrplot::corrplot.mixed(
        R,
        order = "hclust",
        lower = "circle",
        upper = "number",
        tl.cex = lbl_cex,
        tl.col = "black",
        tl.srt = 45,
        number.cex = num_cex * 1.15,
        lower.col = corrplot::COL2(
          "RdBu",
          200
        ),
        upper.col = corrplot::COL2(
          "RdBu",
          200
        )
      )
    }
  })

  output$dt_cormat_afe <- renderDT({
    df <- donnees_afe()
    req(!is.null(df))
    R <- round(cor(df, use = "complete.obs"), 3)
    datatable(as.data.frame(R),
      rownames = TRUE,
      options = list(pageLength = 8, scrollX = TRUE, searching = FALSE)
    )
  })

  # ── EGA ──────────────────────────────────────────────────
  output$plot_ega_afe <- renderPlot({
    df <- donnees_afe()
    req(!is.null(df))
    withProgress(message = "EGA en cours...", value = 0.4, {
      res_ega <- tryCatch(
        EGAnet::EGA(df, model = "glasso", plot.EGA = FALSE),
        error = function(e) NULL
      )
      req(!is.null(res_ega))
      plot(res_ega)
    })
  })

  output$resume_ega_afe <- renderUI({
    df <- donnees_afe()
    req(!is.null(df))
    res_ega <- tryCatch(
      EGAnet::EGA(df, model = "glasso", plot.EGA = FALSE),
      error = function(e) NULL
    )
    req(!is.null(res_ega))
    n_dim <- length(unique(res_ega$wc))
    div(
      style = "background:#f0f7ee;border-left:3px solid #27ae60;
               padding:0.6rem 1rem;border-radius:0 6px 6px 0;
               margin-top:0.5rem;",
      tags$strong("Résultat EGA : "),
      sprintf("%d dimension(s) détectée(s)", n_dim),
      tags$br(),
      span(
        style = "font-size:0.83rem;color:#555;",
        "Algorithme : GLASSO (Graphical LASSO). ",
        "Chaque communauté du réseau correspond à un facteur potentiel."
      ),
      tags$br(), br(),
      # Tableau des appartenance
      tags$strong("Appartenance des variables :"), br(),
      div(
        style = "font-size:0.83rem;",
        paste(sapply(seq_len(n_dim), function(d) {
          items <- names(res_ega$wc)[res_ega$wc == d]
          sprintf("Dim.%d : %s", d, paste(items, collapse = ", "))
        }), collapse = " | ")
      )
    )
  })

  # ── Comparaison de modèles ────────────────────────────────
  output$compare_modeles_ui <- renderUI({
    df <- donnees_afe()
    req(!is.null(df))
    p <- ncol(df)
    kmax <- min(p - 1, 8)

    withProgress(message = "Comparaison des modèles...", value = 0.2, {
      resultats <- lapply(seq_len(kmax), function(k) {
        tryCatch(
          {
            res_k <- psych::fa(df,
              nfactors = k, fm = "ml",
              rotate = "oblimin", missing = TRUE
            )
            list(
              k = k,
              rmsea = if (!is.null(res_k$RMSEA)) round(res_k$RMSEA[1], 3) else NA,
              cfi = if (!is.null(res_k$CFI)) round(res_k$CFI, 3) else NA,
              bic = if (!is.null(res_k$BIC)) round(res_k$BIC, 1) else NA,
              chi2 = if (!is.null(res_k$STATISTIC)) round(res_k$STATISTIC, 2) else NA,
              df_chi = if (!is.null(res_k$dof)) res_k$dof else NA,
              pval = if (!is.null(res_k$PVAL)) round(res_k$PVAL, 3) else NA,
              var_exp = round(sum(res_k$Vaccounted[2, ]) * 100, 1)
            )
          },
          error = function(e) {
            list(
              k = k, rmsea = NA, cfi = NA, bic = NA,
              chi2 = NA, df_chi = NA, pval = NA, var_exp = NA
            )
          }
        )
      })
      incProgress(0.6)

      df_comp <- do.call(rbind, lapply(resultats, function(x) {
        data.frame(
          k = x$k, RMSEA = x$rmsea, CFI = x$cfi, BIC = x$bic,
          `Var.exp.%` = x$var_exp, check.names = FALSE
        )
      }))

      # Identifier les meilleurs modèles
      best_bic <- if (any(!is.na(df_comp$BIC))) {
        df_comp$k[which.min(df_comp$BIC)]
      } else {
        NA
      }
      best_rmsea <- if (any(!is.na(df_comp$RMSEA))) {
        df_comp$k[df_comp$RMSEA <= 0.05][1]
      } else {
        NA
      }

      tagList(
        div(
          style = paste0(
            "background:#f0f7ff;",
            "border-left:3px solid #185fa5;",
            "padding:0.8rem 1rem;",
            "border-radius:0 6px 6px 0;",
            "margin-bottom:12px;",
            "font-size:0.95rem;"
          ),
          tags$strong("Comment lire cette comparaison : "),
          "les solutions sont ici estimées par maximum de vraisemblance, ",
          "ce qui permet de comparer plusieurs indices d'ajustement.",
          if (!is.na(best_bic)) {
            tagList(
              tags$br(),
              tags$strong("BIC minimal : "),
              sprintf(
                "solution à %d facteur(s).",
                best_bic
              )
            )
          },
          if (!is.na(best_rmsea)) {
            tagList(
              tags$br(),
              tags$strong("Premier RMSEA ≤ 0,05 : "),
              sprintf(
                "solution à %d facteur(s).",
                best_rmsea
              )
            )
          },
          tags$br(),
          tags$br(),
          span(
            style = "color:#555;",
            "Ces résultats constituent des éléments de comparaison, ",
            "et non une décision automatique sur le nombre de facteurs."
          )
        ),
        DTOutput("dt_compare_modeles"),
        br(),
        plotOutput(
          "plot_compare_modeles",
          height = 360
        )
      )
    })
  })

  output$dt_compare_modeles <- renderDT({
    df <- donnees_afe()
    req(!is.null(df))
    kmax <- min(ncol(df) - 1, 8)
    resultats <- lapply(seq_len(kmax), function(k) {
      tryCatch(
        {
          res_k <- psych::fa(df,
            nfactors = k, fm = "ml",
            rotate = "oblimin", missing = TRUE
          )
          data.frame(
            `k (facteurs)` = k,
            RMSEA = if (!is.null(res_k$RMSEA)) round(res_k$RMSEA[1], 3) else NA,
            CFI = if (!is.null(res_k$CFI)) round(res_k$CFI, 3) else NA,
            TLI = if (!is.null(res_k$TLI)) round(res_k$TLI, 3) else NA,
            BIC = if (!is.null(res_k$BIC)) round(res_k$BIC, 1) else NA,
            `Var.exp.%` = round(sum(res_k$Vaccounted[2, ]) * 100, 1),
            check.names = FALSE
          )
        },
        error = function(e) {
          data.frame(
            `k (facteurs)` = k, RMSEA = NA, CFI = NA, TLI = NA,
            BIC = NA, `Var.exp.%` = NA, check.names = FALSE
          )
        }
      )
    })
    df_comp <- do.call(rbind, resultats)
    datatable(df_comp,
      rownames = FALSE,
      options = list(pageLength = 10, searching = FALSE)
    ) |>
      formatStyle("RMSEA",
        backgroundColor = styleInterval(
          c(0.05, 0.08),
          c("#d4edda", "#fff3cd", "#ffd6d6")
        )
      ) |>
      formatStyle("CFI",
        backgroundColor = styleInterval(
          c(0.90, 0.95),
          c("#ffd6d6", "#fff3cd", "#d4edda")
        )
      )
  })

  output$plot_compare_modeles <- renderPlot({
    df <- donnees_afe()
    req(!is.null(df))
    kmax <- min(ncol(df) - 1, 8)
    resultats <- lapply(seq_len(kmax), function(k) {
      tryCatch(
        {
          res_k <- psych::fa(df,
            nfactors = k, fm = "ml",
            rotate = "oblimin", missing = TRUE
          )
          data.frame(
            k = k,
            RMSEA = if (!is.null(res_k$RMSEA)) res_k$RMSEA[1] else NA,
            BIC = if (!is.null(res_k$BIC)) res_k$BIC else NA
          )
        },
        error = function(e) data.frame(k = k, RMSEA = NA, BIC = NA)
      )
    })
    df_p <- do.call(rbind, resultats)

    p1 <- ggplot(
      df_p[!is.na(df_p$RMSEA), ],
      aes(x = k, y = RMSEA)
    ) +
      geom_line(color = col_bleu, linewidth = 1) +
      geom_point(size = 3, color = col_bleu) +
      geom_hline(
        yintercept = 0.05, linetype = "dashed",
        color = col_vert, linewidth = 0.8
      ) +
      geom_hline(
        yintercept = 0.08, linetype = "dashed",
        color = col_orange, linewidth = 0.8
      ) +
      scale_x_continuous(breaks = seq_len(kmax)) +
      labs(
        title = "RMSEA par nombre de facteurs",
        x = "k facteurs", y = "RMSEA"
      ) +
      theme_afe()

    p2 <- ggplot(
      df_p[!is.na(df_p$BIC), ],
      aes(x = k, y = BIC)
    ) +
      geom_line(color = col_violet, linewidth = 1) +
      geom_point(size = 3, color = col_violet) +
      geom_point(
        data = df_p[!is.na(df_p$BIC) &
          df_p$BIC == min(df_p$BIC, na.rm = TRUE), ],
        size = 5, color = col_rouge, shape = 18
      ) +
      scale_x_continuous(breaks = seq_len(kmax)) +
      labs(
        title = "BIC par nombre de facteurs (◆ = minimum)",
        x = "k facteurs", y = "BIC"
      ) +
      theme_afe()

    patchwork::wrap_plots(p1, p2, ncol = 2)
  })

  # ── Onglet Adéquation ─────────────────────────────────────
  # ── Adéquation des données ────────────────────────────────
  output$adequation_ui <- renderUI({
    df <- donnees_afe()

    if (is.null(df)) {
      return(
        div(
          class = "alert alert-warning",
          "⚠️ Chargez d'abord des données dans l'onglet Paramètres."
        )
      )
    }

    adq <- calc_adequation(df)

    # KMO global
    kmo_val <- round(adq$kmo$MSA, 3)

    kmo_qual <- if (kmo_val >= 0.80) {
      "Adéquation favorable"
    } else if (kmo_val >= 0.60) {
      "Adéquation acceptable, à examiner"
    } else {
      "Adéquation faible"
    }

    kmo_col <- if (kmo_val >= 0.80) {
      "#27ae60"
    } else if (kmo_val >= 0.60) {
      "#f39c12"
    } else {
      "#c0392b"
    }

    # Bartlett
    bart_p <- adq$bartlett$p.value
    bart_sig <- bart_p < 0.05

    bart_col <- if (bart_sig) {
      "#27ae60"
    } else {
      "#c0392b"
    }

    # Déterminant
    det_problem <- adq$det <= 0.00001

    # Conclusion intégrée
    conclusion <- if (
      kmo_val >= 0.60 &&
        bart_sig &&
        !det_problem
    ) {
      paste0(
        "Dans l'ensemble, les données présentent une structure de ",
        "corrélations compatible avec la poursuite d'une analyse ",
        "factorielle. Examinez néanmoins les MSA individuels avant ",
        "de passer au choix du nombre de facteurs."
      )
    } else if (
      kmo_val < 0.60 ||
        !bart_sig
    ) {
      paste0(
        "Au moins un indicateur important invite à la prudence. ",
        "Avant de poursuivre, examinez les corrélations et les MSA ",
        "individuels afin de déterminer si certaines variables ",
        "s'intègrent mal à la structure commune."
      )
    } else {
      paste0(
        "L'adéquation générale paraît raisonnable, mais le déterminant ",
        "très faible suggère des relations particulièrement fortes entre ",
        "certaines variables. Il est utile d'examiner cette situation ",
        "avant d'interpréter une solution factorielle."
      )
    }

    tagList(
      div(
        style = paste0(
          "background:#f0f7ff;",
          "border-left:4px solid #185fa5;",
          "padding:0.8rem 1rem;",
          "border-radius:0 8px 8px 0;",
          "margin-bottom:1rem;",
          "font-size:0.95rem;"
        ),
        tags$strong("Question à cette étape : "),
        "les variables partagent-elles suffisamment d'information ",
        "pour qu'une structure factorielle soit plausible ?"
      ),
      fluidRow(
        # KMO
        column(
          4,
          div(
            style = paste0(
              "background:#fff;",
              "border:2px solid ", kmo_col, ";",
              "border-radius:10px;",
              "padding:1rem;",
              "text-align:center;",
              "height:100%;"
            ),
            tags$h5("KMO global"),
            div(
              style = paste0(
                "font-size:2.3rem;",
                "font-weight:700;",
                "color:", kmo_col, ";"
              ),
              kmo_val
            ),
            div(
              style = paste0(
                "font-weight:600;",
                "color:", kmo_col, ";"
              ),
              kmo_qual
            ),
            p(
              style = "font-size:0.92rem;color:#555;margin-top:8px;",
              "Évalue dans quelle mesure les corrélations observées ",
              "peuvent être attribuées à des dimensions communes."
            ),
            div(
              style = "font-size:0.88rem;color:#666;",
              "Un KMO d'au moins 0,60 constitue un repère courant."
            )
          )
        ),

        # Bartlett
        column(
          4,
          div(
            style = paste0(
              "background:#fff;",
              "border:2px solid ", bart_col, ";",
              "border-radius:10px;",
              "padding:1rem;",
              "text-align:center;",
              "height:100%;"
            ),
            tags$h5("Test de Bartlett"),
            div(
              style = paste0(
                "font-size:1.35rem;",
                "font-weight:700;",
                "color:", bart_col, ";"
              ),
              if (bart_sig) {
                "Corrélations détectées"
              } else {
                "Corrélations peu concluantes"
              }
            ),
            div(
              style = "font-size:0.95rem;margin-top:8px;",
              sprintf(
                "χ²(%d) = %.2f",
                adq$bartlett$df,
                adq$bartlett$chisq
              ),
              tags$br(),
              sprintf(
                "p %s",
                if (bart_p < .001) {
                  "< .001"
                } else {
                  paste0(
                    "= ",
                    round(bart_p, 3)
                  )
                }
              )
            ),
            p(
              style = "font-size:0.88rem;color:#666;margin-top:8px;",
              "L'hypothèse nulle suppose l'absence de structure ",
              "corrélationnelle exploitable entre les variables."
            )
          )
        ),

        # Déterminant
        column(
          4,
          div(
            style = paste0(
              "background:#fff;",
              "border:1px solid #dee2e6;",
              "border-radius:10px;",
              "padding:1rem;",
              "text-align:center;",
              "height:100%;"
            ),
            tags$h5("Déterminant de la matrice"),
            div(
              style = paste0(
                "font-size:1.35rem;",
                "font-weight:700;",
                "color:#185fa5;"
              ),
              format(
                round(adq$det, 6),
                scientific = TRUE
              )
            ),
            p(
              style = "font-size:0.92rem;color:#555;margin-top:8px;",
              "Permet notamment de repérer une matrice presque ",
              "singulière, lorsque certaines variables sont très ",
              "fortement redondantes."
            ),
            div(
              style = "font-size:0.88rem;color:#666;",
              if (det_problem) {
                "Valeur très faible : examinez les relations entre variables."
              } else {
                "Aucun signal évident de singularité."
              }
            )
          )
        )
      ),
      br(),
      div(
        style = paste0(
          "background:#f0f7ee;",
          "border-left:4px solid #27ae60;",
          "padding:0.8rem 1rem;",
          "border-radius:0 8px 8px 0;",
          "margin-bottom:1rem;",
          "font-size:0.95rem;"
        ),
        tags$strong("Lecture d'ensemble : "),
        conclusion
      ),
      card(
        card_header("Adéquation de chaque variable"),
        p(
          style = "font-size:0.95rem;color:#555;",
          "Le MSA complète le KMO global en examinant chaque variable ",
          "séparément. Une valeur faible signale qu'une variable partage ",
          "peu de structure commune avec les autres. Elle mérite alors ",
          "d'être examinée, mais son retrait ne doit pas être automatique."
        ),
        DTOutput("dt_msa_afe")
      )
    )
  })

  output$dt_msa_afe <- renderDT({
    df <- donnees_afe()
    req(!is.null(df))

    adq <- calc_adequation(df)
    msa_vals <- adq$kmo$MSAi

    df_msa <- data.frame(
      Variable = names(msa_vals),
      MSA = round(msa_vals, 3),
      Lecture = ifelse(
        msa_vals >= 0.60,
        "Compatible avec la structure commune",
        "À examiner"
      ),
      check.names = FALSE
    )

    datatable(
      df_msa,
      rownames = FALSE,
      options = list(
        pageLength = 15,
        searching = FALSE,
        ordering = TRUE,
        info = FALSE
      ),
      class = "stripe hover"
    ) |>
      formatStyle(
        "MSA",
        backgroundColor = styleInterval(
          0.60,
          c("#ffd6d6", "#d4edda")
        )
      )
  })

  # ── Onglet Nb facteurs ────────────────────────────────────
  output$nfactors_ui <- renderUI({
    df <- donnees_afe()
    if (is.null(df)) {
      return(
        div(
          class = "alert alert-warning",
          "⚠️ Chargez des données d'abord."
        )
      )
    }

    navset_card_tab(
      nav_panel(
        "Scree plot + Valeurs propres",
        fluidRow(
          column(8, plotOutput("plot_scree_afe", height = 400)),
          column(4, br(), DTOutput("dt_vp_afe"))
        )
      ),
      nav_panel(
        "Analyse parallèle & MAP",
        fluidRow(
          column(
            6,
            p(
              style = "font-size:0.85rem;color:#555;font-weight:600;",
              "Analyse parallèle"
            ),
            p(
              style = "font-size:0.82rem;color:#777;",
              "VP observées vs aléatoires au 95e percentile."
            ),
            plotOutput("plot_pa_afe", height = 340),
            uiOutput("resume_pa_afe")
          ),
          column(
            6,
            p(
              style = "font-size:0.85rem;color:#555;font-weight:600;",
              "Test MAP (Velicer 1976)"
            ),
            p(
              style = "font-size:0.82rem;color:#777;",
              "Minimise la corrélation partielle moyenne résiduelle."
            ),
            plotOutput("plot_map_afe", height = 340),
            uiOutput("resume_map_afe")
          )
        )
      ),
      nav_panel(
        "EGA",
        p(
          style = "font-size:0.85rem;color:#555;",
          "L'Exploratory Graph Analysis (Golino & Epskamp, 2017) modélise
           les relations entre variables comme un réseau et identifie les
           communautés — chaque communauté correspond à un facteur potentiel."
        ),
        plotOutput("plot_ega_afe", height = 420),
        uiOutput("resume_ega_afe")
      ),
      nav_panel(
        "Comparaison de modèles",
        p(
          style = "font-size:0.95rem;color:#555;",
          "Comparez plusieurs solutions factorielles estimées par maximum de ",
          "vraisemblance. Les indices d'ajustement permettent d'examiner comment ",
          "la qualité statistique de la solution évolue lorsque le nombre de ",
          "facteurs augmente."
        ),
        div(
          style = paste0(
            "background:#fff8e1;",
            "border-left:4px solid #f39c12;",
            "padding:0.8rem 1rem;",
            "border-radius:0 8px 8px 0;",
            "margin-bottom:1rem;",
            "font-size:0.95rem;"
          ),
          tags$strong("Important : "),
          "la solution présentant les meilleurs indices statistiques n'est pas ",
          "automatiquement celle qu'il faut retenir. Cette comparaison aide à ",
          "identifier des solutions plausibles, qui doivent ensuite être jugées ",
          "sur leur clarté et leur interprétabilité."
        ),
        uiOutput("compare_modeles_ui")
      ),
      nav_panel(
        "Synthèse",
        uiOutput("synthese_nfactors")
      )
    )
  })

  output$plot_scree_afe <- renderPlot({
    df <- donnees_afe()
    req(!is.null(df))
    R <- cor(df, use = "complete.obs")
    vp <- eigen(R)$values
    df_vp <- data.frame(Facteur = seq_along(vp), VP = vp)
    ggplot(df_vp, aes(x = Facteur, y = VP)) +
      geom_line(color = col_bleu, linewidth = 1) +
      geom_point(size = 3, color = col_bleu) +
      geom_hline(
        yintercept = 1, linetype = "dashed",
        color = col_rouge, linewidth = 0.8
      ) +
      annotate("text",
        x = max(df_vp$Facteur) * 0.9, y = 1.1,
        label = "Kaiser (VP=1)", color = col_rouge,
        size = 3.5, fontface = "italic"
      ) +
      scale_x_continuous(breaks = seq_along(vp)) +
      labs(
        title = "Scree plot",
        subtitle = "Ligne rouge = critère de Kaiser (VP > 1)",
        x = "Facteur", y = "Valeur propre"
      ) +
      theme_afe()
  })

  output$dt_vp_afe <- renderDT({
    df <- donnees_afe()
    req(!is.null(df))
    R <- cor(df, use = "complete.obs")
    vp <- eigen(R)$values
    df_vp <- data.frame(
      Facteur = paste0("F", seq_along(vp)),
      `VP` = round(vp, 4),
      `% Var` = round(vp / sum(vp) * 100, 1),
      `% Cum` = round(cumsum(vp) / sum(vp) * 100, 1),
      check.names = FALSE
    )
    datatable(df_vp,
      rownames = FALSE,
      options = list(pageLength = 10, searching = FALSE)
    ) |>
      formatStyle("VP",
        backgroundColor = styleInterval(
          1,
          c("#ffd6d6", "#d4edda")
        )
      )
  })

  output$plot_pa_afe <- renderPlot({
    df <- donnees_afe()
    req(!is.null(df))
    withProgress(message = "Analyse parallèle...", value = 0.5, {
      pa <- tryCatch(
        psych::fa.parallel(df,
          n.iter = 100, plot = FALSE,
          fm = "pa", fa = "fa"
        ),
        error = function(e) NULL
      )
      req(!is.null(pa))

      vp_obs <- pa$fa.values
      vp_sim <- pa$fa.sim
      n <- length(vp_obs)
      df_plot <- data.frame(
        Facteur = rep(seq_len(n), 2),
        VP      = c(vp_obs[seq_len(n)], vp_sim[seq_len(n)]),
        Type    = rep(c("Observées", "Aléatoires (95e pc)"), each = n)
      )
      ggplot(df_plot, aes(
        x = Facteur, y = VP, color = Type,
        linetype = Type
      )) +
        geom_line(linewidth = 1) +
        geom_point(size = 3) +
        geom_hline(
          yintercept = 0, linetype = "dotted",
          color = col_gris
        ) +
        scale_color_manual(values = c(
          "Observées" = col_bleu,
          "Aléatoires (95e pc)" = col_rouge
        )) +
        scale_x_continuous(breaks = seq_len(n)) +
        labs(
          title = "Analyse parallèle",
          subtitle = paste(
            "Facteurs suggérés :",
            pa$nfact
          ),
          x = "Facteur", y = "Valeur propre",
          color = NULL, linetype = NULL
        ) +
        theme_afe()
    })
  })

  output$resume_pa_afe <- renderUI({
    df <- donnees_afe()
    req(!is.null(df))
    pa <- tryCatch(
      psych::fa.parallel(df,
        n.iter = 100, plot = FALSE,
        fm = "pa", fa = "fa"
      ),
      error = function(e) NULL
    )
    req(!is.null(pa))
    div(
      style = "background:#f0f7ee;border-left:3px solid #27ae60;
               padding:0.6rem 1rem;border-radius:0 6px 6px 0;",
      tags$strong("Résultat de l'analyse parallèle : "),
      sprintf("%d facteur(s) suggéré(s)", pa$nfact),
      tags$br(),
      span(
        style = "font-size:0.83rem;color:#555;",
        "Critère : VP observée > VP aléatoire au 95e percentile"
      )
    )
  })

  output$plot_map_afe <- renderPlot({
    df <- donnees_afe()
    req(!is.null(df))
    R <- cor(df, use = "complete.obs")
    nmax <- min(ncol(df) - 1, 8)
    vss_res <- tryCatch(
      psych::vss(R,
        n = nmax, rotate = "varimax",
        fm = "pa", plot = FALSE
      ),
      error = function(e) NULL
    )
    req(!is.null(vss_res))

    map_vals <- vss_res$map
    df_map <- data.frame(
      Facteurs = seq_along(map_vals),
      MAP      = map_vals
    )
    best <- which.min(map_vals)

    ggplot(df_map, aes(x = Facteurs, y = MAP)) +
      geom_line(color = col_violet, linewidth = 1) +
      geom_point(size = 3, color = col_violet) +
      geom_point(
        data = df_map[best, ],
        size = 5, color = col_rouge, shape = 18
      ) +
      scale_x_continuous(breaks = seq_along(map_vals)) +
      labs(
        title = "Test MAP (Velicer)",
        subtitle = paste(
          "Minimum à", best,
          "facteur(s) (◆)"
        ),
        x = "Nombre de facteurs", y = "Critère MAP"
      ) +
      theme_afe()
  })

  output$resume_map_afe <- renderUI({
    df <- donnees_afe()
    req(!is.null(df))
    R <- cor(df, use = "complete.obs")
    nmax <- min(ncol(df) - 1, 8)
    vss_res <- tryCatch(
      psych::vss(R,
        n = nmax, rotate = "varimax",
        fm = "pa", plot = FALSE
      ),
      error = function(e) NULL
    )
    req(!is.null(vss_res))
    best <- which.min(vss_res$map)
    div(
      style = "background:#f8f0ff;border-left:3px solid #8e44ad;
               padding:0.6rem 1rem;border-radius:0 6px 6px 0;",
      tags$strong("Résultat du test MAP : "),
      sprintf("%d facteur(s) suggéré(s)", best),
      tags$br(),
      span(
        style = "font-size:0.83rem;color:#555;",
        "Critère : minimiser la corrélation partielle moyenne résiduelle"
      )
    )
  })

  output$synthese_nfactors <- renderUI({
    df <- donnees_afe()
    req(!is.null(df))

    R <- cor(
      df,
      use = "complete.obs"
    )

    vp <- eigen(R)$values
    kaiser_n <- sum(vp > 1)

    # Analyse parallèle
    pa_n <- tryCatch(
      {
        pa <- psych::fa.parallel(
          df,
          n.iter = 100,
          plot = FALSE,
          fm = "pa",
          fa = "fa"
        )
        pa$nfact
      },
      error = function(e) NA
    )

    # MAP
    map_n <- tryCatch(
      {
        vss_r <- psych::vss(
          R,
          n = min(ncol(df) - 1, 8),
          rotate = "varimax",
          fm = "pa",
          plot = FALSE
        )
        which.min(vss_r$map)
      },
      error = function(e) NA
    )

    # EGA
    ega_n <- tryCatch(
      {
        res_ega <- EGAnet::EGA(
          df,
          model = "glasso",
          plot.EGA = FALSE
        )
        length(unique(res_ega$wc))
      },
      error = function(e) NA
    )

    # Résultats disponibles
    suggestions <- c(
      Kaiser = kaiser_n,
      `Analyse parallèle` = pa_n,
      MAP = map_n,
      EGA = ega_n
    )

    suggestions_valides <- suggestions[
      !is.na(suggestions)
    ]

    n_uniques <- length(
      unique(suggestions_valides)
    )

    # Lecture dynamique de la convergence
    if (length(suggestions_valides) == 0) {
      convergence_txt <- paste0(
        "Les critères n'ont pas pu produire de recommandation exploitable. ",
        "Examinez les résultats disponibles individuellement avant de ",
        "comparer des solutions factorielles."
      )
    } else if (n_uniques == 1) {
      n_commun <- unique(suggestions_valides)

      convergence_txt <- paste0(
        "Les critères disponibles convergent vers une solution à ",
        n_commun,
        " facteur(s). Cette convergence constitue un argument important ",
        "en faveur de cette solution, mais elle ne dispense pas d'en ",
        "examiner la qualité et l'interprétabilité."
      )
    } else {
      tab_suggestions <- sort(
        table(suggestions_valides),
        decreasing = TRUE
      )

      n_modal <- as.integer(
        names(tab_suggestions)[1]
      )

      convergence_txt <- paste0(
        "Les critères ne convergent pas tous vers la même solution. ",
        "Cette divergence n'est pas une erreur : elle indique que plusieurs ",
        "solutions peuvent être statistiquement plausibles. La solution à ",
        n_modal,
        " facteur(s) reçoit le plus d'appuis parmi les critères affichés, ",
        "mais les solutions concurrentes méritent également d'être examinées."
      )
    }

    div(
      tags$h5("Ce que suggèrent les méthodes"),
      p(
        style = "font-size:0.95rem;color:#555;",
        "Chaque méthode examine le problème sous un angle différent. ",
        "Leur rôle est de délimiter les nombres de facteurs qui méritent ",
        "d'être considérés, et non de produire automatiquement une réponse ",
        "unique."
      ),
      tags$table(
        class = "table table-bordered",
        style = "font-size:0.95rem;",
        tags$thead(
          tags$tr(
            tags$th("Critère"),
            tags$th("Nombre suggéré"),
            tags$th("Ce qu'il apporte")
          )
        ),
        tags$tbody(
          tags$tr(
            tags$td(
              tags$strong("Règle de Kaiser")
            ),
            tags$td(
              tags$strong(kaiser_n)
            ),
            tags$td(
              "Repère simple fondé sur les valeurs propres supérieures à 1; ",
              "il peut parfois retenir trop de facteurs."
            )
          ),
          tags$tr(
            tags$td(
              tags$strong("Analyse parallèle")
            ),
            tags$td(
              tags$strong(
                if (is.na(pa_n)) "—" else pa_n
              )
            ),
            tags$td(
              "Compare les valeurs propres observées à celles obtenues ",
              "avec des données aléatoires."
            )
          ),
          tags$tr(
            tags$td(
              tags$strong("Critère MAP")
            ),
            tags$td(
              tags$strong(
                if (is.na(map_n)) "—" else map_n
              )
            ),
            tags$td(
              "Recherche la solution qui minimise la structure ",
              "corrélationnelle résiduelle."
            )
          ),
          tags$tr(
            tags$td(
              tags$strong("EGA")
            ),
            tags$td(
              tags$strong(
                if (is.na(ega_n)) "—" else ega_n
              )
            ),
            tags$td(
              "Examine la structure dimensionnelle sous un angle différent, ",
              "en identifiant des communautés dans un réseau de variables."
            )
          )
        )
      ),
      div(
        style = paste0(
          "background:#f0f7ff;",
          "border-left:4px solid #185fa5;",
          "padding:0.8rem 1rem;",
          "border-radius:0 8px 8px 0;",
          "margin-top:1rem;",
          "font-size:0.95rem;"
        ),
        tags$strong("Lecture d'ensemble : "),
        convergence_txt
      ),
      div(
        style = paste0(
          "background:#fff8e1;",
          "border-left:4px solid #f39c12;",
          "padding:0.9rem 1rem;",
          "border-radius:0 8px 8px 0;",
          "margin-top:1rem;",
          "font-size:0.95rem;"
        ),
        tags$strong("Le critère décisif : l'interprétabilité"),
        tags$br(),
        tags$br(),
        "Les méthodes statistiques permettent d'identifier les solutions ",
        "qui méritent d'être examinées. Parmi les solutions statistiquement ",
        "défendables, privilégiez celle qui produit des facteurs clairement ",
        "définis, suffisamment représentés par les variables et dont le sens ",
        "est cohérent avec le domaine étudié.",
        tags$br(),
        tags$br(),
        "Si plusieurs nombres de facteurs demeurent plausibles, estimez ces ",
        "solutions dans l'onglet ",
        tags$strong("Analyse"),
        " et comparez leurs loadings, leurs communalités, la simplicité de ",
        "leur structure et la cohérence substantielle des facteurs."
      )
    )
  })

  # ── Onglet Analyse ────────────────────────────────────────
  output$analyse_afe_ui <- renderUI({
    is_pca <- !is.null(input$method_afe) && input$method_afe == "pca"
    res <- if (is_pca) res_acp_obj() else res_afe_obj()
    if (is.null(res)) {
      return(
        div(
          class = "alert alert-info",
          "ℹ️ Configurez les paramètres et cliquez ",
          tags$strong("▶ Lancer l'analyse"), "."
        )
      )
    }

    navset_card_tab(
      nav_panel(
        "Loadings & Communalités",
        fluidRow(
          column(
            7,
            p(
              style = "font-size:0.83rem;color:#555;font-weight:600;",
              "Loadings (valeurs < ", input$seuil_loading, " masquées)"
            ),
            DTOutput("dt_loadings_afe")
          ),
          column(
            5,
            p(
              style = "font-size:0.83rem;color:#555;font-weight:600;",
              "Communalités"
            ),
            DTOutput("dt_communalites_afe")
          )
        )
      ),
      nav_panel(
        "Variance & Corrélations",
        div(
          style = paste0(
            "background:#f0f7ff;",
            "border-left:4px solid #185fa5;",
            "padding:0.8rem 1rem;",
            "border-radius:0 8px 8px 0;",
            "margin-bottom:1rem;",
            "font-size:0.95rem;"
          ),
          tags$strong("Deux questions complémentaires : "),
          "quelle part de l'information est représentée par les dimensions retenues, ",
          "et dans quelle mesure ces dimensions sont-elles liées entre elles ?"
        ),
        fluidRow(
          column(
            5,
            tags$h5("Variance représentée"),
            p(
              style = "font-size:0.95rem;color:#555;",
              "Examinez la contribution de chaque dimension ainsi que la part ",
              "cumulative représentée par l'ensemble de la solution."
            ),
            DTOutput("dt_variance_afe")
          ),
          column(
            7,
            tags$h5("Relations entre les facteurs"),
            p(
              style = "font-size:0.95rem;color:#555;",
              "Avec une rotation oblique, les facteurs peuvent être corrélés. ",
              "Ces corrélations indiquent dans quelle mesure les dimensions ",
              "demeurent distinctes tout en partageant une partie de leur information."
            ),
            uiOutput("correlations_facteurs_ui")
          )
        )
      ),
      nav_panel(
        "📈 Graphique",
        p(
          style = "font-size:0.95rem;color:#555;",
          "Chaque point représente une variable. Sa position indique la force et ",
          "le sens de son association avec les deux dimensions affichées. ",
          "Les variables proches les unes des autres présentent des profils ",
          "d'association similaires sur ces deux dimensions."
        ),
        uiOutput("select_axes_loadings_ui"),
        plotlyOutput(
          "plot_loadings_afe",
          height = 500
        ),
        div(
          style = "margin-top:6px;",
          checkboxInput(
            "show_labels_loading",
            "Afficher les étiquettes sur le graphique",
            value = TRUE
          )
        )
      ),
      if (isTRUE(input$method_afe == "ml")) {
        nav_panel(
          "📐 Indices d'ajustement",
          uiOutput("indices_ajustement_ui")
        )
      },
      if (isTRUE(input$method_afe == "ml")) {
  nav_panel(
    "📐 Indices d'ajustement",
    uiOutput("indices_ajustement_ui")
  )
},

nav_panel(
  "🔲 Résidus",

  div(
    style = paste0(
      "background:#f0f7ff;",
      "border-left:4px solid #185fa5;",
      "padding:0.8rem 1rem;",
      "border-radius:0 8px 8px 0;",
      "margin-bottom:1rem;",
      "font-size:0.95rem;"
    ),

    tags$strong("Que montre cette matrice ? "),

    "Chaque cellule représente l'écart entre une corrélation observée ",
    "et la corrélation que la solution factorielle reproduit. ",
    "Des valeurs proches de zéro indiquent que la relation entre les deux ",
    "variables est bien reproduite par les facteurs retenus."
  ),

  p(
    style = "font-size:0.95rem;color:#555;",
    "Examinez surtout les résidus qui s'éloignent nettement de zéro et les ",
    "zones où plusieurs écarts importants se regroupent. Des résidus élevés ",
    "peuvent indiquer qu'une partie de la structure des données n'est pas ",
    "bien représentée par la solution actuelle."
  ),

  plotOutput(
    "plot_residus_std",
    height = 520
  ),

  div(
    style = paste0(
      "background:#fff8e1;",
      "border-left:4px solid #f39c12;",
      "padding:0.8rem 1rem;",
      "border-radius:0 8px 8px 0;",
      "margin-top:0.8rem;",
      "font-size:0.95rem;"
    ),

    tags$strong("Repères pratiques : "),

    "des résidus absolus autour de 0,05 ou davantage méritent généralement ",
    "d'être examinés; des écarts de l'ordre de 0,10 sont plus substantiels. ",
    "Ces valeurs sont des repères descriptifs, et non des tests de ",
    "signification statistique."
  )
),

      nav_panel(
        "💬 Interprétation",
        uiOutput("interp_loadings_ui")
      ),
      nav_panel(
        "🔀 Bootstrap",
        uiOutput("bootstrap_ui")
      )
    )
  })

  output$dt_loadings_afe <- renderDT({
    res <- res_actif()
    req(!is.null(res))
    lam <- as.data.frame(unclass(res$loadings))
    seuil <- input$seuil_loading
    # Masquer les loadings sous le seuil
    lam_disp <- lam
    lam_disp[] <- lapply(lam, function(x) {
      ifelse(abs(x) < seuil, NA_real_, round(x, 3))
    })
    dt <- datatable(lam_disp,
      rownames = TRUE,
      options = list(pageLength = 20, searching = FALSE)
    ) |>
      formatStyle(names(lam_disp),
        backgroundColor = styleInterval(
          c(-0.50, -0.30, 0.30, 0.50),
          c("#ffd6d6", "#fff3cd", "white", "#fff3cd", "#d4edda")
        )
      )
    dt
  })

  output$dt_communalites_afe <- renderDT({
    res <- res_actif()
    req(!is.null(res))
    is_pca <- !is.null(input$method_afe) && input$method_afe == "pca"
    lbl_h2 <- if (is_pca) "h² (ACP)" else "h² (AFE)"
    lbl_u2 <- if (is_pca) "Variance résiduelle" else "u² (Unicité)"
    df_h2 <- data.frame(
      Variable = names(res$communality),
      h2 = round(res$communality, 3),
      u2 = round(res$uniquenesses, 3),
      check.names = FALSE
    )
    names(df_h2)[2:3] <- c(lbl_h2, lbl_u2)
    datatable(df_h2,
      rownames = FALSE,
      options = list(pageLength = 15, searching = FALSE)
    ) |>
      formatStyle(lbl_h2,
        backgroundColor = styleInterval(
          c(0.30, 0.50),
          c("#ffd6d6", "#fff3cd", "#d4edda")
        )
      )
  })

  output$dt_variance_afe <- renderDT({
  res <- res_actif()
  req(!is.null(res))

  va <- as.data.frame(res$Vaccounted)

  n_dim <- ncol(va)

  noms_dim <- if (
    !is.null(input$method_afe) &&
    input$method_afe == "pca"
  ) {
    paste0("C", seq_len(n_dim))
  } else {
    paste0("F", seq_len(n_dim))
  }

  # Conserver toutes les lignes réellement retournées
  # par psych::fa() ou par l'ACP.
  noms_mesures <- rownames(va)

  # Traduction des libellés usuels de psych
  traduction <- c(
    "SS loadings" = "Somme des loadings au carré",
    "Proportion Var" = "Variance (%)",
    "Cumulative Var" = "Variance cumulative (%)",
    "Proportion Explained" = "Part de la variance expliquée (%)",
    "Cumulative Proportion" = "Part cumulative expliquée (%)"
  )

  mesures_affichees <- vapply(
    noms_mesures,
    function(x) {
      if (x %in% names(traduction)) {
        traduction[[x]]
      } else {
        x
      }
    },
    character(1)
  )

  # Convertir en pourcentage les lignes qui sont des proportions
  lignes_pct <- noms_mesures %in% c(
    "Proportion Var",
    "Cumulative Var",
    "Proportion Explained",
    "Cumulative Proportion"
  )

  va_aff <- va

  for (i in seq_len(nrow(va_aff))) {
    if (lignes_pct[i]) {
      va_aff[i, ] <- round(
        as.numeric(va_aff[i, ]) * 100,
        1
      )
    } else {
      va_aff[i, ] <- round(
        as.numeric(va_aff[i, ]),
        3
      )
    }
  }

  display_df <- data.frame(
    Mesure = mesures_affichees,
    va_aff,
    check.names = FALSE,
    row.names = NULL
  )

  names(display_df)[-1] <- noms_dim

  datatable(
    display_df,
    rownames = FALSE,
    options = list(
      paging = FALSE,
      searching = FALSE,
      ordering = FALSE,
      info = FALSE,
      autoWidth = TRUE
    ),
    class = "stripe hover"
  )
})

  output$correlations_facteurs_ui <- renderUI({
    res <- res_actif()
    req(!is.null(res))

    if (is.null(res$Phi)) {
      if (
        !is.null(input$method_afe) &&
          input$method_afe == "pca"
      ) {
        return(
          div(
            style = paste0(
              "background:#f8f9fa;",
              "padding:0.8rem 1rem;",
              "border-radius:8px;",
              "font-size:0.95rem;"
            ),
            tags$strong("ACP : "),
            "les composantes présentées ici sont orthogonales; aucune matrice ",
            "de corrélations entre facteurs n'est donc à interpréter."
          )
        )
      }

      return(
        div(
          style = paste0(
            "background:#f8f9fa;",
            "padding:0.8rem 1rem;",
            "border-radius:8px;",
            "font-size:0.95rem;"
          ),
          tags$strong("Rotation orthogonale : "),
          "les facteurs sont contraints à être non corrélés. ",
          "Une matrice Φ distincte n'est donc pas nécessaire."
        )
      )
    }

    tagList(
      div(
        style = paste0(
          "background:#f8f9fa;",
          "padding:0.7rem 0.9rem;",
          "border-radius:8px;",
          "margin-bottom:0.8rem;",
          "font-size:0.95rem;"
        ),
        tags$strong("Rotation oblique : "),
        "les facteurs sont autorisés à être corrélés. Des corrélations ",
        "modérées ne constituent pas un problème : elles peuvent refléter ",
        "des construits distincts mais liés."
      ),
      DTOutput("dt_phi_afe")
    )
  })

  output$dt_phi_afe <- renderDT({
    res <- res_actif()
    req(!is.null(res), !is.null(res$Phi))
    datatable(round(as.data.frame(res$Phi), 3),
      rownames = TRUE,
      options = list(pageLength = 10, searching = FALSE)
    )
  })

  output$select_axes_loadings_ui <- renderUI({
    res <- res_actif()
    req(!is.null(res))
    lam <- as.data.frame(unclass(res$loadings))
    nf <- ncol(lam)
    if (nf <= 2) {
      return(NULL)
    }
    choix <- setNames(seq_len(nf), paste0("F", seq_len(nf)))
    fluidRow(
      style = "margin-bottom:6px;",
      column(
        3,
        selectInput("axe_x_loading", "Axe X :",
          choices = choix, selected = 1
        )
      ),
      column(
        3,
        selectInput("axe_y_loading", "Axe Y :",
          choices = choix, selected = 2
        )
      )
    )
  })

  output$plot_loadings_afe <- renderPlotly({
    res <- res_actif()
    req(!is.null(res))

    lam <- as.data.frame(
      unclass(res$loadings)
    )

    nf <- ncol(lam)
    req(nf >= 2)

    # Axes sélectionnés (défaut : 1 et 2)
    ax_x <- as.integer(
      input$axe_x_loading %||% 1
    )

    ax_y <- as.integer(
      input$axe_y_loading %||% 2
    )

    ax_x <- max(
      1,
      min(ax_x, nf)
    )

    ax_y <- max(
      1,
      min(ax_y, nf)
    )

    pct_x <- round(
      res$Vaccounted[2, ax_x] * 100,
      1
    )

    pct_y <- round(
      res$Vaccounted[2, ax_y] * 100,
      1
    )

    df_plot <- data.frame(
      Variable = rownames(lam),
      Fx = lam[, ax_x],
      Fy = lam[, ax_y]
    )

    seuil <- input$seuil_loading

    p <- ggplot(
      df_plot,
      aes(
        x = Fx,
        y = Fy,
        label = Variable
      )
    ) +
      geom_hline(
        yintercept = 0,
        linetype = "dashed",
        color = col_gris
      ) +
      geom_vline(
        xintercept = 0,
        linetype = "dashed",
        color = col_gris
      ) +
      annotate(
        "rect",
        xmin = seuil,
        xmax = 1,
        ymin = -1,
        ymax = 1,
        alpha = 0.05,
        fill = col_vert
      ) +
      annotate(
        "rect",
        xmin = -1,
        xmax = -seuil,
        ymin = -1,
        ymax = 1,
        alpha = 0.05,
        fill = col_vert
      ) +
      geom_point(
        size = 3,
        color = col_violet,
        alpha = 0.8
      ) +
      xlim(-1, 1) +
      ylim(-1, 1) +
      labs(
        title = paste0(
          "Loadings — F",
          ax_x,
          " × F",
          ax_y
        ),
        x = paste0(
          "F",
          ax_x,
          " (",
          pct_x,
          "%)"
        ),
        y = paste0(
          "F",
          ax_y,
          " (",
          pct_y,
          "%)"
        )
      ) +
      theme_afe()

    gp <- ggplotly(
      p,
      tooltip = c(
        "label",
        "x",
        "y"
      )
    )

    if (isTRUE(input$show_labels_loading)) {
      gp <- gp |>
        plotly::add_annotations(
          x = df_plot$Fx,
          y = df_plot$Fy,
          text = df_plot$Variable,
          xref = "x",
          yref = "y",
          showarrow = FALSE,
          xshift = 14,
          font = list(
            size = 15
          )
        )
    }

    gp
  })

  # ── Indices d'ajustement (ML seulement) ─────────────────
  output$indices_ajustement_ui <- renderUI({
  res <- res_actif()
  req(!is.null(res))

  est_ml <- !is.null(input$method_afe) &&
    input$method_afe == "ml"

  est_pca <- !is.null(input$method_afe) &&
    input$method_afe == "pca"

  if (est_pca) {
    return(
      div(
        class = "alert alert-info",
        "ℹ️ Les indices d'ajustement présentés ici ne s'appliquent pas à l'ACP."
      )
    )
  }

  if (!est_ml) {
    return(
      div(
        style = paste0(
          "background:#fff8e1;",
          "border-left:4px solid #f39c12;",
          "padding:0.8rem 1rem;",
          "border-radius:0 8px 8px 0;",
          "font-size:0.95rem;"
        ),

        tags$strong(
          "Indices d'ajustement disponibles avec le maximum de vraisemblance."
        ),

        tags$br(),

        "Choisissez la méthode ",
        tags$strong("Maximum de vraisemblance"),
        " et estimez la solution pour examiner le RMSEA, le CFI, le TLI, ",
        "le test du χ² et le BIC."
      )
    )
  }

  # Extraire les indices
  rmsea <- tryCatch(
    res$RMSEA[1],
    error = function(e) NA
  )

  rmsea_lo <- tryCatch(
    res$RMSEA[2],
    error = function(e) NA
  )

  rmsea_hi <- tryCatch(
    res$RMSEA[3],
    error = function(e) NA
  )

  cfi <- tryCatch(
    res$CFI,
    error = function(e) NA
  )

  tli <- tryCatch(
    res$TLI,
    error = function(e) NA
  )

  chi2 <- tryCatch(
    res$STATISTIC,
    error = function(e) NA
  )

  df_chi <- tryCatch(
    res$dof,
    error = function(e) NA
  )

  pval <- tryCatch(
    res$PVAL,
    error = function(e) NA
  )

  bic <- tryCatch(
    res$BIC,
    error = function(e) NA
  )

  rms <- tryCatch(
    res$rms,
    error = function(e) NA
  )

  fmt <- function(x, d = 3) {
    if (is.na(x)) {
      "—"
    } else {
      formatC(
        x,
        format = "f",
        digits = d
      )
    }
  }

  # Couleurs comme repères visuels, non comme verdicts
  col_rmsea <- if (is.na(rmsea)) {
    "#888"
  } else if (rmsea <= 0.05) {
    "#27ae60"
  } else if (rmsea <= 0.08) {
    "#f39c12"
  } else {
    "#c0392b"
  }

  col_cfi <- if (is.na(cfi)) {
    "#888"
  } else if (cfi >= 0.95) {
    "#27ae60"
  } else if (cfi >= 0.90) {
    "#f39c12"
  } else {
    "#c0392b"
  }

  col_tli <- if (is.na(tli)) {
    "#888"
  } else if (tli >= 0.95) {
    "#27ae60"
  } else if (tli >= 0.90) {
    "#f39c12"
  } else {
    "#c0392b"
  }

  tagList(

    div(
      style = paste0(
        "background:#f0f7ff;",
        "border-left:4px solid #185fa5;",
        "padding:0.8rem 1rem;",
        "border-radius:0 8px 8px 0;",
        "margin-bottom:1rem;",
        "font-size:0.95rem;"
      ),

      tags$strong("Comment lire ces indices : "),

      "aucun indice ne suffit à lui seul pour déclarer qu'une solution est ",
      "bonne ou mauvaise. Examinez leur convergence, la taille de l'échantillon ",
      "et surtout la cohérence de la solution factorielle."
    ),

    # Test du χ²
    div(
      style = paste0(
        "background:#f8f9fa;",
        "border-radius:8px;",
        "padding:0.8rem 1rem;",
        "margin-bottom:12px;",
        "font-size:0.95rem;"
      ),

      tags$strong(
        "Test du χ² — hypothèse d'un ajustement exact"
      ),

      tags$br(),

      if (
        !is.na(chi2) &&
        !is.na(df_chi)
      ) {
        span(
          sprintf(
            "χ²(%d) = %.2f",
            as.integer(df_chi),
            chi2
          ),

          if (!is.na(pval)) {
            span(
              sprintf(
                ", p %s",
                if (pval < .001) {
                  "< .001"
                } else {
                  paste0(
                    "= ",
                    formatC(
                      pval,
                      format = "f",
                      digits = 3
                    )
                  )
                }
              )
            )
          }
        )
      } else {
        span(
          "Non disponible",
          style = "color:#888;"
        )
      },

      tags$br(),

      span(
        style = "font-size:0.90rem;color:#666;",

        "Une valeur de p faible indique que l'hypothèse d'un ajustement exact ",
        "est difficile à soutenir. Ce test est toutefois sensible à la taille ",
        "de l'échantillon et doit être interprété avec les autres indices."
      )
    ),

    # Indices principaux
    fluidRow(

      column(
        4,

        div(
          style = paste0(
            "border:2px solid ", col_rmsea, ";",
            "border-radius:10px;",
            "padding:0.9rem;",
            "text-align:center;",
            "height:100%;"
          ),

          tags$h5("RMSEA"),

          div(
            style = paste0(
              "font-size:2rem;",
              "font-weight:700;",
              "color:", col_rmsea, ";"
            ),
            fmt(rmsea)
          ),

          if (
            !is.na(rmsea_lo) &&
            !is.na(rmsea_hi)
          ) {
            div(
              style = "font-size:0.90rem;color:#666;",
              sprintf(
                "IC 90 %% [%.3f, %.3f]",
                rmsea_lo,
                rmsea_hi
              )
            )
          },

          div(
            style = "font-size:0.90rem;color:#555;margin-top:6px;",
            "Repères courants : autour de 0,05 ou moins = ajustement étroit; ",
            "jusqu'à environ 0,08 = ajustement souvent jugé raisonnable."
          )
        )
      ),

      column(
        4,

        div(
          style = paste0(
            "border:2px solid ", col_cfi, ";",
            "border-radius:10px;",
            "padding:0.9rem;",
            "text-align:center;",
            "height:100%;"
          ),

          tags$h5("CFI"),

          div(
            style = paste0(
              "font-size:2rem;",
              "font-weight:700;",
              "color:", col_cfi, ";"
            ),
            fmt(cfi)
          ),

          div(
            style = "font-size:0.90rem;color:#555;margin-top:6px;",
            "Plus la valeur se rapproche de 1, meilleur est l'ajustement relatif. ",
            "0,90 et 0,95 sont des repères couramment utilisés."
          )
        )
      ),

      column(
        4,

        div(
          style = paste0(
            "border:2px solid ", col_tli, ";",
            "border-radius:10px;",
            "padding:0.9rem;",
            "text-align:center;",
            "height:100%;"
          ),

          tags$h5("TLI"),

          div(
            style = paste0(
              "font-size:2rem;",
              "font-weight:700;",
              "color:", col_tli, ";"
            ),
            fmt(tli)
          ),

          div(
            style = "font-size:0.90rem;color:#555;margin-top:6px;",
            "Comme le CFI, le TLI se rapproche de 1 lorsque l'ajustement ",
            "relatif s'améliore; les seuils usuels restent des repères."
          )
        )
      )
    ),

    br(),

    div(
      style = paste0(
        "background:#f8f9fa;",
        "border-radius:8px;",
        "padding:0.8rem 1rem;",
        "font-size:0.95rem;"
      ),

      tags$strong("Indices complémentaires"),

      tags$br(),
      tags$br(),

      fluidRow(

        column(
          4,
          tags$strong("RMS des résidus : "),
          span(fmt(rms))
        ),

        column(
          4,
          tags$strong("BIC : "),
          span(fmt(bic, 1))
        ),

        column(
          4,
          tags$strong("Méthode : "),
          span("Maximum de vraisemblance")
        )
      )
    ),

    div(
      style = paste0(
        "background:#f0f7ee;",
        "border-left:4px solid #27ae60;",
        "padding:0.9rem 1rem;",
        "border-radius:0 8px 8px 0;",
        "margin-top:1rem;",
        "font-size:0.95rem;"
      ),

      tags$strong("Interprétation d'ensemble : "),

      "recherchez une convergence entre un RMSEA relativement faible, des CFI ",
      "et TLI relativement élevés, des résidus limités et une solution ",
      "factorielle substantiellement claire. Un χ² significatif ne doit pas ",
      "être ignoré; il doit simplement être replacé dans l'ensemble des ",
      "informations disponibles."
    )
  )
})

  output$plot_residus_std <- renderPlot({
  res <- res_actif()
  req(!is.null(res))

  df_resid <- donnees_afe()
  req(!is.null(df_resid))

  # Matrice de corrélations observée
  R_obs <- cor(
    df_resid,
    use = "pairwise.complete.obs"
  )

  # Loadings et unicités
  Lambda <- tryCatch(
    as.matrix(
      unclass(res$loadings)
    ),
    error = function(e) NULL
  )

  uniquenesses <- tryCatch(
    res$uniquenesses,
    error = function(e) NULL
  )

  req(
    !is.null(Lambda),
    !is.null(uniquenesses)
  )

  Psi <- diag(
    uniquenesses
  )

  # --------------------------------------------------------
  # Corrélations entre facteurs
  #
  # Rotation oblique : utiliser Phi.
  # Rotation orthogonale : Phi = I.
  # --------------------------------------------------------

  Phi <- tryCatch(
    res$Phi,
    error = function(e) NULL
  )

  if (is.null(Phi)) {
    Phi <- diag(
      ncol(Lambda)
    )
  } else {
    Phi <- as.matrix(Phi)
  }

  # Matrice de corrélations reproduite par le modèle
  R_rep <- Lambda %*%
    Phi %*%
    t(Lambda) +
    Psi

  # Résidus de corrélation :
  # observé - reproduit
  resid_cor <- R_obs - R_rep

  diag(resid_cor) <- 0

  corrplot::corrplot(
    resid_cor,
    method = "color",
    type = "full",
    addCoef.col = "black",
    number.cex = 0.95,
    tl.cex = 1.0,
    tl.col = "black",
    tl.srt = 45,
    col = colorRampPalette(
      c(
        "#2166ac",
        "#f7f7f7",
        "#b2182b"
      )
    )(200),
    is.corr = FALSE,
    cl.pos = "r",
    title = paste0(
      "Résidus de corrélation : ",
      "observé − reproduit"
    ),
    mar = c(
      0,
      0,
      2,
      0
    )
  )
})

# ── Interprétation des loadings ──────────────────────────
output$interp_loadings_ui <- renderUI({
  res <- res_actif()
  req(!is.null(res))

  lam <- as.data.frame(
    unclass(res$loadings)
  )

  seuil <- input$seuil_loading %||% 0.30
  nf <- ncol(lam)

  est_pca <- !is.null(input$method_afe) &&
    input$method_afe == "pca"

  lbl_f <- if (est_pca) {
    "Composante"
  } else {
    "Facteur"
  }

  # Variables présentant un loading au-dessus du seuil
  # sur plus d'une dimension
  all_cross <- rownames(lam)[
    apply(
      abs(lam) >= seuil,
      1,
      sum
    ) > 1
  ]

  # Variables n'atteignant le seuil sur aucune dimension
  orphans <- rownames(lam)[
    apply(
      abs(lam) >= seuil,
      1,
      sum
    ) == 0
  ]

  # --------------------------------------------------------
  # Détail par facteur / composante
  # --------------------------------------------------------

  facteurs_ui <- lapply(
    seq_len(nf),
    function(j) {

      col_f <- lam[, j]

      # Important : conserver les noms des variables
      # pour pouvoir récupérer correctement leurs loadings.
      names(col_f) <- rownames(lam)

      pos <- names(col_f)[
        !is.na(col_f) &
          col_f >= seuil
      ]

      neg <- names(col_f)[
        !is.na(col_f) &
          col_f <= -seuil
      ]

      cross_j <- intersect(
        all_cross,
        c(pos, neg)
      )

      n_inf <- length(pos) + length(neg)

      pct_f <- tryCatch(
        round(
          res$Vaccounted[2, j] * 100,
          1
        ),
        error = function(e) NA_real_
      )

      div(
        style = paste0(
          "border:1px solid #dee2e6;",
          "border-radius:8px;",
          "padding:0.9rem 1rem;",
          "margin-bottom:0.8rem;"
        ),

        fluidRow(

          column(
            8,

            tags$h5(
              style = paste0(
                "color:#185fa5;",
                "font-weight:700;",
                "margin:0;"
              ),

              if (!is.na(pct_f)) {
                sprintf(
                  "%s %d — %.1f %% de variance",
                  lbl_f,
                  j,
                  pct_f
                )
              } else {
                sprintf(
                  "%s %d",
                  lbl_f,
                  j
                )
              }
            )
          ),

          column(
            4,
            style = "text-align:right;",

            span(
              style = paste0(
                "background:#f0f7ff;",
                "color:#185fa5;",
                "padding:3px 10px;",
                "border-radius:12px;",
                "font-size:0.90rem;",
                "font-weight:600;"
              ),

              sprintf(
                "%d variable(s) ≥ %.2f",
                n_inf,
                seuil
              )
            )
          )
        ),

        tags$hr(
          style = "margin:8px 0;"
        ),

        if (length(pos) > 0) {
          div(
            style = "font-size:0.95rem;margin:6px 0;",

            span(
              style = paste0(
                "color:#185fa5;",
                "font-weight:600;"
              ),
              "Associations positives : "
            ),

            paste(
              vapply(
                pos,
                function(item) {
                  sprintf(
                    "%s (%.2f)",
                    item,
                    col_f[[item]]
                  )
                },
                character(1)
              ),
              collapse = " · "
            )
          )
        },

        if (length(neg) > 0) {
          div(
            style = "font-size:0.95rem;margin:6px 0;",

            span(
              style = paste0(
                "color:#c0392b;",
                "font-weight:600;"
              ),
              "Associations négatives : "
            ),

            paste(
              vapply(
                neg,
                function(item) {
                  sprintf(
                    "%s (%.2f)",
                    item,
                    col_f[[item]]
                  )
                },
                character(1)
              ),
              collapse = " · "
            )
          )
        },

        if (
          length(pos) == 0 &&
          length(neg) == 0
        ) {
          div(
            style = paste0(
              "font-size:0.95rem;",
              "color:#666;",
              "font-style:italic;"
            ),

            "Aucune variable n'atteint le seuil de ",
            sprintf("%.2f", seuil),
            " sur cette dimension."
          )
        },

        if (length(cross_j) > 0) {
          div(
            style = paste0(
              "background:#fff8e1;",
              "border-left:3px solid #f39c12;",
              "padding:0.6rem 0.8rem;",
              "border-radius:0 6px 6px 0;",
              "margin-top:8px;",
              "font-size:0.92rem;"
            ),

            tags$strong(
              "Associations avec plusieurs dimensions : "
            ),

            paste(
              cross_j,
              collapse = ", "
            ),

            ". Ces variables méritent une attention particulière lors de ",
            "l'interprétation de la structure."
          )
        }
      )
    }
  )

  tagList(

    div(
      style = paste0(
        "background:#f0f7ff;",
        "border-left:4px solid #185fa5;",
        "padding:0.8rem 1rem;",
        "border-radius:0 8px 8px 0;",
        "margin-bottom:1rem;",
        "font-size:0.95rem;"
      ),

      tags$strong("Comment lire cette synthèse ? "),

      "Les variables sont regroupées selon les loadings qui atteignent le ",
      "seuil d'affichage. Le signe indique le sens de l'association avec ",
      "la dimension; la valeur absolue du loading indique sa force."
    ),

    div(
      style = paste0(
        "background:#f8f9fa;",
        "border-radius:8px;",
        "padding:0.8rem 1rem;",
        "margin-bottom:1rem;",
        "font-size:0.95rem;"
      ),

      tags$strong(
        if (est_pca) {
          "Résumé de la structure des composantes"
        } else {
          "Résumé de la structure factorielle"
        }
      ),

      tags$br(),
      tags$br(),

      fluidRow(

        column(
          3,
          span(
            paste0(
              if (est_pca) {
                "Composantes : "
              } else {
                "Facteurs : "
              }
            ),
            tags$strong(nf)
          )
        ),

        column(
          3,
          span(
            "Seuil : ",
            tags$strong(
              sprintf("%.2f", seuil)
            )
          )
        ),

        column(
          3,
          span(
            "Associations multiples : ",
            tags$strong(
              length(all_cross)
            )
          )
        ),

        column(
          3,
          span(
            "Sous le seuil partout : ",
            tags$strong(
              length(orphans)
            )
          )
        )
      ),

      if (length(all_cross) > 0) {
        div(
          style = "margin-top:8px;",

          tags$strong(
            "Variables associées à plusieurs dimensions : "
          ),

          paste(
            all_cross,
            collapse = ", "
          )
        )
      },

      if (length(orphans) > 0) {
        div(
          style = "margin-top:6px;",

          tags$strong(
            "Variables sous le seuil sur toutes les dimensions : "
          ),

          paste(
            orphans,
            collapse = ", "
          )
        )
      }
    ),

    tagList(facteurs_ui),

    div(
  style = paste0(
    "background:#f0f7ee;",
    "border-left:4px solid #27ae60;",
    "padding:0.9rem 1rem;",
    "border-radius:0 8px 8px 0;",
    "margin-top:1rem;",
    "font-size:0.95rem;"
  ),

  tags$strong("À retenir : "),

  if (est_pca) {
    paste0(
      "L'interprétation d'une composante repose sur l'ensemble des variables ",
      "qui y contribuent et sur le sens substantiel que l'on peut donner à ",
      "leur regroupement. Le seuil aide à lire la solution; il ne décide pas ",
      "à lui seul de sa qualité."
    )
  } else {
    paste0(
      "Une structure factorielle convaincante repose sur des regroupements ",
      "de variables suffisamment nets et surtout substantiellement ",
      "interprétables. Les loadings, les associations multiples et les ",
      "variables faiblement représentées sont des indices à considérer ",
      "ensemble, et non des règles automatiques de décision."
    )
  }
)
  )
})
  
  
  # ── Bootstrap des loadings ────────────────────────────────
  boot_res <- reactiveVal(NULL)

  output$bootstrap_ui <- renderUI({
    res <- res_actif()
    req(!is.null(res))
    est_pca <- !is.null(input$method_afe) && input$method_afe == "pca"

    if (est_pca) {
      return(
        div(
          class = "alert alert-info",
          "ℹ️ Le bootstrap des loadings n'est pas disponible pour l'ACP."
        )
      )
    }

    tagList(
      fluidRow(
        column(
          4,
          numericInput("boot_niter", "Nombre de réplications :",
            value = 500, min = 50, max = 2000, step = 50
          )
        ),
        column(
          4,
          numericInput("boot_seed", "Graine :",
            value = 42, min = 1, max = 9999
          )
        ),
        column(
          4, br(),
          actionButton("lancer_boot", "▶ Lancer le bootstrap",
            class = "btn-warning w-100",
            style = "border-radius:20px;"
          )
        )
      ),
      br(),
      uiOutput("boot_resultats_ui")
    )
  })

  observeEvent(input$lancer_boot, {
  df <- donnees_afe()
  req(!is.null(df))

  res <- res_actif()
  req(!is.null(res))

  lam_orig <- as.matrix(
    unclass(res$loadings)
  )

  nf <- ncol(lam_orig)
  p  <- nrow(lam_orig)
  n  <- nrow(df)

  met <- input$method_afe %||% "pa"
  rot <- input$rotation_afe %||% "oblimin"

  niter <- input$boot_niter

  # --------------------------------------------------------
  # Fonction locale :
  # aligner l'ordre ET le signe des facteurs bootstrap
  # sur la solution originale.
  # --------------------------------------------------------

  align_loadings <- function(lam_b, lam_ref) {

    if (
      !all(dim(lam_b) == dim(lam_ref))
    ) {
      return(NULL)
    }

    k <- ncol(lam_ref)

    # Corrélations absolues entre chaque facteur bootstrap
    # et chaque facteur de la solution de référence.
    cor_mat <- matrix(
      NA_real_,
      nrow = k,
      ncol = k
    )

    for (i in seq_len(k)) {
      for (j in seq_len(k)) {
        cor_mat[i, j] <- abs(
          cor(
            lam_b[, i],
            lam_ref[, j],
            use = "complete.obs"
          )
        )
      }
    }

    if (anyNA(cor_mat)) {
      return(NULL)
    }

    # ------------------------------------------------------
    # Chercher la permutation maximisant la correspondance.
    #
    # Pour éviter une dépendance supplémentaire, on utilise
    # une recherche récursive. Le nombre de facteurs dans
    # l'application demeure suffisamment petit pour cela.
    # ------------------------------------------------------

    best_perm  <- NULL
    best_score <- -Inf

    chercher_perm <- function(
      position,
      disponibles,
      perm_actuelle
    ) {

      if (position > k) {

        score <- sum(
          vapply(
            seq_len(k),
            function(j) {
              cor_mat[
                perm_actuelle[j],
                j
              ]
            },
            numeric(1)
          )
        )

        if (score > best_score) {
          best_score <<- score
          best_perm  <<- perm_actuelle
        }

        return(invisible(NULL))
      }

      for (idx in seq_along(disponibles)) {

        chercher_perm(
          position + 1,
          disponibles[-idx],
          c(
            perm_actuelle,
            disponibles[idx]
          )
        )
      }

      invisible(NULL)
    }

    chercher_perm(
      position = 1,
      disponibles = seq_len(k),
      perm_actuelle = integer(0)
    )

    if (is.null(best_perm)) {
      return(NULL)
    }

    # Réordonner les facteurs bootstrap
    lam_aligned <- lam_b[
      ,
      best_perm,
      drop = FALSE
    ]

    # Corriger ensuite leur signe
    for (j in seq_len(k)) {

      r <- cor(
        lam_aligned[, j],
        lam_ref[, j],
        use = "complete.obs"
      )

      if (
        !is.na(r) &&
        r < 0
      ) {
        lam_aligned[, j] <- -lam_aligned[, j]
      }
    }

    lam_aligned
  }

  withProgress(
    message = paste0(
      "Bootstrap (",
      niter,
      " réplications)..."
    ),
    value = 0.1,
    {

      set.seed(input$boot_seed)

      lam_boot <- array(
        NA_real_,
        dim = c(
          p,
          nf,
          niter
        )
      )

      ok <- 0

      for (b in seq_len(niter)) {

        tryCatch({

          idx <- sample(
            seq_len(n),
            n,
            replace = TRUE
          )

          res_b <- suppressWarnings(
  psych::fa(
    df[idx, , drop = FALSE],
    nfactors = nf,
    fm = met,
    rotate = rot,
    missing = TRUE
  )
)

# Rejeter les réplications clairement inadmissibles
if (
  is.null(res_b$loadings) ||
  is.null(res_b$uniquenesses) ||
  any(!is.finite(res_b$uniquenesses)) ||
  any(res_b$uniquenesses <= 0)
) {
  stop("Réplication bootstrap inadmissible")
}

          lam_b <- as.matrix(
            unclass(res_b$loadings)
          )

          lam_b <- align_loadings(
            lam_b,
            lam_orig
          )

          if (!is.null(lam_b)) {

            lam_boot[, , b] <- lam_b
            ok <- ok + 1
          }

        }, error = function(e) {
          NULL
        })

        if (
          b %% 20 == 0 ||
          b == niter
        ) {
          incProgress(
            b / niter * 0.85,
            detail = paste0(
              b,
              "/",
              niter,
              " (",
              ok,
              " valides)"
            )
          )
        }
      }

      boot_res(
  list(
    boot_array = lam_boot,
    lam_names = rownames(lam_orig),
    lam_orig = lam_orig,
    n_ok = ok,
    n_total = niter
  )
)

      showNotification(
        paste0(
          "Bootstrap : ",
          ok,
          "/",
          niter,
          " réplications valides"
        ),
        type = "message",
        duration = 4
      )

      incProgress(1)
    }
  )
})

  output$boot_resultats_ui <- renderUI({
  rb <- boot_res()

  req(
    !is.null(rb),
    !is.null(rb$boot_array)
  )

  n_ok <- rb$n_ok %||% 0
  n_total <- rb$n_total %||% n_ok

  pct_ok <- if (n_total > 0) {
    round(
      100 * n_ok / n_total,
      1
    )
  } else {
    NA_real_
  }

  tagList(

    div(
      style = paste0(
        "background:#f0f7ff;",
        "border-left:4px solid #185fa5;",
        "padding:0.8rem 1rem;",
        "border-radius:0 8px 8px 0;",
        "margin-bottom:1rem;",
        "font-size:0.95rem;"
      ),

      tags$strong("Stabilité des loadings : "),

      "le bootstrap réestime la solution sur de nombreux échantillons ",
      "obtenus par rééchantillonnage. Un intervalle étroit indique une ",
      "estimation plus précise; un intervalle large indique davantage ",
      "d'incertitude."
    ),

    p(
      style = "font-size:0.95rem;color:#555;",

      sprintf(
        "%d réplications valides sur %d (%.1f %%). ",
        n_ok,
        n_total,
        pct_ok
      ),

      "Les réplications qui ne produisent pas une solution factorielle ",
      "admissible sont écartées."
    ),

    DTOutput("dt_boot_ci"),

    br(),

    plotOutput(
      "plot_boot_ci",
      height = 500
    ),

    div(
      style = paste0(
        "background:#fff8e1;",
        "border-left:4px solid #f39c12;",
        "padding:0.8rem 1rem;",
        "border-radius:0 8px 8px 0;",
        "margin-top:0.8rem;",
        "font-size:0.95rem;"
      ),

      tags$strong("Comment interpréter les intervalles ? "),

      "Un intervalle qui reste nettement du même côté de zéro indique que ",
      "le sens de l'association est bien déterminé dans les réplications. ",
      "Un intervalle qui traverse zéro signale davantage d'incertitude sur ",
      "ce loading. Il ne suffit toutefois pas, à lui seul, pour déclarer ",
      "un facteur « stable » ou « instable »."
    )
  )
})

  output$dt_boot_ci <- renderDT({
  rb <- boot_res()

  req(
    !is.null(rb),
    !is.null(rb$boot_array)
  )

  arr <- rb$boot_array

  # Toujours utiliser les dimensions DU bootstrap,
  # et non celles d'un objet AFE éventuellement modifié depuis.
  p_boot  <- dim(arr)[1]
  nf_boot <- dim(arr)[2]

  var_names <- rb$lam_names

  if (
    is.null(var_names) ||
    length(var_names) != p_boot
  ) {
    var_names <- paste0("V", seq_len(p_boot))
  }

  # Loadings de référence mémorisés lors du bootstrap
  lam_ref <- rb$lam_orig

  req(
    !is.null(lam_ref),
    nrow(lam_ref) == p_boot,
    ncol(lam_ref) == nf_boot
  )

  rows <- list()

  for (j in seq_len(nf_boot)) {
    for (i in seq_len(p_boot)) {

      vals <- arr[i, j, ]

      vals <- vals[
        is.finite(vals)
      ]

      if (length(vals) < 5) {
        next
      }

      ic <- quantile(
        vals,
        probs = c(0.025, 0.975),
        na.rm = TRUE,
        names = FALSE
      )

      rows[[length(rows) + 1]] <- data.frame(
        Variable = var_names[i],
        Facteur = paste0("F", j),
        Loading = round(
          lam_ref[i, j],
          3
        ),
        `IC 2.5%` = round(
          ic[1],
          3
        ),
        `IC 97.5%` = round(
          ic[2],
          3
        ),
        check.names = FALSE
      )
    }
  }

  req(length(rows) > 0)

  df_out <- do.call(
    rbind,
    rows
  )

  seuil <- input$seuil_loading %||% 0.30

  df_out <- df_out[
    abs(df_out$Loading) >= seuil,
    ,
    drop = FALSE
  ]

  req(nrow(df_out) > 0)

  datatable(
    df_out,
    rownames = FALSE,
    options = list(
      paging = FALSE,
      searching = FALSE,
      ordering = FALSE,
      info = FALSE,
      autoWidth = TRUE
    ),
    class = "stripe hover"
  )
})

output$plot_boot_ci <- renderPlot({
  rb <- boot_res()

  req(
    !is.null(rb),
    !is.null(rb$boot_array)
  )

  arr <- rb$boot_array

  p_boot  <- dim(arr)[1]
  nf_boot <- dim(arr)[2]

  var_names <- rb$lam_names

  if (
    is.null(var_names) ||
    length(var_names) != p_boot
  ) {
    var_names <- paste0(
      "V",
      seq_len(p_boot)
    )
  }

  lam_ref <- rb$lam_orig

  req(
    !is.null(lam_ref),
    nrow(lam_ref) == p_boot,
    ncol(lam_ref) == nf_boot
  )

  rows <- list()

  for (j in seq_len(nf_boot)) {
    for (i in seq_len(p_boot)) {

      vals <- arr[i, j, ]

      vals <- vals[
        is.finite(vals)
      ]

      if (length(vals) < 5) {
        next
      }

      ic <- quantile(
        vals,
        probs = c(0.025, 0.975),
        na.rm = TRUE,
        names = FALSE
      )

      rows[[length(rows) + 1]] <- data.frame(
        Variable = var_names[i],
        Facteur = paste0("F", j),
        Loading = lam_ref[i, j],
        lo = ic[1],
        hi = ic[2],
        IC_exclut_zero = (
          ic[1] > 0 ||
          ic[2] < 0
        ),
        stringsAsFactors = FALSE
      )
    }
  }

  req(length(rows) > 0)

  df_ci <- do.call(
    rbind,
    rows
  )

  seuil <- input$seuil_loading %||% 0.30

  df_ci <- df_ci[
    abs(df_ci$Loading) >= seuil,
    ,
    drop = FALSE
  ]

  req(nrow(df_ci) > 0)

  df_ci$Variable <- factor(
    df_ci$Variable,
    levels = rev(
      unique(df_ci$Variable)
    )
  )

  ggplot(
    df_ci,
    aes(
      x = Loading,
      y = Variable
    )
  ) +
    geom_vline(
      xintercept = 0,
      linetype = "dashed",
      color = col_gris
    ) +
    geom_errorbar(
      aes(
        xmin = lo,
        xmax = hi
      ),
      width = 0.25,
      linewidth = 0.8
    ) +
    geom_point(
      size = 3
    ) +
    facet_wrap(
      ~ Facteur,
      scales = "free_x"
    ) +
    labs(
      title = "Intervalles bootstrap des loadings",
      subtitle = "Le point indique le loading estimé; la barre représente l'intervalle bootstrap à 95 %",
      x = "Loading",
      y = NULL
    ) +
    theme_afe() +
theme(
  plot.title = element_text(
    size = 16,
    face = "bold"
  ),
  plot.subtitle = element_text(
    size = 13
  ),
  axis.title.x = element_text(
    size = 14
  ),
  axis.text.x = element_text(
    size = 12
  ),
  axis.text.y = element_text(
    size = 12
  ),
  strip.text = element_text(
    face = "bold",
    size = 14
  )
)
})

   # ── ACP vs AFE ───────────────────────────────────────────
  output$comparaison_ui <- renderUI({
    res_afe <- res_afe_obj()
    res_acp <- res_acp_obj()

    if (is.null(res_afe) || is.null(res_acp)) {
      return(
        div(
          class = "alert alert-info",
          "ℹ️ Estimez d'abord une solution dans l'onglet Analyse."
        )
      )
    }

    nf <- input$n_factors_afe %||% 2

    tagList(

      div(
        style = paste0(
          "background:#f0f7ff;",
          "border-left:4px solid #185fa5;",
          "padding:0.8rem 1rem;",
          "border-radius:0 8px 8px 0;",
          "margin-bottom:1rem;",
          "font-size:0.95rem;"
        ),

        tags$strong("Même données, même nombre de dimensions : "),

        sprintf(
          "%d facteur(s) en AFE et %d composante(s) en ACP.",
          nf,
          nf
        ),

        tags$br(),
        tags$br(),

        span(
          style = "color:#185fa5;font-weight:600;",
          "ACP — "
        ),
        "résume la variance totale des variables en composantes.",

        tags$br(),

        span(
          style = "color:#8e44ad;font-weight:600;",
          "AFE — "
        ),
        "cherche plutôt à représenter la variance commune à l'aide de ",
        "facteurs latents, tout en distinguant les unicités."
      ),

      fluidRow(

        column(
          6,
          card(
            card_header(
              span(
                class = "badge-acp",
                "ACP"
              ),
              " — Loadings des composantes"
            ),

            DTOutput("dt_loadings_acp")
          )
        ),

        column(
          6,
          card(
            card_header(
              span(
                class = "badge-afe",
                "AFE"
              ),
              " — Loadings des facteurs"
            ),

            DTOutput("dt_loadings_afe2")
          )
        )
      ),

      br(),

      fluidRow(

        column(
          6,
          card(
            card_header("Communalités comparées"),

            p(
              style = "font-size:0.92rem;color:#555;",
              "Comparez la part de variance des variables représentée par ",
              "les dimensions retenues. En AFE, les communalités concernent ",
              "explicitement la variance commune modélisée."
            ),

            DTOutput("dt_h2_compare")
          )
        ),

        column(
          6,
          card(
            card_header("Variance représentée"),

            p(
              style = "font-size:0.92rem;color:#555;",
              "L'ACP cherche à résumer la variance totale, alors que l'AFE ",
              "porte sur la structure commune. Une différence de variance ",
              "représentée entre les deux approches est donc attendue."
            ),

            DTOutput("dt_var_compare")
          )
        )
      ),

      div(
        style = paste0(
          "background:#f0f7ee;",
          "border-left:4px solid #27ae60;",
          "padding:0.9rem 1rem;",
          "border-radius:0 8px 8px 0;",
          "margin-top:1rem;",
          "font-size:0.95rem;"
        ),

        tags$strong("La distinction essentielle : "),

        "l'ACP et l'AFE peuvent parfois produire des regroupements de ",
        "variables assez semblables, mais elles ne répondent pas à la même ",
        "question. Utilisez l'ACP lorsque l'objectif principal est de réduire ",
        "ou résumer les variables observées; utilisez l'AFE lorsque l'objectif ",
        "est d'étudier des dimensions latentes susceptibles d'expliquer leurs ",
        "relations communes."
      )
    )
  })

  output$dt_loadings_acp <- renderDT({
    res <- res_acp_obj()
    req(!is.null(res))
    nf <- input$n_factors_afe
    lam <- as.data.frame(
      unclass(res$loadings)
    )[, seq_len(min(nf, ncol(
      as.data.frame(unclass(res$loadings))
    ))), drop = FALSE]
    afe_kable(round(lam, 3))
  })

  output$dt_loadings_afe2 <- renderDT({
    res <- res_afe_obj()
    req(!is.null(res))
    lam <- as.data.frame(unclass(res$loadings))
    afe_kable(round(lam, 3))
  })

  output$dt_h2_compare <- renderDT({
    res_afe <- res_afe_obj()
    res_acp <- res_acp_obj()
    req(!is.null(res_afe), !is.null(res_acp))
    nf <- input$n_factors_afe
    h2_acp <- rowSums(as.data.frame(
      unclass(res_acp$loadings)
    )[, seq_len(min(
      nf,
      ncol(as.data.frame(unclass(res_acp$loadings)))
    )),
    drop = FALSE
    ]^2)
    df_h2 <- data.frame(
      Variable = names(res_afe$communality),
      `h² ACP` = round(h2_acp, 3),
      `h² AFE` = round(res_afe$communality, 3),
      Différence = round(h2_acp - res_afe$communality, 3),
      check.names = FALSE
    )
    datatable(df_h2,
      rownames = FALSE,
      options = list(pageLength = 15, searching = FALSE)
    )
  })

  output$dt_var_compare <- renderDT({
  res_afe <- res_afe_obj()
  res_acp <- res_acp_obj()

  req(
    !is.null(res_afe),
    !is.null(res_acp)
  )

  nf <- input$n_factors_afe

  va_afe <- res_afe$Vaccounted
  va_acp <- res_acp$Vaccounted

  nf_afe <- min(
    nf,
    ncol(va_afe)
  )

  nf_acp <- min(
    nf,
    ncol(va_acp)
  )

  # La ligne "Proportion Var" donne la proportion de variance
  # associée à chaque dimension. On additionne seulement cette
  # ligne pour obtenir la proportion totale représentée par
  # les dimensions retenues.
  prop_afe <- sum(
    va_afe[
      "Proportion Var",
      seq_len(nf_afe)
    ],
    na.rm = TRUE
  )

  prop_acp <- sum(
    va_acp[
      "Proportion Var",
      seq_len(nf_acp)
    ],
    na.rm = TRUE
  )

  df_var <- data.frame(
    Approche = c(
      "ACP",
      "AFE"
    ),

    `Nombre de dimensions` = c(
      nf_acp,
      nf_afe
    ),

    `Variance représentée (%)` = round(
      c(
        prop_acp,
        prop_afe
      ) * 100,
      1
    ),

    check.names = FALSE
  )

  datatable(
    df_var,
    rownames = FALSE,
    options = list(
      paging = FALSE,
      searching = FALSE,
      ordering = FALSE,
      info = FALSE,
      autoWidth = TRUE
    ),
    class = "stripe hover"
  )
})

  # ── Fiabilité ────────────────────────────────────────────
  output$fiabilite_ui <- renderUI({
  res <- res_actif()
  df  <- donnees_afe()

  if (
    is.null(res) ||
    is.null(df)
  ) {
    return(
      div(
        class = "alert alert-info",
        "ℹ️ Estimez d'abord une solution dans l'onglet Analyse."
      )
    )
  }

  seuil <- input$seuil_loading %||% 0.30

  tagList(

    div(
      style = paste0(
        "background:#f0f7ff;",
        "border-left:4px solid #185fa5;",
        "padding:0.8rem 1rem;",
        "border-radius:0 8px 8px 0;",
        "margin-bottom:1rem;",
        "font-size:0.95rem;"
      ),

      tags$strong("Que mesure-t-on ici ? "),

      "L'alpha de Cronbach et l'oméga de McDonald décrivent la cohérence ",
      "interne des variables regroupées autour de chaque facteur. Ils ne ",
      "mesurent pas à eux seuls la validité du facteur."
    ),

    div(
      style = paste0(
        "background:#fff8e1;",
        "border-left:4px solid #f39c12;",
        "padding:0.8rem 1rem;",
        "border-radius:0 8px 8px 0;",
        "margin-bottom:1rem;",
        "font-size:0.95rem;"
      ),

      tags$strong("Comment les variables sont-elles regroupées ? "),

      "Pour cette comparaison exploratoire, chaque variable est attribuée ",
      "au facteur sur lequel son loading absolu est le plus élevé, à condition ",
      "que ce loading atteigne le seuil actuellement fixé (",

      tags$strong(
        sprintf("%.2f", seuil)
      ),

      "). Cette attribution constitue une aide à l'exploration et non une ",
      "procédure automatique de construction ou de validation d'une échelle."
    ),

    DTOutput("dt_fiabilite_afe"),

    br(),

    fluidRow(

      column(
        6,

        div(
          style = paste0(
            "background:#f8f9fa;",
            "border-radius:8px;",
            "padding:0.9rem 1rem;",
            "font-size:0.95rem;",
            "height:100%;"
          ),

          tags$h5("Alpha de Cronbach"),

          p(
            "L'alpha résume la cohérence interne des items. Son interprétation ",
            "dépend notamment du nombre d'items, de leurs corrélations et du ",
            "contexte de mesure."
          ),

          p(
            style = "margin-bottom:0;",
            "Une valeur autour de 0,70 est souvent utilisée comme repère, ",
            "mais elle ne constitue pas une frontière universelle entre une ",
            "échelle acceptable et une échelle inadéquate."
          )
        )
      ),

      column(
        6,

        div(
          style = paste0(
            "background:#f8f9fa;",
            "border-radius:8px;",
            "padding:0.9rem 1rem;",
            "font-size:0.95rem;",
            "height:100%;"
          ),

          tags$h5("Oméga de McDonald"),

          p(
            "L'oméga s'appuie sur un modèle factoriel et tient compte du fait ",
            "que les items peuvent contribuer différemment au construit latent."
          ),

          p(
            style = "margin-bottom:0;",
            "Il constitue souvent un complément utile à l'alpha lorsque les ",
            "loadings sont hétérogènes."
          )
        )
      )
    ),

    div(
      style = paste0(
        "background:#f0f7ee;",
        "border-left:4px solid #27ae60;",
        "padding:0.9rem 1rem;",
        "border-radius:0 8px 8px 0;",
        "margin-top:1rem;",
        "font-size:0.95rem;"
      ),

      tags$strong("À retenir : "),

      "une valeur élevée d'alpha ou d'oméga indique une forte cohérence ",
      "interne, mais ne garantit ni l'unidimensionnalité, ni la validité du ",
      "construit. La structure des loadings et l'interprétabilité du facteur ",
      "restent essentielles."
    )
  )
})

  output$dt_fiabilite_afe <- renderDT({
  res <- res_actif()
  df  <- donnees_afe()

  req(
    !is.null(res),
    !is.null(df)
  )

  lam <- as.data.frame(
    unclass(res$loadings)
  )

  seuil <- input$seuil_loading %||% 0.30

  # --------------------------------------------------------
  # Attribution exploratoire des variables
  #
  # Chaque variable est associée à UNE seule dimension :
  # celle où son loading absolu est le plus élevé.
  # Elle n'est retenue que si ce loading principal atteint
  # le seuil d'affichage.
  # --------------------------------------------------------

  loading_max <- apply(
    abs(lam),
    1,
    max,
    na.rm = TRUE
  )

  facteur_principal <- apply(
    abs(lam),
    1,
    which.max
  )

  attribution <- data.frame(
    Variable = rownames(lam),
    Facteur = facteur_principal,
    Loading_max = loading_max,
    stringsAsFactors = FALSE
  )

  attribution <- attribution[
    attribution$Loading_max >= seuil,
    ,
    drop = FALSE
  ]

  # --------------------------------------------------------
  # Fiabilité par groupe de variables
  # --------------------------------------------------------

  resultats <- lapply(
    seq_len(ncol(lam)),
    function(j) {

      items <- attribution$Variable[
        attribution$Facteur == j
      ]

      # Une estimation de cohérence interne avec moins
      # de deux variables n'est pas présentée.
      if (length(items) < 2) {
        return(NULL)
      }

      df_items <- df[
        ,
        items,
        drop = FALSE
      ]

      alpha_res <- tryCatch(
        suppressWarnings(
          psych::alpha(
            df_items,
            check.keys = TRUE
          )
        ),
        error = function(e) NULL
      )

      omega_res <- tryCatch(
        suppressWarnings(
          psych::omega(
            df_items,
            nfactors = 1,
            plot = FALSE
          )
        ),
        error = function(e) NULL
      )

      if (is.null(alpha_res)) {
        return(NULL)
      }

      alpha_val <- alpha_res$total$raw_alpha

      omega_val <- if (!is.null(omega_res)) {
        omega_res$omega.tot
      } else {
        NA_real_
      }

      data.frame(
        Facteur = paste0("F", j),
        `Nb items` = length(items),
        Items = paste(
          items,
          collapse = ", "
        ),
        Alpha = round(
          alpha_val,
          3
        ),
        Oméga = if (
          is.na(omega_val)
        ) {
          NA_real_
        } else {
          round(
            omega_val,
            3
          )
        },
        check.names = FALSE
      )
    }
  )

  df_fid <- do.call(
    rbind,
    Filter(
      Negate(is.null),
      resultats
    )
  )

  if (
    is.null(df_fid) ||
    nrow(df_fid) == 0
  ) {
    return(
      datatable(
        data.frame(
          Message = paste0(
            "Aucun facteur ne comporte au moins deux variables ",
            "attribuées avec un loading principal ≥ ",
            sprintf("%.2f", seuil),
            "."
          )
        ),
        rownames = FALSE,
        options = list(
          paging = FALSE,
          searching = FALSE,
          ordering = FALSE,
          info = FALSE
        )
      )
    )
  }

  datatable(
    df_fid,
    rownames = FALSE,
    options = list(
      paging = FALSE,
      searching = FALSE,
      ordering = FALSE,
      info = FALSE,
      autoWidth = TRUE
    ),
    class = "stripe hover"
  ) |>
    formatRound(
      columns = c(
        "Alpha",
        "Oméga"
      ),
      digits = 3
    )
})

  # ── Syntaxe R ────────────────────────────────────────────
  output$syntaxe_r_afe <- renderText({
    df <- donnees_afe()
    nf <- input$n_factors_afe %||% 2
    met <- input$method_afe %||% "pa"
    rot <- input$rotation_afe %||% "oblimin"
    lines <- c(
      "# ── Analyse Factorielle Exploratoire — R (psych) ──────",
      "library(psych)",
      "",
      "# 1. Charger les données",
      "# df <- read.csv('vos_donnees.csv')",
      "",
      "# 2. Adéquation",
      "R <- cor(df, use='complete.obs')",
      "KMO(R)                    # KMO global et par variable",
      "cortest.bartlett(R, n=nrow(df))  # Test de Bartlett",
      "",
      "# 3. Nombre de facteurs",
      "fa.parallel(df, fm='pa', fa='fa')  # Analyse parallèle",
      "vss(R, n=8, rotate='varimax', fm='pa')  # Test MAP",
      "",
      "# 4. Analyse factorielle",
      sprintf(
        "res <- fa(df, nfactors=%d, fm='%s', rotate='%s')",
        nf, met, rot
      ),
      "print(res$loadings, cutoff=0.30)  # Loadings",
      "print(res$communality)            # Communalités",
      "print(res$Vaccounted)             # Variance expliquée",
      if (rot %in% c("oblimin", "promax", "quartimin", "geominQ")) {
        "print(res$Phi)                    # Corrélations facteurs"
      } else {
        "# Rotation orthogonale — facteurs non corrélés"
      },
      "",
      "# 5. Fiabilité par facteur",
      "# alpha(df[, c('item1','item2','item3')])",
      "",
      "# 6. Comparaison ACP",
      sprintf(
        "res_acp <- principal(df, nfactors=%d, rotate='none')",
        nf
      ),
      "print(res_acp$loadings, cutoff=0.30)"
    )
    paste(lines, collapse = "\n")
  })

  output$syntaxe_efatools <- renderText({
    nf <- input$n_factors_afe %||% 2
    met <- input$method_afe %||% "pa"
    rot <- input$rotation_afe %||% "oblimin"
    met_efa <- toupper(switch(met,
      pa = "PAF",
      ml = "ML",
      uls = "ULS",
      wls = "WLS",
      "PAF"
    ))
    lines <- c(
      "# ── Analyse Factorielle — R (EFAtools) ────────────────",
      "library(EFAtools)",
      "",
      "# Adéquation",
      "BARTLETT(df)   # Test de Bartlett",
      "KMO(df)        # Kaiser-Meyer-Olkin",
      "",
      "# Nombre de facteurs",
      "PARALLEL(df, eigen_type='EFA')  # Analyse parallèle",
      "MAP(df)                         # Test MAP",
      "",
      "# Analyse (implémentation EFAtools)",
      sprintf(
        "res <- EFA(df, n_factors=%d, method='%s',",
        nf, met_efa
      ),
      sprintf("           rotation='%s', type='EFAtools')", rot),
      "print(res)",
      "",
      "# Implémentation SPSS (pour comparaison)",
      sprintf(
        "res_spss <- EFA(df, n_factors=%d, method='%s',",
        nf, met_efa
      ),
      sprintf("               rotation='%s', type='SPSS')", rot),
      "print(res_spss)"
    )
    paste(lines, collapse = "\n")
  })

  output$syntaxe_stata_afe <- renderText({
    nf <- input$n_factors_afe %||% 2
    met <- input$method_afe %||% "pa"
    rot <- input$rotation_afe %||% "oblimin"
    met_stata <- switch(met,
      pa = "pf",
      ml = "ml",
      uls = "uls",
      "pf"
    )
    rot_stata <- switch(rot,
      varimax = "varimax",
      promax = "promax",
      oblimin = "oblimin",
      "varimax"
    )
    lines <- c(
      "* ── Analyse Factorielle Exploratoire — Stata ──────────",
      "",
      "* Charger les données",
      "* use \"vos_donnees.dta\", clear",
      "* import delimited \"vos_donnees.csv\", clear",
      "",
      "* Adéquation (via factormat ou factor)",
      "* (KMO non natif — utiliser R ou SPSS)",
      "",
      "* Analyse factorielle",
      sprintf("factor varlist, %s factors(%d)", met_stata, nf),
      sprintf("rotate, %s", rot_stata),
      "loadingplot          // graphique des loadings",
      "scoreplot            // graphique des scores",
      "",
      "* Fiabilité (alpha de Cronbach)",
      "* alpha item1 item2 item3, item",
      "",
      "* ACP pour comparaison",
      sprintf("pca varlist, components(%d)", nf),
      "scoreplot"
    )
    paste(lines, collapse = "\n")
  })

  output$syntaxe_spss_afe <- renderText({
    nf <- input$n_factors_afe %||% 2
    rot <- input$rotation_afe %||% "oblimin"
    rot_spss <- switch(rot,
      varimax = "VARIMAX",
      promax = "PROMAX",
      oblimin = "OBLIMIN",
      quartimax = "QUARTIMAX",
      "OBLIMIN"
    )
    lines <- c(
      "* ── Analyse Factorielle Exploratoire — SPSS ───────────",
      "",
      "* Adéquation + AFE",
      "FACTOR",
      "  /VARIABLES var1 var2 var3 (liste des variables)",
      "  /MISSING LISTWISE",
      "  /ANALYSIS var1 var2 var3",
      "  /PRINT INITIAL KMO EXTRACTION ROTATION",
      "  /CRITERIA FACTORS(3) ITERATE(25)",
      sprintf("  /EXTRACTION PAF"),
      sprintf("  /ROTATION %s", rot_spss),
      "  /SAVE REG(ALL FAC)  /* scores factoriels */",
      "  /PLOT EIGEN ROTATION.",
      "",
      "* Fiabilité (alpha de Cronbach)",
      "RELIABILITY",
      "  /VARIABLES item1 item2 item3",
      "  /MODEL ALPHA",
      "  /STATISTICS DESCRIPTIVE SCALE",
      "  /SUMMARY TOTAL.",
      "",
      "* Alternative : menu",
      "* Analyze → Dimension Reduction → Factor"
    )
    paste(lines, collapse = "\n")
  })

  # ── Rapport HTML ─────────────────────────────────────────
  output$dl_rapport_afe <- downloadHandler(
    filename = function() {
      paste0("rapport_afe_", format(Sys.Date(), "%Y%m%d"), ".html")
    },
    content = function(file) {
      df <- donnees_afe()
      res <- res_actif()
      si <- source_info()
      req(!is.null(df))
      withProgress(message = "Génération du rapport...", value = 0.3, {
        stamp <- format(Sys.time(), "%Y%m%d%H%M%S")
        tmp_rmd <- file.path(tempdir(), paste0("rapport_afe_", stamp, ".Rmd"))
        tmp_df <- file.path(tempdir(), paste0("df_", stamp, ".rds"))
        tmp_res <- file.path(tempdir(), paste0("res_", stamp, ".rds"))
        tmp_out <- file.path(tempdir(), paste0("rapport_afe_", stamp, ".html"))

        file.copy("rapport_afe.Rmd", tmp_rmd, overwrite = TRUE)
        saveRDS(df, tmp_df)
        saveRDS(res, tmp_res)

        ok <- tryCatch(
          {
            rmarkdown::render(
              input = tmp_rmd,
              output_file = tmp_out,
              params = list(
                res        = res,
                df         = df,
                method     = input$method_afe %||% "pa",
                rotation   = input$rotation_afe %||% "oblimin",
                nfact      = input$n_factors_afe %||% 2,
                seuil      = input$seuil_loading %||% 0.30,
                source_nom = si$nom %||% "",
                source_ref = si$ref %||% "",
                boot_res   = boot_res()
              ),
              envir = new.env(parent = globalenv()),
              quiet = TRUE
            )
            TRUE
          },
          error = function(e) {
            showNotification(paste("Erreur rapport :", e$message),
              type = "error", duration = 10
            )
            FALSE
          }
        )
        incProgress(0.7)
        if (ok && file.exists(tmp_out)) {
          file.copy(tmp_out, file, overwrite = TRUE)
        }
        try(file.remove(c(tmp_df, tmp_res, tmp_rmd)), silent = TRUE)
      })
    }
  )

  output$dl_syntaxe_r <- downloadHandler(
    filename = function() {
      paste0("afe_syntaxe_", format(Sys.Date(), "%Y%m%d"), ".R")
    },
    content = function(file) {
      writeLines(output$syntaxe_r_afe(), file)
    }
  )

  output$dl_donnees_afe <- downloadHandler(
    filename = function() {
      ext <- switch(input$export_fmt_afe,
        csv = "csv",
        dta = "dta",
        sav = "sav"
      )
      paste0("donnees_afe_", format(Sys.Date(), "%Y%m%d"), ".", ext)
    },
    content = function(file) {
      df <- donnees_afe()
      req(!is.null(df))
      tryCatch(
        {
          switch(input$export_fmt_afe,
            csv = write.csv(df, file, row.names = FALSE),
            dta = haven::write_dta(as.data.frame(df), file),
            sav = haven::write_sav(as.data.frame(df), file)
          )
        },
        error = function(e) {
          showNotification(paste("Erreur export :", e$message), type = "error")
        }
      )
    }
  )
}

shinyApp(ui, server)
