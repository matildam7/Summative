configfile: "config_summative.yml"
rule all:
    "The default rule"
    input: "results/figures/articles_per_year.png",
           "results/figures/most_common_terms.png",
           fig_word_pairs = expand("results/figures/pairwordcloud_{YEAR}.png", YEAR=config["YEAR"]),
           fig_word = expand("results/figures/wordcloud_{YEAR}.png", YEAR=config["YEAR"])

rule download:
     "Download article data"
     output: "raw/articles.xml"
     shell """
     bash 1_data_download.sh
     """
