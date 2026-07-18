# ============================================================
# Bibliometric Analysis Workflow
# ============================================================
# Authors: Ana Larissa R. de Freitas and Fábio F. Gama 
# Description:
# This script reproduces the bibliometric, collaboration,
# thematic, and spatial analyses presented in:
#
# "The Role of Brazilian Institutions in Monitoring
# Brazilian Crops Using Radar"
#
# Data source:
# Manually curated database of 30 publications retrieved
# from Scopus and Web of Science.
# R version: 4.5.2
# ============================================================

# ============================================================
# 1. Load Required Packages
# ============================================================

library(tidyverse) # v. 2.0.0
library(lubridate) # v. 1.9.4
library(igraph) # v. 2.2.1  
library(ggraph) # v. 2.2.2
library(tidytext) # v. 0.4.3
library(wordcloud) # v. 2.6 
library(RColorBrewer) # v. 1.1-3
library(sf) # v. 1.0-22 
library(geobr) # v. 1.9.1 
library(ggspatial) # v. 1.1.10
library(ggplot)# v. 2_4.0.1 
library(patchwork) # v. 1.3.2

# ============================================================
# 2. Import and Preprocess Dataset
# ============================================================

# DATASET REQUIREMENTS
#
# Year
# Title
# First.Author
# Co.authors
# Leading.Institution
# Institutions
# Keywords.Index.Term
# Territory.Abbreviation
# Citation.Number.from.Scholar
# Number.of.References
# Source.Title
#
# Variables containing multiple authors, institutions,
# states or keywords must be separated by semicolons (;).
#
# Missing values should be left blank.

# Load bibliographic database
df <- read.csv(
  "data/01_Data.csv",
  stringsAsFactors = FALSE
)

# Standardize column names
names(df) <- make.names(names(df))

# Define temporal phases
df <- df %>%
  mutate(
    Period  = ifelse(
      Year <= 2017,
      "Phase 1 (1997–2017)",
      "Phase 2 (2018–2025)"
    )
  )

# ============================================================
# 3. Leading Institutions
# ============================================================
# Objective:
# Identify the institutions most frequently leading
# SAR-based agricultural studies in Brazil.
#
# Institution origin was classified as:
# - Brazil: state abbreviation (2 characters)
# - International: country abbreviation (3 characters)

institution_rank <- df %>%
  count(Leading.Institution) %>%
  mutate(
    suffix = str_extract_all(
      Leading.Institution,
      "[A-Z]{2,3}$|(?<=, )[A-Z]{2,3}"
    ),
    
    origin = sapply(suffix, function(x){
      if(all(nchar(x) == 2)){
        "Brazil"
      } else if(any(nchar(x) == 3)){
        "International"
      } else{
        "Other"
      }
    })
  )

institution_rank %>%
  arrange(desc(n), Leading.Institution) %>%
  slice_head(n = 20) %>%
  mutate(
    Leading.Institution = factor(
      Leading.Institution,
      levels = rev(Leading.Institution)
    )
  ) %>%
  ggplot(
    aes(
      x = Leading.Institution,
      y = n,
      fill = origin
    )
  ) +
  
  geom_col(width = .7) +
  
  coord_flip() +
  
  scale_fill_manual(
    values = c(
      "Brazil" = "#287832",
      "International" = "#aaafb5",
      "Other" = "white"
    )
  ) +
  
  expand_limits(y = max(institution_rank$n) + 1) +
  
  labs(
    title = "Leading Institutions",
    x = "Leading institution",
    y = "Number of documents",
    fill = "Origin"
  ) +
  
  theme_minimal(base_size = 15) +
  
  theme(
    plot.title = element_text(face = "bold"),
    axis.text.y = element_text(size = 13)
  )

# ============================================================
# 4. Institutional Collaboration Network
# ============================================================
# Objective:
# Build a co-occurrence network of institutions.
#
# Method:
# Institutions listed within the same publication were
# considered collaborators and connected by an edge.
#
# Edge weight:
# Number of publications sharing the same institutional pair.
#
# Node size:
# Network degree (institutional connectivity).
#
# Node color:
# Louvain community detection cluster.

# Prepare institutional data

institution_authors <- df %>%
  select(Title, Institutions) %>%
  separate_rows(Institutions, sep = ";") %>%
  mutate(
    Institutions = str_trim(Institutions)
  ) %>%
  filter(
    !is.na(Institutions),
    Institutions != ""
  )

institution_leaders <- df %>%
  select(Title, Leading.Institution) %>%
  rename(Institutions = Leading.Institution) %>%
  mutate(
    Institutions = str_trim(Institutions)
  ) %>%
  filter(
    !is.na(Institutions),
    Instituições != ""
  )

institution_data <- bind_rows(
  institution_authors,
  institution_leaders
) %>%
  rename(Title = Title)

# Create collaboration edges

edge_list <- lapply(
  split(institution_data, institution_data$Title),
  function(x){
    
    institutions <- unique(x$Institutions)
    
    if(length(institutions) < 2){
      
      return(NULL)
      
    }
    
    as.data.frame(
      t(combn(institutions, 2)),
      stringsAsFactors = FALSE
    )
    
  }
)

edges <- bind_rows(edge_list)

colnames(edges) <- c("from","to")

edges <- edges %>%
  filter(
    !is.na(from),
    !is.na(to),
    from != "",
    to != ""
  ) %>%
  distinct() %>%
  group_by(from,to) %>%
  summarise(
    weight = n(),
    .groups = "drop"
  )

# Build graph

g <- graph_from_data_frame(
  edges,
  directed = FALSE
)

V(g)$degree <- degree(g)
V(g)$cluster <- membership(cluster_louvain(g))

# Compute layout

set.seed(123)

network_layout <- create_layout(
  g,
  layout = "fr"
)

# Plot collaboration network

ggraph(network_layout) +
  
  geom_density_2d_filled(
    aes(
      x = x,
      y = y,
      fill = after_stat(level)
    ),
    alpha = .35
  ) +
  
  geom_edge_link(
    aes(width = weight),
    alpha = .25,
    color = "gray60"
  ) +
  
  geom_node_point(
    aes(
      size = degree,
      color = factor(cluster)
    ),
    alpha = .9
  ) +
  
  geom_node_text(
    aes(label = name),
    repel = TRUE,
    size = 3
  ) +
  
  scale_fill_brewer(
    palette = "Reds",
    name = "Network density"
  ) +
  
  scale_edge_width(
    range = c(.2,2)
  ) +
  
  scale_size(
    range = c(3,10)
  ) +
  
  labs(
    title = "Institutional Collaboration Network",
    color = "Cluster",
    size = "Connectivity",
    edge_width = "Collaboration strength"
  ) +
  
  theme_void() +
  
  theme(
    plot.title = element_text(face = "bold"),
    legend.position = "right"
  )

# ============================================================
# 5. Keyword Analysis
# ============================================================
# Objective:
# Explore the thematic structure of the literature.
#
# Keywords were converted to lowercase,
# separated into individual terms,
# and aggregated by frequency.

# Create a color gradient according to keyword frequency
# Higher frequencies receive darker colors.

keyword_vector <- tolower(
  as.character(df$Keywords.Index.Term)
)

keyword_vector <- unlist(
  strsplit(keyword_vector, ";")
)

keyword_vector <- trimws(keyword_vector)

keyword_table <- table(keyword_vector)

frequency_levels <- sort(
  unique(as.numeric(keyword_table)),
  decreasing = TRUE
)

palette_function <- colorRampPalette(
  c("#191970","#6495ED","#87cccc")
)

keyword_colors <- palette_function(
  length(frequency_levels)
)

word_colors <- keyword_colors[
  match(
    as.numeric(keyword_table),
    frequency_levels
  )
]

layout(
  matrix(c(1,2),1),
  widths = c(3,1)
)

par(mar = c(0,0,0,0))

set.seed(123)

wordcloud(
  words = names(keyword_table),
  freq = as.numeric(keyword_table),
  min.freq = 1,
  max.words = 200,
  random.order = FALSE,
  ordered.colors = TRUE,
  colors = word_colors,
  scale = c(3.5,0.4),
  rot.per = 0.45
)

plot.new()

legend(
  "center",
  legend = frequency_levels,
  fill = keyword_colors,
  border = NA,
  pt.cex = 3,
  y.intersp = 1.2,
  title = "Number of articles",
  title.font = 2,
  bty = "n",
  cex = 0.9
)

# ============================================================
# 6. Author Collaboration Network
# ============================================================
# Objective:
# Identify collaboration patterns among researchers.
#
# Method:
# The first author column was merged with the co-author list
# to reconstruct complete authorship information.
#
# Authors appearing in the same publication were connected
# through pairwise co-authorship links.
#
# Node size:
# Number of publications.
#
# Node color:
# Louvain collaboration cluster.
#
# Node shape:
# Authors who appeared as first author in at least one paper.

# Prepare author database

author_data <- df %>%
  mutate(
    Authors = paste(
      First.Author,
      Co.authors,
      sep = ";"
    )
  ) %>%
  separate_rows(
    Authors,
    sep = ";"
  ) %>%
  mutate(
    Authors = trimws(tolower(Authors)),
    First.Author = trimws(tolower(First.Author)),
    first_author = Authors == First.Author
  ) %>%
  filter(
    !is.na(Authors),
    Authors != ""
  ) %>%
  distinct(
    Title,
    Authors,
    .keep_all = TRUE
  )

# Convert names to title case for figure labels

to_title_case <- function(x){
  
  sapply(
    strsplit(x," "),
    function(words){
      
      paste(
        toupper(substring(words,1,1)),
        tolower(substring(words,2)),
        sep="",
        collapse=" "
      )
    }
  )
}

# Function to build collaboration network

build_author_network <- function(data){
  
  edges <- lapply(
    split(data, data$Title),
    function(x){
      authors <- unique(x$Authors)
      if(length(authors) < 2){
        return(NULL)
      }
      as.data.frame(
        t(combn(authors,2)),
        stringsAsFactors = FALSE
      )
    }
  ) %>%
    bind_rows()
  
  colnames(edges) <- c("from","to")
  
  edges <- edges %>%
    count(
      from,
      to,
      name = "weight"
    )
  
  graph <- graph_from_data_frame(
    edges,
    directed = FALSE
  )
  
  V(graph)$degree <- degree(graph)
  
  V(graph)$cluster <- membership(
    cluster_louvain(graph)
  )
  
  productivity <- data %>%
    count(
      Authors,
      name = "n_articles"
    )
  
  V(graph)$n_articles <- productivity$n_articles[
    match(
      V(graph)$name,
      productivity$Authors
    )
  ]
  
  V(graph)$first_author <- sapply(
    V(graph)$name,
    function(author){
      any(
        data$Authors == author &
          data$first_author
      )
    }
  )
  V(graph)$label <- to_title_case(
    V(graph)$name
  )
  graph
}

# Build complete collaboration network

author_network <- build_author_network(
  author_data
)

# Plot complete collaboration network

ggraph(
  author_network,
  layout = "fr"
) +
  
  geom_edge_link(
    aes(width = weight),
    alpha = .20,
    color = "gray70"
  ) +
  
  geom_node_point(
    
    aes(
      size = n_articles,
      color = factor(cluster),
      shape = first_author
    )
    
  ) +
  
  scale_shape_manual(
    
    values = c(
      "FALSE" = 16,
      "TRUE" = 17
    )
    
  ) +
  
  geom_node_text(
    aes(label = label),
    repel = TRUE,
    size = 2
  ) +
  scale_size(
    range = c(3,12)
  ) +
  theme_void() +
  labs(
    title = "Co-authorship Network",
    color = "Cluster",
    shape = "First author",
    size = "Number of articles",
    edge_width = "Collaboration strength"
  ) +
  theme(
    plot.title = element_text(
      face = "bold"
    )
  )

# ============================================================
# 7. Temporal Evolution of Collaboration Networks
# ============================================================
# Objective:
# Compare collaboration structures before and after
# the widespread availability of Sentinel-1 data.
#
# Phase 1:
# 1997–2017
#
# Phase 2:
# 2018–2025
#
# Networks were generated independently for each period.

author_data <- author_data %>%
  mutate(
    Period = ifelse(
      Year <= 2017,
      "Phase 1 (1997–2017)",
      "Phase 2 (2018–2025)"
    )
  )

network_phase1 <- build_author_network(
  author_data %>%
    filter(
      Period == "Phase 1 (1997–2017)"
    )
)

network_phase2 <- build_author_network(
  author_data %>%
    filter(
      Period == "Phase 2 (2018–2025)"
    )
)

plot_phase1 <- ggraph(
  network_phase1,
  layout = "fr"
) +
  geom_edge_link(
    alpha = .22,
    color = "gray60"
  ) +
  geom_node_point(
    aes(
      size = n_articles,
      color = factor(cluster),
      shape = first_author
    )
  ) +
  scale_shape_manual(
    values = c(
      "FALSE" = 16,
      "TRUE" = 17
    )
  ) +
  geom_node_text(
    aes(label = label),
    repel = TRUE,
    size = 2.7
  ) +
  theme_void() +
  labs(
    title = "Phase 1 (1997–2017)",
    color = "Cluster",
    shape = "First author",
    size = "Number of articles"
  ) +
  theme(
    plot.title = element_text(
      face = "bold"
    )
  )

plot_phase2 <- ggraph(
  network_phase2,
  layout = "fr"
) +
  geom_edge_link(
    alpha = .22,
    color = "gray60"
  ) +
  geom_node_point(
    aes(
      size = n_articles,
      color = factor(cluster),
      shape = first_author
    )
  ) +
  scale_shape_manual(
    values = c(
      "FALSE" = 16,
      "TRUE" = 17
    )
  ) +
  
  geom_node_text(
    aes(label = label),
    repel = TRUE,
    size = 2.7
  ) +
  theme_void() +
  labs(
    title = "Phase 2 (2018–2025)",
    color = "Cluster",
    shape = "First author",
    size = "Number of articles"
  ) +
  theme(
    plot.title = element_text(
      face = "bold"
    )
  )

plot_phase1 + plot_phase2

# ============================================================
# 8. Spatial Distribution of Study Areas
# ============================================================
# Objective:
# Map the geographic distribution of SAR applications
# across Brazilian states.
#
# Studies covering multiple states contributed once
# to each state in order to represent spatial coverage
# rather than publication counts.
#
# Administrative boundaries were obtained from geobr.

df_states <- data.frame(
  
  Year = c(
    2024,2020,2024,2019,2025,2024,2020,2019,
    2001,2025,2025,2025,2023,2019,2019,
    2022,2020,2013,2014,2013,2021,2001,
    2018,2019,2025,2024,2012,2009,1997,2023
  ),
  
  # Defining Brazilian States from Territory Abbreviation
  Brazilian_states = c(
    "RS","RS","SP","MT; AC","SP","SP","MG",
    "MA; TO; PI; BA","SP","SC","SC","MT; BA",
    "MT; BA","MT","SP","SP","SP","PA","SP",
    "SP","RS","BA","MT","SP","GO; MG; SP",
    "SP","BA","BA","PE","MT; SP"
  )
  
)

# Define temporal phases

df_states <- df_states %>%
  
  mutate(
    Period = ifelse(
      Year <= 2017,
      "Phase 1 (1997–2017)",
      "Phase 2 (2018–2025)"
    )
  )

# Expand studies containing multiple states

state_count <- df_states %>%
  separate_rows(
    Brazilian_states,
    sep = ";"
  ) %>%
  mutate(
    Brazilian_states = str_trim(Brazilian_states)
  ) %>%
  count(
    Period,
    Brazilian_states,
    name = "n"
    
  )

# Import Brazilian state boundaries

br_states <- read_state(
  year = 2020
  
)

# Create complete map database

map_data <- expand_grid(
  abbrev_state = unique(br_states$abbrev_state),
  Period = unique(state_count$Period)
) %>%
  left_join(
    br_states,
    by = "abbrev_state"
  ) %>%
  left_join(
    state_count,
    by = c(
      "abbrev_state" = "Estados",
      "Period"
    )
  ) %>%
  
  mutate(
    
    fill_cat = ifelse(
      
      is.na(n),
      
      "No sites",
      
      as.character(n)
      
    ),
    fill_cat = factor(
      fill_cat,
      levels = c(
        "No sites",
        "1",
        "2",
        "3",
        "4",
        "5",
        "6",
        "10"
      )
    )
  ) %>%
  st_as_sf() %>%
  st_transform(4326)

# Plot spatial distribution

ggplot(map_data) +
  geom_sf(
    aes(fill = fill_cat),
    color = "white",
    linewidth = .25
  ) +
  geom_sf_text(
    aes(label = abbrev_state),
    size = 2.4,
    check_overlap = TRUE
  ) +
  annotation_north_arrow(
    location = "bl",
    which_north = "true",
    pad_x = unit(.1,"in"),
    pad_y = unit(.1,"in"),
    style = north_arrow_fancy_orienteering()
  ) +
  facet_wrap(
    ~Period
  ) +
  scale_fill_manual(
    values = c(
      "No sites" = "gray90",
      "1" = "#deebf7",
      "2" = "#9ecae1",
      "3" = "#6baed6",
      "4" = "#4292c6",
      "5" = "#2171b5",
      "6" = "#08519c",
      "10" = "#08306b"
    ),
    drop = FALSE,
    name = "Number of Study Areas"
  ) +
  coord_sf() +
  labs(
    title = "Spatial Distribution of Study Areas Across Brazil"
  ) +
  theme_minimal() +
  theme(
    plot.title = element_text(face = "bold"),
    strip.text = element_text(face = "bold"),
    axis.title = element_blank(),
    panel.grid.major = element_line(color = "gray85")
  )

# ============================================================
# 9. Top Publishing Journals
# ============================================================
# Objective:
# Identify the journals with the largest number of publications
# included in the bibliographic database.
#
# Only the ten most productive journals are displayed.
# ============================================================

# ============================================================
# Standardize journal names
# ============================================================

df <- df %>%
  mutate(
    Source.Title.Normalized = Source.Title %>%
      str_squish() %>%   # Remove extra spaces
      str_trim() %>%     # Remove leading/trailing spaces
      str_to_upper()     # Convert to UPPERCASE
  )

top_journals <- df %>%
  count(Source.Title.Normalized, name = "n_documents") %>%
  slice_max(n_documents, n = 20, with_ties = FALSE) %>%
  mutate(
    Source.Title.Normalized = reorder(
      Source.Title.Normalized,
      n_documents
    )
  )

ggplot(top_journals,
       aes(x = n_documents,
           y = Source.Title.Normalized)) +
  
  geom_col(fill = "#8B4513", width = 0.75) +
  
  scale_x_continuous(
    breaks = seq(0, max(top_journals$n_documents), by = 1),
    expand = expansion(mult = c(0, 0.05))
  ) +
  
  labs(
    title = "Top Publishing Journals",
    x = "Number of Publications",
    y = NULL
  ) +
  
  theme_minimal(base_size = 14) +
  
  theme(
    plot.title = element_text(face = "bold"),
    axis.text.y = element_text(size = 11),
    panel.grid.minor = element_blank()
  )
