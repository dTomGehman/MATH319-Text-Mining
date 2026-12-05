#! /usr/bin/Rscript

library(tidyverse)
library(tidytext)
library(topicmodels)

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

# set NAs to 0
comment_sentiment_df = comment_sentiment_df %>% mutate(across(where(is.numeric), ~replace_na(., 0)))

print(comment_sentiment_df, n=100)

# let's see the happiest comments
comment_sentiment_df %>% arrange(desc(total)) %>% head(n=20)

# uncomment if you want the pessimistic ones
#comment_sentiment_df %>% arrange(total) %>% head(n=20)


ggplot(comment_sentiment_df, aes(x=total)) + 
    geom_histogram(bins=101) + 
    xlab("Sentiment score") +
    ylab("Quantity") +
    ggtitle("Distribution of Sentiment Scores for Comments") +
    xlim(-50, 50)
ggsave("comment_hist.png")


# now, quickly repeat this with each reply to the comments.  

replytext = readLines("reply.txt")
reply_df = tibble(comment=1:993337,  text=replytext)
words_df2 = reply_df %>% unnest_tokens(word, text) 
words_df2 = words_df2 %>% anti_join(stop_words)

# get sentiment scores for each word (afinn:  -5 to 5 scale)
word_sentiment_df2 = words_df2 %>% inner_join(get_sentiments("afinn"))
# sum the scores for each comment
sums = word_sentiment_df2 %>% group_by(comment) %>% summarise(total = sum(value))
# join this with the original list of comments
reply_sentiment_df = reply_df %>% left_join(sums, by=join_by(comment))
# set NAs to 0
reply_sentiment_df = reply_sentiment_df %>% mutate(across(where(is.numeric), ~replace_na(., 0)))
print(reply_sentiment_df, n=100)
# let's see the happiest comments
reply_sentiment_df %>% arrange(desc(total)) %>% head(n=20)

# uncomment if you want the pessimistic ones
#reply_sentiment_df %>% arrange(total) %>% head(n=20)

#there is one outlier with a sentiment of -3000.  
ggplot(reply_sentiment_df, aes(x=total)) + 
    geom_histogram(bins=101) + 
    xlab("Sentiment score") +
    ylab("Quantity") +
    ggtitle("Distribution of Sentiment Scores of Replies") +
    xlim(-50, 50)
ggsave("reply_hist.png")

# The distributions are very similar.  
# I used histograms and later decided to adjust the number of bars to 
#   all possible values.  


# Now, we subtract the distributions and plot.  What is the difference between
#  each reply's sentiment and the original comment's?  
comment_sentiment_df = mutate(comment_sentiment_df, diff = reply_sentiment_df$total-total)

ggplot(comment_sentiment_df, aes(x=total)) + 
    geom_histogram(bins=101) + 
    xlab("Sentiment score (difference)") +
    ylab("Quantity") +
    ggtitle("Distribution of Reply Sentiment Scores Subtracted by Comment Scores") +
    xlim(-50, 50)
ggsave("difference_hist.png")

# quick function to print summary stats for each distribution
summarystats = function(column) {
    cat("min, q1, med, mean, q3, max\n", summary(column))
    cat("\nStandard Deviation:", sd(column))
    cat("\nVariance:", var(column), "\n")
}

cat("\n\nSummary stats---------------\n\n\n")
cat("\nComments:  \n\n")
summarystats(comment_sentiment_df$total)
cat("\nReplies:  \n\n")
summarystats(reply_sentiment_df$total)
cat("\nComments - Replies:  \n\n")
summarystats(comment_sentiment_df$diff)

# a slight, positive correlation.  
cat("\nCorrelation between comment sentiment and reply sentiment:  \n")
cor(comment_sentiment_df$total, reply_sentiment_df$total)
cat("\n\n")


# now, a look at LDA

set.seed(1)
# take a sample to reduce overhead; too expensive to do on my pc
com_sample = comment_df[sample(nrow(comment_df), 100000), ]
word_sample = com_sample %>% unnest_tokens(word, text)

# remove stop words, numbers, and other uninformative words
word_sample = anti_join(word_sample, stop_words)
word_sample = filter(word_sample, word!="newlinechar")
word_sample = filter(word_sample, word!="i.imgur.com")
word_sample = filter(word_sample, word!="gt")
word_sample = filter(word_sample, word!="amp")
word_sample = filter(word_sample, word!="http")
word_sample = filter(word_sample, word!="https")
word_sample = filter(word_sample, !grepl("[0-9]", word))

# make the document term matrix
dtm = word_sample %>%
    count(comment, word) %>%
    cast_dtm(document = comment,
         term = word,
         value = n)

# run LDA
# I found that lower values of k are less informative;
#   higher values have a lot of junk topics but a few interesting
#   patterns are still revealed.  
# I saved the output of k=30 to another file because that was
#   expensive to calculate
model = LDA(dtm, k=20, control=list(seed=1))

tidied = tidy(model, matrix="beta")

top_terms <- tidied %>%
    group_by(topic) %>%
    slice_max(beta, n = 15) %>% 
    ungroup() %>%
    arrange(topic, -beta)

print(top_terms, n=300)

