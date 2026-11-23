#!/bin/bash
#check whether any article names are missing
#this command says that for column 2(article name), print the line number when the number of characters is 0  
awk -F'\t' 'length($2) == 0 {print NR}' clean/articles.tsv