#!/bin/bash
mkdir raw/individual_articles #create a directory within the raw directory for the individual article files

#The exit statement causes awk to stop reading any input records when it sees </PubmedArticleSet>, which is at the end of the xml file

#When awk reaches either <PubmedArticle> or <PubmedBookArticle> the new file name is stored in the variable "file"
#the counter ++i adds 1 to the counter i, meaning that a new filename is made each time awk reaches either of the patterns

#the pattern is the variable "file" and the action is to print the lines into the file in variable "file", which is what makes the individual files
awk '/<\/PubmedArticleSet>/ {exit}  
/<PubmedArticle>|<PubmedBookArticle>/ {file="raw/individual_articles/article_"++i".xml";}    
file{print > file;}' raw/articles.xml 

article_count=$(ls raw/individual_articles/ | wc -l) #create a variable called article_count which counts the number of individual files created
echo "Article files: $article_count" #display a message saying "Article files: followed the the contents of the variable article_count (which is the number of individual articles)"