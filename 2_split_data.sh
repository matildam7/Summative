#!/bin/bash
mkdir raw/individual_articles
awk '/<\/PubmedArticleSet>/ {exit}
/<PubmedArticle>|<PubmedBookArticle>/ {file="raw/individual_articles/article_"++i".xml";}
file{print > file;}' raw/articles.xml

article_count=$(ls raw/individual_articles/ | wc -l)
echo "Article files: $article_count"