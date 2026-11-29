#!/bin/bash

test=${1} #test is the first argument that is next to 1_download.sh in the snakefile

#find articles with antimicrobial resistance in the title and then 
#use a pipeline to pass these articles found into efetch which downloads 
#the articles into the raw directory into a file called articles.xml and 
#uses the -format flag to make this an xml file
#if statement that downloads 20 articles when test parameter in config
#file is set to true, and downloads all articles if false
if [ "${test,,}" = "true" ] #convert to lowercase
    then esearch -db pubmed -query "antimicrobial resistance[ti]" | 
efetch -format uid > raw/pmids.txt
article_ids=$(head -n 20 raw/pmids.txt)
efetch -db pubmed -id $article_ids -format xml > raw/articles.xml
    else esearch -db pubmed -query "antimicrobial resistance[ti]" | 
efetch -format xml > raw/articles.xml
fi

#expected number of articles variable
expected=$(esearch -db pubmed -query "antimicrobial resistance[ti]" | xtract -pattern ENTREZ_DIRECT -element Count)

#count the number of times that "PubmedArticle" appears in the xml file and store this as a variable
articles=$(grep -c "<PubmedArticle>" raw/articles.xml) 

#this is 17126 which is less than the number of articles found by esearch
#after looking through the xml file, some articles are "PubmedBookArticle"s 
#count the number of times that "PubmedBookArticle" appears in the xml file and store this as a variable
books=$(grep -c "<PubmedBookArticle>" raw/articles.xml)

#add the two variables together to get the total article number and store this in a variable
count=$((articles+books))

#if statement to check whether the correct number of articles were downloaded
if [ "$expected -eq $count" ]
then
    echo "All $count articles were downloaded"
else
    echo "$count of $expected articles downloaded"
fi

#display the message "Article count, followed by the number of articles stored in the count variable"
echo "Article count: $count"