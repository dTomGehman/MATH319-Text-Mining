#! /usr/bin/Rscript

library(tidyverse)
library(tidytext)

fromtext = readLines("from.txt")
head(fromtext)

fromtext_df = tibble(comment=1:993337,  text=fromtext)
fromtext_df

words_df = fromtext_df %>% unnest_tokens(word, text) 

counts = words_df %>% count(word) %>% arrange(desc(n))
counts

data(stop_words)

words_df = words_df %>% anti_join(stop_words)
counts2 = words_df %>% count(word) %>% arrange(desc(n))
counts2

