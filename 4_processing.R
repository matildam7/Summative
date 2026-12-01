#load in packages without displaying messages or warnings
suppressWarnings(suppressMessages(library(tidyverse)))
suppressWarnings(suppressMessages(library(tidytext)))
suppressWarnings(suppressMessages(library(janitor)))

#read in the article data with extracted columns (PMID, year, title, descriptor term)
articles <- read_tsv("clean/articles.tsv", show_col_types = FALSE)

#tidy up the data frame
articles <- articles |> janitor::clean_names()

#remove the square brackets in the titles by replacing them with nothing
tidy_articles <- articles |>
  mutate(title = str_replace_all(title, fixed("["), "")) |>
  mutate(title = str_replace_all(title, fixed("]"), "")) 

#output tidied article data frame as a csv file
write.csv(tidy_articles, "clean/tidy_articles.csv", row.names = FALSE)

#display message saying which file was saved, where it was saved, and row and column counts
#using message command instead of print as message is easier to use to combine strings
message("Saved tidy_articles.csv to 'clean' directory, rows: ", nrow(tidy_articles), ", columns: ", ncol(tidy_articles))

#use unnest_tokens to restructure the descriptor terms to have one token (individual term) per row
#used 'token' to separate each term by |, meaning each term becomes an individual token even if it includes multiple words
tidy_articles_with_term <- tidy_articles |>
  unnest_tokens(output = term, input = descriptor_terms, token = 'regex', pattern="\\|")

#output data frame as a csv file and display message
write.csv(tidy_articles_with_term, "clean/tidy_articles_with_term.csv", row.names = FALSE)
message("Saved tidy_articles_with_term.csv to 'clean' directory, rows: ", nrow(tidy_articles_with_term), ", columns: ", ncol(tidy_articles_with_term))

#create a data frame showing number of articles published per year
article_year <- tidy_articles |> 
  group_by(year) |>
  filter(year !="2027" & year != "N/A") |> #exclude articles with no year present and ones that are due to be published in 2027
  summarize(
    n = n()) |> #creates column showing group size (number of articles per year)
  rename(number_of_articles = n) 

#output article counts by year data as a csv file and display message
write.csv(article_year, "results/article_counts_by_year.csv", row.names = FALSE)
message("Saved article_counts_by_year.csv to 'results' directory, rows: ", nrow(article_year), ", columns: ", ncol(article_year))


#define arguments that are taken from the snakefile_config.yml to use later when creating wordclouds
args = commandArgs(trailingOnly = TRUE)
YEAR = as.integer(args) 

#get the individual words from article titles and store in a new column 
title_words <- tidy_articles |> 
    mutate(title = str_replace_all(title, "-", "_")) |> #keep hyphenated words together by replacing hyphens with underscores
    filter(year==YEAR) |> #only find words for the year set in snakefile_config.yml
    unnest_tokens(word, title) |> #separate each word in article titles
    anti_join(stop_words) |> #remove stop words
    filter(! word %in% c('antimicrobial','resistance')) |> #exclude antimicrobial resistance
    filter(str_detect(word, "[a-z]"))  #remove tokens that don't contain any letters

#find the most common title words 
words <- title_words |>
    mutate(word = str_replace_all(word, "_", "-")) |> # replace underscores with hyphens
    count(word, sort=TRUE) |> #the number of occurrences of each word, sorted from high to low
    head(100)  #only show the 100 most common words
  
#get word pairs from the article titles
title_pairs <- tidy_articles |> 
    mutate(title = str_replace_all(title, "-", "_")) |> #replace hyphens with underscores
    unnest_tokens(word_pair, title, token = "ngrams", n = 2) |> #separate article titles by pairs of two consecutive words
    filter(! word_pair %in% c('antimicrobial resistance')) |> #exclude any occurrences of "antimicrobial resistance"
    filter(year%in%YEAR) #only do this for the chosen year

# remove stop words from the title pairs
clean_pairs <- title_pairs |> 
  mutate(word_pair = str_replace_all(word_pair, "_", "-")) |> #replace underscores with hyphens
  separate(word_pair, into = c("first","second"), sep = " ", remove = FALSE) |> #separate first and second word in pair with a space
  anti_join(stop_words, by = c("first" = "word")) |> 
  anti_join(stop_words, by = c("second" = "word")) |> 
  filter(str_detect(first, "[a-z]") & 
	str_detect(second, "[a-z]")) #only keep pairs that have letters in either their first or second word

#find the most common word pairs for article titles (in selected year)
common_pairs <- clean_pairs |>
  count(word_pair, sort=TRUE) |> #count the number times a pair appears in article title, show largest at the top
  head(100) #show top 100 pairs

#save results as a csv table
results <- tibble('rank' = c(1:100), #create a tibble with the column rank from 1-100
'word' = words$word, #add word column
'word_frequency' = words$n, #add word frequency column
'word_pair' = common_pairs$word_pair, #add pair column
'word_pair_frequency' = common_pairs$n,) |> #add pair frequency column
write_csv(paste('results/word_rankings_',,YEAR,'.csv',sep=''))
message("Saved word_rankings_YEAR.csv to 'results' directory")


top_word_per_year <- tidy_articles |>
    mutate(title = str_replace_all(title, "-", "_")) |> #replace hyphens with underscore to keep hyphenated words together
    unnest_tokens(word, title) |> #separate article titles by word
    anti_join(stop_words) |> #remove stop words
    filter(! word %in% c('antimicrobial','resistance')) |> #exclude the words "antimicrobial" and "resistance"
    filter(str_detect(word, "[a-z]")) |> #remove tokens that don't contain any letters
    group_by(year) |> 
    count(year, word) |>
    slice_max (n, n = 1, with_ties = FALSE) |> #select the row with the largest value, only return 1 row
    ungroup()

top_pair_per_year <- tidy_articles |>
    mutate(title = str_replace_all(title, "-", "_")) |> #keep hyphenated words together
    unnest_tokens(word_pair, title, token = "ngrams", n = 2) |> #separate article titles by word pair
    filter(!word_pair %in% c('antimicrobial resistance')) |> 
    separate(word_pair, into = c("first","second"), sep = " ", remove = FALSE) |> 
    anti_join(stop_words, by = c("first" = "word")) |>
    anti_join(stop_words, by = c("second" = "word")) |>
    filter(str_detect(first, "[a-z]") & str_detect(second, "[a-z]")) |>
    group_by(year) |>
    mutate(word_pair = str_replace_all(word_pair, "_", "-")) |> #replace underscores with hyphens
    count(year, word_pair) |>
    slice_max (n, n = 1, with_ties = FALSE) |> # #select the row with the largest value, only return 1 row if rows are tied
    ungroup()

#combine the most common word and pair by year in one data frame and save as a csv file to results directory
year_common_terms <- left_join(top_word_per_year, top_pair_per_year, by = "year")
write.csv(year_common_terms, "results/most_common_terms_per_year.csv", row.names = FALSE)
message("Saved most_common_terms_per_year.csv to 'results' directory, rows: ", nrow(year_common_terms), ", columns: ", ncol(year_common_terms))