#! /usr/bin/Rscript

library(tidyverse)
library(tidytext)

fromtext = readLines("from.txt")
head(fromtext)

comment_df = tibble(comment=1:993337,  text=fromtext)
comment_df

words_df = comment_df %>% unnest_tokens(word, text) 

# We can see that the most common words are stop words
# and newlinechar, which is a placeholder.  
counts = words_df %>% count(word) %>% arrange(desc(n))
counts

data(stop_words)

words_df = words_df %>% anti_join(stop_words)
counts2 = words_df %>% count(word) %>% arrange(desc(n))
head(counts2, n=100)

# interesting to see that 2 and 3 are more common than 1
# other words aren't too surprising to find here.  


# sentiment analysis:  
library(textdata)

# get sentiment scores for each word (afinn:  -5 to 5 scale)
word_sentiment_df = words_df %>% inner_join(get_sentiments("afinn"))

# sum the scores for each comment
sums = word_sentiment_df %>% group_by(comment) %>% summarise(total = sum(value))

# join this with the original list of comments
comment_sentiment_df = comment_df %>% left_join(sums, by=join_by(comment))

print(comment_sentiment_df, n=100)

# let's see the happiest comments
comment_sentiment_df %>% arrange(desc(total)) %>% head(n=20)

# uncomment if you want the pessimistic ones
#comment_sentiment_df %>% arrange(total) %>% head(n=20)

