#Load in packages and don't display messages or warnings
suppressWarnings(suppressMessages(library(tidyverse)))
suppressWarnings(suppressMessages(library(tidytext)))
suppressWarnings(suppressMessages(library(ggplot2)))

#read in data and save
tidy_articles <- read.csv("clean/tidy_articles.csv")
tidy_articles <- tidy_articles |>
  suppressWarnings(mutate(year = parse_number(year)))
tidy_articles_with_term <- read.csv("clean/tidy_articles_with_term.csv")
article_year <- read.csv("results/article_counts_by_year.csv")

#create a bar chart showing how many articles were published each year
bar_chart <- ggplot(article_year, aes(x=as.factor(year), y=number_of_articles)) +
  geom_bar(stat = "identity", fill = "blue4") +
  labs(x = "Year", y = "Number of articles published",
       title = "Number of antimicrobial resistance articles published per year") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))

ggsave("results/figures/articles_per_year.png", plot = bar_chart, width = 12, height = 5)

#plot the most common descriptor terms
most_common_terms <- tidy_articles_with_term |>
  count(term, sort = TRUE) |>
  filter(n > 750 & term != "n/a") |>
  mutate(term = reorder(term, n))  |>
  ggplot(aes(term, n)) +
  geom_col() +
  xlab(NULL) +
  coord_flip()
  ggsave("results/figures/most_common_terms.png", plot = most_common_terms, width = 12, height = 5)

  #create a word cloud where you can choose which year to view the most common words in article titles 

  #define arguments
  args = commandArgs(trailingOnly = TRUE)
  YEAR = as.integer(args)
  
  #get the individual words from article titles, excluding stop words and words that will appear in all title( antimicrobial resistance)
  title_words <- tidy_articles |> 
    mutate(title = str_replace_all(title, "-", "_")) |> #keep hyphenated words together
    filter(year==YEAR) |>
    unnest_tokens(word, title) |>
    anti_join(stop_words) |> #remove stop words
    filter(! word %in% c('antimicrobial','resistance')) |>
    filter(str_detect(word, "[a-z]"))  #remove tokens that don't contain any letters

#find the most common title words and replace hyphens
  words <- title_words |>
    mutate(word = str_replace_all(word, "_", "-")) |>
    count(word, sort=TRUE) |> 
    head(100) 
  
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
  