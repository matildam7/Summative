#!/bin/bash
#remove xml tags
#remove all occurrences of <em> or </em> 
sed 's/<em>\|<\/em>//g' raw/extracted_articles.tsv > clean/articles.tsv
#remove all remaining occurrences of < and >
#using square brackets so that either < or > matched are replaced 
sed -i 's/[<>]//g' clean/articles.tsv

#check whether any article names are missing
#this command says that for column 2(article name), print the line number when the number of characters is 0 
#store this in a variable called "missing_names"
missing_names=$(awk -F'\t' 'length($2) == 0 {print NR}' clean/articles.tsv)

#display a message if the missing_names variable is empty, and if it isn't empty
#return the lines for which it isn't 
if [ -z $missing_names ]
then 
    echo "No missing article names"
else
    echo "Missing article names: $missing_names"
fi

row_count=$(wc -l clean/articles.tsv)
echo "Number of rows: $row_count"