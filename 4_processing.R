#load in packages without displaying messages or warnings
suppressWarnings(suppressMessages(library(tidyverse)))
suppressWarnings(suppressMessages(library(tidytext)))
suppressWarnings(suppressMessages(library(janitor)))

#read in the extracted article data
articles <- read_tsv("clean/articles.tsv", show_col_types = FALSE)

#tidy up the data frame
articles <- articles |> janitor::clean_names()

#remove the square brackets in the titles by replaceing them with nothing
tidy_articles <- articles |>
  mutate(title = str_replace_all(title, fixed("["), "")) |>
  mutate(title = str_replace_all(title, fixed("]"), "")) 

#output data frame as a csv file 
write.csv(tidy_articles, "clean/tidy_articles.csv", row.names = FALSE)

#display message to say which article was saved using message command instead of print as message is easier to use to combine strings
message("Saved tidy_articles.csv to 'clean' directory, rows: ", nrow(tidy_articles), ", columns: ", ncol(tidy_articles))

#use unnest_tokens to restructure the descriptor terms to have one token per row
#used 'token' to separate each term by |, meaning each term becomes an individual token even if it includes multiple words
tidy_articles_with_term <- tidy_articles |>
  unnest_tokens(output = term, input = descriptor_terms, token = 'regex', pattern="\\|")

#output data frame as a csv file and display message
write.csv(tidy_articles_with_term, "clean/tidy_articles_with_term.csv", row.names = FALSE)
message("Saved tidy_articles_with_term.csv to 'clean' directory, rows: ", nrow(tidy_articles_with_term), ", columns: ", ncol(tidy_articles_with_term))

#create a data frame with the year and number of articles published in that year excluding articles with no year present and articles that are due to be published in 2027
article_year <- tidy_articles |> 
  group_by(year) |>
  filter(year !="2027" & year != "N/A") |>
  summarize(
    n = n()) |>
  rename(number_of_articles = n)

#output article counts by year data as a csv
write.csv(article_year, "results/article_counts_by_year.csv", row.names = FALSE)
message("Saved article_counts_by_year.csv to 'results' directory, rows: ", nrow(article_year), ", columns: ", ncol(article_year))


#define arguments that are taken from the snakefile_config.yml to use later when creating wordclouds
args = commandArgs(trailingOnly = TRUE)
YEAR = as.integer(args)

#get the individual words from article titles, excluding stop words and words that will appear in all title( antimicrobial resistance)
title_words <- tidy_articles |> 
    mutate(title = str_replace_all(title, "-", "_")) |> #keep hyphenated words together by replacing hyphens with underscores
    filter(year==YEAR) |>
    unnest_tokens(word, title) |> #separate each word in article titles
    anti_join(stop_words) |> #remove stop words
    filter(! word %in% c('antimicrobial','resistance')) |> #exclude antimicrobial resistance
    filter(str_detect(word, "[a-z]"))  #remove tokens that don't contain any letters

#find the most common title words and replace underscores with hyphens
words <- title_words |>
    mutate(word = str_replace_all(word, "_", "-")) |>
    count(word, sort=TRUE) |> 
    head(100)  #the 100 most common words
  
#get word pairs from the article titles
title_pairs <- tidy_articles |> 
    mutate(title = str_replace_all(title, "-", "_")) |>
    unnest_tokens(word_pair, title, token = "ngrams", n = 2) |>
    filter(! word_pair %in% c('antimicrobial resistance')) |> 
    filter(year%in%YEAR)

# remove stop words from the title pairs
clean_pairs <- title_pairs |> 
  mutate(word_pair = str_replace_all(word_pair, "_", "-")) |> #replace underscores with hyphens
  	separate(word_pair, into = c("first","second"),
		   sep = " ", remove = FALSE) |> 
  	anti_join(stop_words, by = c("first" = "word")) |>
  	anti_join(stop_words, by = c("second" = "word")) |>
  	filter(str_detect(first, "[a-z]") & 
		 str_detect(second, "[a-z]"))

#find most common word pairs for article titles
common_pairs <- clean_pairs |>
  	count(word_pair, sort=TRUE) |> 
  	head(100) #top 100

#save results as a csv table
results <- tibble('rank' = c(1:100),
                  'word' = words$word,
		  'word_frequency' = words$n,
                  'word_pair' = common_pairs$word_pair,
		  'word_pair_frequency' = common_pairs$n,) |>
           write_csv(paste('results/word_rankings_',
                           YEAR,'.csv',sep=''))

top_word_per_year <- tidy_articles |>
    mutate(title = str_replace_all(title, "-", "_")) |> #keep hyphenated words together
    unnest_tokens(word, title) |>
    anti_join(stop_words) |> #remove stop words
    filter(! word %in% c('antimicrobial','resistance')) |>
    filter(str_detect(word, "[a-z]")) |> #remove tokens that don't contain any letters
    group_by(year) |>
    count(year, word) |>
    slice_max (n, n = 1, with_ties = FALSE) |>
    ungroup()

top_pair_per_year <- tidy_articles |>
    mutate(title = str_replace_all(title, "-", "_")) |> #keep hyphenated words together
    unnest_tokens(word_pair, title, token = "ngrams", n = 2) |>
    filter(!word_pair %in% c('antimicrobial resistance')) |> 
    separate(word_pair, into = c("first","second"), sep = " ", remove = FALSE) |> 
    anti_join(stop_words, by = c("first" = "word")) |>
    anti_join(stop_words, by = c("second" = "word")) |>
    filter(str_detect(first, "[a-z]") & str_detect(second, "[a-z]")) |>
    group_by(year) |>
    mutate(word_pair = str_replace_all(word_pair, "_", "-")) |> #replace underscores with hyphens
    count(year, word_pair) |>
    slice_max (n, n = 1, with_ties = FALSE) |>
    ungroup()

#combine most common word and pair by year in one data frame and save as a csv file to results directory
year_common_terms <- left_join(top_word_per_year, top_pair_per_year, by = "year")
write.csv(year_common_terms, "results/most_common_terms_per_year.csv", row.names = FALSE)
message("Saved most_common_terms_per_year.csv to 'results' directory, rows: ", nrow(year_common_terms), ", columns: ", ncol(year_common_terms))