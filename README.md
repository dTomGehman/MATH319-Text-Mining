## Text Mining Project for MATH319 - Data Science II

### Dataset

The data is a collection of Reddit comments taken from [kaggle](https://www.kaggle.com/datasets/dhruvgarg3/reddit-comments).  There are over 990,000 top-level comments in one file, and a second file contains a reply given to each comment (in order---each comment has one reply). 

### Usage and Files

The datasets are in two text files:  `from.txt` (the comments) and `reply.txt` (the replies to each comment).  All of the code is contained in `runner.R`.  When `runner.R` is run, three image files are produced:  `comment_hist.png`, `reply_hist.png`, and `difference_hist.png`; these are histograms to be described in the next section regarding the sentiment scores of comments, replies, and differences between the two.  A final file, ldaOutput, contains some information that will be discussed in the *Topic Analysis* section.  

### Sentiment Analysis

To start, I unnested the words and counted them to see the most common ones.   

I used AFINN to give a numerical sentiment score of each word, and I totalled the sentiment scores in each comment to get an overall sentiment for the comment.  Words that weren't in the AFINN dataset were just set to 0.  I plotted this distribution (histogram) and printed some summary statistics.  The distribution is tight, with most comments scoring zero, and a mean very close to zero, but slightly negative.  

I repeated this process for the replies.  The replies weren't as negative as the comments but otherwise had a very similar distribution.  I plotted this and also included the comment-reply pairs; these were taken by taking the difference between each pair's scores.  All three histograms look remarkably similar, and the distribution of the third suggests that the first two are largely uncorrelated.  

The `cor()` function demonstrated that the comment sentiments and reply sentiments have a slight positive correlation (r=0.095).  A positive comment is more likely to receive a positive reply, but not by much.  


### Topic Analysis

For analyzing topics, I chose to use Latent Dirichlet Allocation (LDA) on the comment dataset.  As this is an expensive operation, I decided to take a random sample of 100,000 comments instead of the entire set.  
I removed stop words, and after some trial and error, I decided to remove some other tokens, including characters ("newlinechar", "gt", "amp") that frequently appeared and some uninformative words used in links ("i.imgur.com", which is used for inserting many images, as well as "http" and "https").  I also removed any words containing digits 0-9.  

I tried LDA on small values of K, up to 10, and didn't find very sensible results, and I believe that is due to the short length of the comments and the fact that many don't have very much of a topic.  When I tried larger numbers of K, like 20 and 30, I saw more obvious patterns.  `runner.R` has k=20 set, and I saved the results of k=30 to a file, as it took a while to calculate.  The file `ldaOutput` has a snippet of code that generated the model as well as the print out of the tibble (with some words censored).   

Although some topics were meaningless, others did have a visible meaning, as can be seen in the k=30 example.  Topic 1 includes the words "north" "uk" and "american" and "usa" as well as "game", "items", and "time".  I think this topic has some focus on sports and other games (possibly videogames as well).   The next topic includes words like "news", "article", "religion", "muslim"/"islam", "country", "channel", "british", and "support", which clearly points to international news and Islam.  Topic 4 has some connection to entertainment and anime, including "video", "anime", "youtube", "japan", "app".  Topic 16 is connected to some Spanish words (which would be stop words in Spanish but aren't part of the English stop word list).  These include "la", "le", "se", "yo" and "el".  Topics 6 and 23 both indicate some online conversation.  6 includes "comments", "thread", "posted", "pics", "story", "reddit", "edit", and "comic", referencing other Reddict conversations.  23 includes words like "post", "mods", "argue", and "reason".  I think that although LDA would have produced more interesting results on longer chunks of text, this still managed to find some patterns.  


