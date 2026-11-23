#!/bin/bash
xtract -input raw/articles.xml -pattern PubmedArticle -sep "\t" -def "N/A" -element MedlineCitation/PMID ArticleTitle PubDate/Year > clean/articles.tsv