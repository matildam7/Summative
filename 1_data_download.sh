#!/bin/bash
esearch -db pubmed -query "antimicrobial resistance[ti]" | 
efetch -format xml > raw/articles.xml
