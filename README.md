# Applied Health Data Science - Data Science Mini Project

## Background

This project aims to investigate trends in PubMed articles that have "antimicrobial resistance" in their title. Article data was dowloaded, cleaned and analysed to visualise trends in the number of articles published per year, in addition to most common words in article titles and descriptor terms.

## Setup
- All code designed to be run on BluePebble from the Summative directory 
#### 1. 
##### Option A: 
- **scp AHDS_assessment_code_2863500** to BluePebble 
- **unzip AHDS_assessment_code_2863500.zip** 
- **cd AHDS_assessment_code_2863500**
   
***OR*** 

##### Option B:
- clone the github repository: **git clone git@github.com:matildam7/Summative.git** 
- **cd Summative**
    

#### 2. 
**conda env create -f environment.yml** - create conda environment

#### 3. 
**conda activate env_2863500** - activate conda environment

#### 4. 
- To download all articles, set **test: false** in **snakefile_config.yml**
- To download 20 articles, set **test: true** in **snakefile_config.yml**
- Run the pipeline - **snakemake --profile .** 

### Languages and packages used
- Conda - Used to manage the software environment (environment.yml)
- Bash - Downloading, extracting and cleaning the article data
- Entrez Direct - command line tool used to download and extract data for PubMed articles
- R (version 4.4.1) processing and visualisation. R packages used:
    - r-tidyverse (version 2.0.0)
    - r-tidytext (version 0.4.2)
    - r-janitor
    - r-wordcloud (version 2.6)
- Snakemake (version 7.62) - To run the pipeline

## Data summary
Full records for a set of research articles that had "antimicrobial resistance" in their titles were downloaded from PubMed (https://pubmed.ncbi.nlm.nih.gov/), using NCBI E-utilities. This data was downloaded in XML format.

## Project code
### Scripts
- **1_download.sh** - Downloads the set of PubMed articles

- **2_extract_check.sh** - Extract PMID, article title, year, and descriptor name to a tsv file. Check number of rows and columns.

- **3_clean_data.sh** - Remove XML tags and check for missing article names. 

- **4_processing.R** - Process the data to prepare it for visualisation and create csv files showing results for most common descriptor terms, most common article terms per year, and number of articles published per year.

- **5_visualise_data.R** - Create bar graphs showing number of articles published each year and most common descriptor terms used. Create word clouds showing most common words/word pairs in article titles for a selected year.
    - To select a year to create wordclouds for, set:
        - **YEAR:** to **< - year of interest>**  
        - in **snakefile_config.yml**

