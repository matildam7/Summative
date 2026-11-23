#!/bin/bash
xtract -input raw/individual_articles/article_1.xml -pattern PubmedArticle -sep "\t" -def "N/A" -element MedlineCitation/PMID ArticleTitle -DATE PubDate/Year > test.tsv