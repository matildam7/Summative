suppressWarnings(suppressMessages(library(tidyverse)))
suppressWarnings(suppressMessages(library(tidytext)))
suppressWarnings(suppressMessages(library(janitor)))

articles <- read_tsv("clean/articles.tsv", show_col_types = FALSE)

#tidy up the data frame
articles <- articles |> janitor::clean_names()

#remove the square brackets in the titles
tidy_articles <- articles |>
  mutate(title = str_replace_all(title, fixed("["), "")) |>
  mutate(title = str_replace_all(title, fixed("]"), "")) 

#output data frame as a csv file 
write.csv(tidy_articles, "clean/tidy_articles.csv", row.names = FALSE)
#display message to say which article was saved
#used message command instead of print as message is easier to use to combine strings
message("Saved tidy_articles.csv to 'clean' directory, rows: ", nrow(tidy_articles), ", columns: ", ncol(tidy_articles))

#using unnest_tokens to restructure the descriptor terms to have one token per row
#used 'token' to separate each term by |, meaning each term becomes an individual token even if it includes multiple words
tidy_articles_with_term <- tidy_articles |>
  unnest_tokens(output = term, input = descriptor_terms, token = 'regex', pattern="\\|")

#output data frame as a csv file 
write.csv(tidy_articles_with_term, "clean/tidy_articles_with_term.csv", row.names = FALSE)
message("Saved tidy_articles_with_term.csv to 'clean' directory, rows: ", nrow(tidy_articles_with_term), ", columns: ", ncol(tidy_articles_with_term))

#create a data frame with year and number of articles published in that year
#excluding articles with no year present and articles that are due to be published in 2027
article_year <- tidy_articles |> 
  group_by(year) |>
  filter(year !="2027" & year != "N/A") |>
  summarize(
    n = n()) |>
  rename(number_of_articles = n)

#output article counts by year data as a csv
write.csv(article_year, "results/article_counts_by_year.csv", row.names = FALSE)
message("Saved article_counts_by_year.csv to 'results' directory, rows: ", nrow(article_year), ", columns: ", ncol(article_year))
