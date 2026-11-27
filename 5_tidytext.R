library(tidyverse)
library(tidytext)
library(janitor)
library(ggplot2)
articles <- read_tsv("clean/articles.tsv")

#tidy up the data frame
articles |> janitor::clean_names()

#remove the square brackets in the titles
tidy_articles <- articles |>
  mutate(title = str_replace_all(title, fixed("["), "")) |>
  mutate(title = str_replace_all(title, fixed("]"), ""))

#using unnest_tokens to restructure the descriptor terms to have one token per row
#used 'token' to separate each term by |, meaning each term becomes an individual token even if it includes multiple words
tidy_articles_with_term <- tidy_articles |>
  unnest_tokens(output = term, input = descriptor_terms, token = 'regex', pattern="\\|")

