#Load in packages and don't display messages or warnings
suppressWarnings(suppressMessages(library(tidyverse)))
suppressWarnings(suppressMessages(library(ggplot2)))

#read in data and save
tidy_articles <- read.csv("clean/tidy_articles.csv")
tidy_articles_with_term <- read.csv("clean/tidy_articles_with_term.csv")
article_year <- read.csv("results/article_counts_by_year.csv")

#create a bar chart showing how many articles were published each year
ggplot(article_year, aes(x=as.factor(year), y=number_of_articles)) +
  geom_bar(stat = "identity", fill = "blue4") +
  labs(x = "Year", y = "Number of articles published",
       title = "Number of antimicrobial resistance articles published per year") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1))




