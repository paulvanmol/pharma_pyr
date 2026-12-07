# Code for the "R Program" step in a SAS Studio flow
# Upstream: WORK.ADSL -> Query (BMI not missing) -> Table WORK.ADSL_FLOW
library(dplyr)
library(ggplot2)
adsl <- sd2df("work.adsl_flow")
adsl <- adsl %>% mutate(BMICAT = case_when(BMI < 25 ~ "Normal", BMI < 30 ~ "Overweight", TRUE ~ "Obese"))
summary_tbl <- adsl %>% count(TRT01P, BMICAT, name = "N")
df2sd(adsl, "work.adsl_bmicat")
show(summary_tbl, title = "Subjects by treatment and BMI category", count = nrow(summary_tbl))
rplot(ggplot(adsl, aes(TRT01P, fill = BMICAT)) + geom_bar(position = "fill") +
        theme_minimal() + labs(y = "Proportion", fill = "BMI category"))
