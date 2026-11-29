configfile: "config_summative.yml"
rule all:
    "The default rule"
    input:  "results/figures/articles_per_year.png",
            "results/most_common_terms_per_year.csv",
            "results/figures/most_common_terms.png",
            fig_word_pairs = expand("results/figures/pairwordcloud_{YEAR}.png", YEAR=config["YEAR"]),
            fig_word = expand("results/figures/wordcloud_{YEAR}.png", YEAR=config["YEAR"]),
            word_rankings = expand("results/word_rankings_{YEAR}.csv", YEAR=config["YEAR"])
rule setup:
	      "setup"
	      shell:"""
	      mkdir -p results/figures 
	      """

rule download:
            "Download article data"
            output: "raw/articles.xml"
            shell """
            bash 1_data_download.sh
            """
rule extract:
            "Extract the Year, PMID, title and descriptor terms from article and check rows and columns"
            input: "raw/articles.xml"
            output: "raw/extracted_articles.tsv"
            shell """
            bash 2_extract_check.sh
            """
rule clean:
            "Remove XML tags and check for missing article names"
            input: "raw/extracted/articles.tsv
            output: "clean/articles.tsv"
            shell """
            bash 3_clean_data.sh
            """
rule clean:
            "Remove XML tags and check for missing article names"
            input: "raw/extracted/articles.tsv
            output: "clean/articles.tsv"
            shell """
            bash 3_clean_data.sh
            """
rule processing:
            "Process the article data in R to find most common terms in titles and descriptor terms, and the number of articles published per year"
            input: "clean/articles.tsv"
            output: "clean/tidy_articles.csv",
                  "clean/tidy_articles_with_term.csv",
                  "results/most_common_terms_per_year.csv",
                  "results/article_counts_by_year.csv"
                  word_rankings = expand("results/word_rankings_{YEAR}.csv", YEAR=config["YEAR"])
            shell """
            Rscript 4.processing.R
            """