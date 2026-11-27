library(tidyverse)
library(tidytext)
library(janitor)
articles <- read_tsv("clean/articles.tsv")

#tidy up the data frame
articles |> janitor::clean_names()

#replace the vertical bars separating the descriptor terms with spaces
#remove the square brackets in the titles
tidy_articles <- articles |>
  mutate(descriptor_terms = str_replace_all(descriptor_terms, fixed("|"), " ")) |>
  mutate(title = str_replace_all(title, fixed("["), "")) |>
  mutate(title = str_replace_all(title, fixed("]"), ""))

#replace hyphens with underscores so that hyphenated words stay together after 
#using unnest_tokens to restructure the descriptor terms to have one token per row
#after restructuring replace the underscores to have hyphens again
tidy_articles_with_term <- tidy_articles |>
  mutate(descriptor_terms = str_replace_all(descriptor_terms, "-", "_")) |>
  unnest_tokens(output = term, input = descriptor_terms) |>
  mutate(term = str_replace_all(term, "_", "-")) 