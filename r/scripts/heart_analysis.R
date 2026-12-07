# heart_analysis.R - external R program called from SAS with PROC R INFILE=
# Reads macro variable SEX, returns MEAN_CHOL and WORK.HEART_SEX
library(dplyr)
library(ggplot2)
sx    <- symget("sex")
heart <- sd2df("sashelp.heart")
names(heart) <- toupper(names(heart))
heart <- heart %>% filter(SEX == sx, !is.na(CHOLESTEROL))
symput("mean_chol", round(mean(heart$CHOLESTEROL), 1))
df2sd(heart, "work.heart_sex")
rplot(ggplot(heart, aes(CHOLESTEROL)) +
        geom_histogram(binwidth = 10, fill = "#0766D1", colour = "white") +
        theme_minimal() + labs(title = paste("Cholesterol distribution -", sx)))
