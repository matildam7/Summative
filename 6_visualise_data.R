#Load in packages and don't display messages or warnings
suppressWarnings(suppressMessages(library(tidyverse)))
suppressWarnings(suppressMessages(library(ggplot2)))

#read in data
tidy_articles <- read.csv("clean/tidy_articles.csv")
tidy_articles_with_term <- read.csv("clean/tidy_articles_with_term.csv")
article_year <- read.csv("results/article_counts_by_year.csv")



