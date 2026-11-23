#!/bin/bash

#use the xtract command to extract the year and title of each article and create a tsv file inside the clean directory
#using tabs as the separator and adding N/A where data is missing
xtract -input raw/articles.xml -pattern PubmedArticle -sep "\t" -def "N/A" -element MedlineCitation/PMID ArticleTitle PubDate/Year > clean/articles.tsv

#add header row to tsv 