#!/bin/bash

#use the xtract command to extract the year and title of each article and create a tsv file inside the clean directory
#using tabs as the separator and adding N/A where data is missing
xtract -input raw/articles.xml -pattern PubmedArticle -sep "\t" -def "N/A" -element MedlineCitation/PMID PubDate/Year ArticleTitle -sep "|" -element DescriptorName > clean/articles.tsv

#add tab separated column names to tsv
# -i edits the original file and 1i means to insert the text before line 1
#\t between each column name means they are tab separated
sed -i '1i pmid\tyear\ttitle\tdescriptor_terms' clean/articles.tsv

#store the number of a rows as a variable
row_count=$(wc -l clean/articles.tsv)
echo "Number of rows: $row_count"

#check that all rows have 4 columns
column_check=$(awk -F'\t' 'NF != 4   {print NR": " NF" columns"}' clean/articles.tsv)

if [ -z "$column_check" ]
then 
    echo "All rows have 4 columns"
else
    echo "Rows that don't have 4 columns: $column_check"
fi

#remove xml tags
#remove all occurrences of <em> or </em> 
 sed -i 's/<em>\|<\/em>//g' clean/articles.tsv
#remove all remaining occurrences of < and >
#using square brackets so that either < or > matched are replaced 
sed -i 's/[<>]//g' clean/articles.tsv
