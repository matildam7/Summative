#------------------------------------------------------------------------------------
#Load in packages and don't display messages or warnings
suppressWarnings(suppressMessages(library(tidyverse)))
suppressWarnings(suppressMessages(library(ggplot2)))
suppressWarnings(suppressMessages(library(wordcloud)))
#------------------------------------------------------------------------------------
#define arguments (taken from the snakefile_config.yml - YEAR: <year>)
args = commandArgs(trailingOnly = TRUE)
  YEAR = as.integer(args)

#------------------------------------------------------------------------------------
#read in the data and save each data frame as an object

tidy_articles <- read.csv("clean/tidy_articles.csv")

#drop non numeric (N/A) values in year column
tidy_articles <- tidy_articles |>
  suppressWarnings(mutate(year = parse_number(year)))

tidy_articles_with_term <- read.csv("clean/tidy_articles_with_term.csv")

article_year <- read.csv("results/article_counts_by_year.csv")

#read in the word ranking data
word_rankings <- read.csv(paste('results/word_rankings_', YEAR,'.csv',sep=''))
#------------------------------------------------------------------------------------

#create a bar chart showing how many articles were published each year
bar_chart <- ggplot(article_year, aes(x=as.factor(year), y=number_of_articles)) +
  geom_bar(stat = "identity", fill = "blue4") +
  labs(x = "Year", y = "Number of articles published",
       title = "Number of antimicrobial resistance articles published per year") +
  theme(axis.text.x = element_text(angle = 90, vjust = 0.5, hjust = 1)) #rotate x-axis labels

#save articles per year bar chart as a png to results/figures directory
ggsave("results/figures/articles_per_year.png", plot = bar_chart, width = 12, height = 5)
message("Saved articles_per_year.png to 'results/figures' directory")
#------------------------------------------------------------------------------------

#plot the most common descriptor terms (across all years) as a bar chart
most_common_terms <- tidy_articles_with_term |>
  count(term, sort = TRUE) |>
  filter(n > 750 & term != "n/a") |>
  mutate(term = reorder(term, n))  |>
  ggplot(aes(term, n)) +
  geom_col() +
  xlab(NULL) +
  coord_flip()

#save descriptor terms bar chart as a png to results/figures directory
ggsave("results/figures/most_common_terms.png", plot = most_common_terms, width = 12, height = 5)
message("Saved most_common_terms.png to 'results/figures' directory")

#------------------------------------------------------------------------------------

#plot wordclouds

#store colour palette information
palette <- brewer.pal(8, "Set2")

#plot wordcloud for article title words
png(paste('results/figures/wordcloud_',YEAR,'.png',sep=''))
wordcloud(word_rankings$word, word_rankings$word_frequency, random.order = FALSE, max.words = 50, colors=palette)
dev.off()

message("Saved wordcloud(single words) to 'results/figures' directory")

#plot wordcloud for article title word pairs
png(paste('results/figures/pairwordcloud_',YEAR,'.png',sep=''))
wordcloud(word_rankings$word_pair, word_rankings$word_pair_frequency,random.order = FALSE,max.words = 50, colors=palette)
dev.off()

message("Saved wordcloud(word pairs) to 'results/figures' directory")