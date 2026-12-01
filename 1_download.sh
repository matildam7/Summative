#!/bin/bash

#when test = "true" 20 articles are downloaded, when "false", all articles are downloaded
test=${1} #test is the first argument that is next to 1_download.sh in the snakefile

#use entrez direct e-utilities (esearch and efetch) to find articles with "antimicrobial resistance" in their title
#if statement that downloads 20 articles when test parameter in snakefile_config.yml = "true", and downloads all articles if "false"
if [ "${test,,}" = "true" ] #convert to lowercase
    then esearch -db pubmed -query "antimicrobial resistance[ti]" | #find all articles with "antimicrobial resistance" in the title
efetch -format uid > raw/pmids.txt #download list of these articles pmids
article_ids=$(tail -n 20 raw/pmids.txt) #store the last (most recent) 20 articles pmids in a variable
efetch -db pubmed -id $article_ids -format xml > raw/articles.xml #download full records for the articles whose pmids are stored in $article_ids
    else esearch -db pubmed -query "antimicrobial resistance[ti]" | #if $test is not "true", find all articles with "antimicrobial resistance" in the title
    #use a pipeline to pass the articles found into efetch
efetch -format xml > raw/articles.xml #download all these articles into the raw directory into using the -format flag to download as an xml file
fi

#expected number of articles variable
expected=$(esearch -db pubmed -query "antimicrobial resistance[ti]" | xtract -pattern ENTREZ_DIRECT -element Count) #uses xtract to find the number of individual records(articles) found using esearch

#count the number of times that "PubmedArticle" appears in the xml file and store this as a variable
articles=$(grep -c "<PubmedArticle>" raw/articles.xml) 

#this is fewer than the number of articles found by esearch - after looking through the xml file, some articles are "PubmedBookArticle"s 
#count the number of times that "PubmedBookArticle" appears in the xml file and store this as a variable
books=$(grep -c "<PubmedBookArticle>" raw/articles.xml)

#add the two variables together to get the total article number and store this in a variable
count=$((articles+books))

#if statement to check whether the correct number of articles were downloaded
if [ "$expected -eq $count" ] #if expected count is equal to actual count
then
    echo "All $count articles were downloaded"
else
    echo "$count of $expected articles downloaded"
fi

#display the message "Article count, followed by the number of articles stored in the count variable"
echo "Article count: $count"