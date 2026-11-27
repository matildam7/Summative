#Load in packages and don't display messages or warnings
suppressWarnings(suppressMessages(library(tidyverse)))
suppressWarnings(suppressMessages(library(ggplot2)))

#read in data
read.csv("clean/tidy_articles.csv")
read.csv("clean/tidy_articles_with_term.csv")
read.csv("results/article_counts_by_year.csv")



