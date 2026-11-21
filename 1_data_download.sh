#!/bin/bash
esearch -db pubmed -query "antimicrobial resistance[ti]" | 
efetch -format xml > raw/articles.xml


articles=$(grep -c "<PubmedArticle>" raw/articles.xml) 
books=$(grep -c "<PubmedBookArticle>" raw/articles.xml) 
count=$((articles+books))
echo "Article count: $count"