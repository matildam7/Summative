library(tidyverse)
library(tidytext)
library(janitor)
articles <- read_tsv("clean/articles.tsv")

#tidy up the data frame
articles |> janitor::clean_names()

#remove the vertical bars separating the descriptor terms
#replace hyphens with underscores so that hyphenated words stay together after using unnest_tokens
#to restructure the descriptor terms to have one token per row
tidy_articles <- articles |>
  mutate(descriptor_terms = str_replace_all(descriptor_terms, fixed("|"), " ")) |>
  mutate(descriptor_terms = str_replace_all(descriptor_terms, "-", "_")) |>
  unnest_tokens(output = term, input = descriptor_terms)