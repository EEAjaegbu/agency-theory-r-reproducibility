# ==================================================
# AGENCY THEORY RESEARCH
# Author: Ebuka Emmanuel Ajaegbu
# Reproduction of published analysis in R
# ==================================================

# Stage 1: Importing the original dataset

raw_data <- read.csv(
  file.choose(),
  stringsAsFactors = FALSE,
  check.names = FALSE,
  fileEncoding = "UTF-8"
)

# Check the dimension of the imported file
dim(raw_data)

#Examining the variables
names(raw_data)

str(raw_data)


# Total number of missing values
sum(is.na(raw_data))

#We should also check for empty textual responses:
sum(
  sapply(
    raw_data,
    function(x) sum(trimws(x) == "", na.rm = TRUE)
  )
)

#Now check for missing values in each column:
colSums(is.na(raw_data))

#Checking for duplicate observations
sum(duplicated(raw_data))
sum(duplicated(raw_data[[1]]))



#Creating our first data quality report
data_quality <- data.frame(
  
  Respondents = nrow(raw_data),
  
  Variables = ncol(raw_data),
  
  Total_cells = nrow(raw_data) * ncol(raw_data),
  
  Missing_values = sum(is.na(raw_data)),
  
  Blank_values = sum(
    sapply(
      raw_data,
      function(x) sum(trimws(x) == "", na.rm = TRUE)
    )
  ),
  
  Duplicate_rows = sum(duplicated(raw_data)),
  
  Duplicate_timestamps =
    sum(duplicated(raw_data[[1]]))
  
)

data_quality


#Consent and eligibility assessment

table(raw_data[[2]])

# A1: Nigerian financial institution
table(raw_data[[3]])

# A2: At least one year of service
table(raw_data[[4]])

# A3: Sufficient knowledge
table(raw_data[[5]])



#Identify respondents meeting all three eligibility conditions
# Create a working dataset
analysis_data <- raw_data

# Construct logical screening variables
analysis_data$Consent_OK <-
  analysis_data[[2]] == "I agree to participate."

analysis_data$A1_OK <-
  analysis_data[[3]] == "Yes"

analysis_data$A2_OK <-
  analysis_data[[4]] == "Yes"

analysis_data$A3_OK <-
  analysis_data[[5]] == "Yes"

# Strict eligibility condition
analysis_data$Eligible_All <-
  analysis_data$Consent_OK &
  analysis_data$A1_OK &
  analysis_data$A2_OK &
  analysis_data$A3_OK

# Count
sum(analysis_data$Eligible_All)

#Create the three analytical samples
# All consenting respondents
sample_33 <- subset(
  analysis_data,
  Consent_OK
)

# Currently employed in a Nigerian financial institution
sample_23 <- subset(
  analysis_data,
  Consent_OK & A1_OK
)

# Respondents satisfying all three eligibility screens
sample_20 <- subset(
  analysis_data,
  Eligible_All
)

# Check sample sizes
c(
  Primary = nrow(sample_33),
  Financial_Institutions = nrow(sample_23),
  Strict_Eligibility = nrow(sample_20)
)


# Create a screening summary

screening_summary <- data.frame(
  Criterion = c(
    "Consented",
    "Currently in Nigerian FI",
    "At least one year of service",
    "Sufficient knowledge",
    "All three eligibility criteria"
  ),
  Count = c(
    sum(analysis_data$Consent_OK),
    sum(analysis_data$A1_OK),
    sum(analysis_data$A2_OK),
    sum(analysis_data$A3_OK),
    sum(analysis_data$Eligible_All)
  )
)

screening_summary$Percentage <-
  round(screening_summary$Count / 33 * 100, 1)

screening_summary

# Your practical task
screening_summary

c(
  Primary = nrow(sample_33),
  FI = nrow(sample_23),
  Strict = nrow(sample_20)
)


#Create a coding dictionary
likert_map <- c(
  "Strongly disagree" = 1,
  "Disagree" = 2,
  "Neither agree nor disagree" = 3,
  "Agree" = 4,
  "Strongly agree" = 5
)

likert_map

#Select the substantive questionnaire items
items_raw <- raw_data[, 14:51]

dim(items_raw)
head(items_raw)


#Convert the responses into numbers
items_numeric <- items_raw

items_numeric[] <- lapply(
  items_raw,
  function(x) {
    as.numeric(
      likert_map[trimws(x)]
    )
  }
)
head(items_numeric[, 1:5])



# Confirm the dimensions
dim(items_numeric)

# Check for missing values introduced during coding
sum(is.na(items_numeric))

# Confirm every item is numeric
all(sapply(items_numeric, is.numeric))

# Check for invalid scores
all(as.matrix(items_numeric) >= 1 &
      as.matrix(items_numeric) <= 5)

#3.6 Check the frequency distribution
table(unlist(items_numeric))


#3.7 Give the variables shorter names
names(items_numeric) <- c(
  paste0("IAE", 1:9),
  paste0("IA", 1:5),
  paste0("AC", 1:5),
  paste0("MA", 1:6),
  paste0("BI", 1:6),
  paste0("PAC", 1:7)
)

names(items_numeric)

#3.8 Add the coded responses to our working dataset
coded_data <- analysis_data

coded_data[, 14:51] <- items_numeric

names(coded_data)[14:51] <- names(items_numeric)

# Inspect selected coded items
head(
  coded_data[
    c("IAE1", "IA1", "AC1", "MA1", "BI1", "PAC1")
  ]
)


dim(items_numeric)

sum(is.na(items_numeric))

table(unlist(items_numeric))

head(
  coded_data[
    c("IAE1", "IA1", "AC1", "MA1", "BI1", "PAC1")
  ]
)



# ==================================================
# STAGE 4: CONSTRUCT SCORING
# ==================================================

# Define questionnaire items for each construct

construct_items <- list(
  IAE = paste0("IAE", 1:9),
  IA  = paste0("IA", 1:5),
  AC  = paste0("AC", 1:5),
  MA  = paste0("MA", 1:6),
  BI  = paste0("BI", 1:6),
  PAC = paste0("PAC", 1:7)
)

# Create a new working dataset
composite_data <- coded_data

# Calculate each respondent's composite mean

for (construct in names(construct_items)) {
  
  columns <- construct_items[[construct]]
  
  composite_data[[construct]] <- rowMeans(
    composite_data[, columns, drop = FALSE],
    na.rm = FALSE
  )
}


head(
  composite_data[
    c("IAE", "IA", "AC", "MA", "BI", "PAC")
  ]
)


# Reproduce the published descriptive statistics
# Names of the six constructs
constructs <- c(
  "IAE", "IA", "AC", "MA", "BI", "PAC"
)

# Produce descriptive statistics
descriptive_table <- data.frame(
  Construct = constructs,
  
  N = sapply(
    composite_data[constructs],
    length
  ),
  
  Mean = sapply(
    composite_data[constructs],
    mean
  ),
  
  SD = sapply(
    composite_data[constructs],
    sd
  ),
  
  Minimum = sapply(
    composite_data[constructs],
    min
  ),
  
  Maximum = sapply(
    composite_data[constructs],
    max
  )
)

# Remove redundant row names
rownames(descriptive_table) <- NULL

# View results
print(descriptive_table, digits = 6)


#4.7 Verify the published means automatically
# Published means rounded to three decimals

published_means <- c(
  IAE = 4.091,
  IA  = 2.964,
  AC  = 3.176,
  MA  = 3.854,
  BI  = 3.874,
  PAC = 2.965
)

# Means from our R analysis
calculated_means <- sapply(
  composite_data[constructs],
  mean
)

# Compare using published precision
round(calculated_means, 3) == published_means

#Your practical task
head(
  composite_data[
    c("IAE", "IA", "AC", "MA", "BI", "PAC")
  ]
)

print(descriptive_table, digits = 6)

#3. Calculate Information Asymmetry reliability manually
#Step 1 — Extract the five items
IA_items <- coded_data[
  paste0("IA", 1:5)
]

head(IA_items)

#Step 2 — Calculate individual item variances
IA_variances <- sapply(
  IA_items,
  var
)

IA_variances

#Step 3 — Sum the item variances
sum_item_variances <- sum(IA_variances)

sum_item_variances

#Step 4 — Calculate the total score for each respondent
IA_total <- rowSums(IA_items)

head(IA_total)

#Step 5 — Calculate total-score variance
total_variance <- var(IA_total)

total_variance

#Step 6 — Calculate Cronbach's alpha
k <- ncol(IA_items)

alpha_IA <- (k / (k - 1)) *
  (1 - sum_item_variances / total_variance)

alpha_IA

#4. Reproduce all six reliability coefficients
# ==================================================
# STAGE 5: CRONBACH'S ALPHA
# ==================================================

cronbach_manual <- function(data) {
  
  k <- ncol(data)
  
  # Variance of each questionnaire item
  item_variances <- sapply(data, var)
  
  # Total score for each respondent
  total_scores <- rowSums(data)
  
  # Variance of total scores
  total_variance <- var(total_scores)
  
  # Cronbach's alpha
  alpha <- (k / (k - 1)) *
    (1 - sum(item_variances) / total_variance)
  
  return(as.numeric(alpha))
}

#Now calculate the reliability coefficient of each construct:
reliability_table <- data.frame(
  Construct = names(construct_items),
  
  Items = sapply(
    construct_items,
    length
  ),
  
  Cronbach_Alpha = sapply(
    construct_items,
    function(columns) {
      
      cronbach_manual(
        coded_data[, columns, drop = FALSE]
      )
      
    }
  )
)

rownames(reliability_table) <- NULL
alpha_IA
print(reliability_table, digits = 7)


#6.1 Understanding respondent characteristics
#6.2 Begin with professional roles
# STAGE 6: RESPONDENT CHARACTERISTICS

# B1: Primary professional role
role_frequency <- sort(
  table(coded_data[[6]]),
  decreasing = TRUE
)

role_frequency


#6.3 Calculate frequencies and percentages automatically
frequency_table <- function(x) {
  
  frequencies <- sort(
    table(x),
    decreasing = TRUE
  )
  
  result <- data.frame(
    Category = names(frequencies),
    Frequency = as.integer(frequencies),
    Percentage = round(
      100 * as.integer(frequencies) /
        sum(frequencies),
      1
    )
  )
  
  return(result)
}

frequency_table(coded_data[[6]])

#6.4 Analyse institutional governance characteristics
frequency_table(coded_data[[12]])

#B8: Does the institution have a board audit committee or equivalent oversight committee?
frequency_table(coded_data[[13]])


#6.5 Produce the complete respondent profile
# Background variables B1 to B8
profile_columns <- 6:13

# Descriptive names
profile_names <- c(
  "Professional Role",
  "Institution Type",
  "Professional Experience",
  "Length of Service",
  "Organisational Level",
  "Institution Size",
  "Internal Audit Function",
  "Board Audit Committee"
)

# Generate all frequency tables
respondent_profile <- lapply(
  profile_columns,
  function(i) {
    frequency_table(coded_data[[i]])
  }
)

names(respondent_profile) <- profile_names

# Display all tables
respondent_profile

#Your practical task
respondent_profile$`Professional Role`

respondent_profile$`Professional Experience`

respondent_profile$`Board Audit Committee`



# STAGE 7: DISTRIBUTIONAL ANALYSIS

skewness_adjusted <- function(x) {
  
  n <- length(x)
  
  x_mean <- mean(x)
  
  s <- sd(x)
  
  skewness <- (
    n / ((n - 1) * (n - 2))
  ) * sum(
    ((x - x_mean) / s)^3
  )
  
  return(skewness)
}

# Calculate skewness for Internal Audit Effectiveness

skewness_adjusted(composite_data$IAE)


skewness_results <- sapply(
  composite_data[constructs],
  skewness_adjusted
)

round(skewness_results, 4)

# Shapiro-Wilk test for IAE

shapiro.test(composite_data$IAE)



#Calculate the test for all constructs
normality_table <- data.frame(
  
  Construct = constructs,
  
  Skewness = sapply(
    composite_data[constructs],
    skewness_adjusted
  ),
  
  Shapiro_W = sapply(
    composite_data[constructs],
    function(x) unname(shapiro.test(x)$statistic)
  ),
  
  P_value = sapply(
    composite_data[constructs],
    function(x) shapiro.test(x)$p.value
  )
)

rownames(normality_table) <- NULL

print(normality_table, digits = 6)



#6. Visualise the six distributions in R
# Save existing graphical settings
old_par <- par(no.readonly = TRUE)

# Six histograms on one page
par(mfrow = c(2, 3))

for (variable in constructs) {
  
  hist(
    composite_data[[variable]],
    main = paste("Distribution of", variable),
    xlab = "Composite Score",
    col = "lightblue",
    border = "white",
    xlim = c(1, 5)
  )
  
  abline(
    v = mean(composite_data[[variable]]),
    col = "red",
    lwd = 2,
    lty = 2
  )
}

# Restore settings
par(old_par)


#Your next practical task
round(skewness_results, 4)

print(normality_table, digits = 6)

#Calculate Pearson correlations in R
constructs <- c("IAE", "IA", "AC", "MA", "BI", "PAC")

# STAGE 8: CORRELATION ANALYSIS

# Pearson correlation matrix
pearson_matrix <- cor(
  composite_data[constructs],
  method = "pearson"
)

round(pearson_matrix, 4)

#Calculate Spearman correlations
spearman_matrix <- cor(
  composite_data[constructs],
  method = "spearman"
)

round(spearman_matrix, 4)

#Test whether the correlations are statistically significant
# Pearson correlation test

cor.test(
  composite_data$IA,
  composite_data$PAC,
  method = "pearson"
)

# Spearman rank correlation test

cor.test(
  composite_data$IA,
  composite_data$PAC,
  method = "spearman",
  exact = FALSE
)


#Visualise the IA–PAC relationship
plot(
  composite_data$IA,
  composite_data$PAC,
  pch = 19,
  col = "darkblue",
  xlab = "Information Asymmetry",
  ylab = "Principal-Agent Conflict",
  main = "Information Asymmetry vs Principal-Agent Conflict"
)

model <- lm(
  PAC ~ IA,
  data = composite_data
)

abline(
  model,
  col = "red",
  lwd = 2
)

#Your practical task
round(pearson_matrix, 4)

round(spearman_matrix, 4)

cor.test(
  composite_data$IA,
  composite_data$PAC,
  method = "pearson"
)

cor.test(
  composite_data$IA,
  composite_data$PAC,
  method = "spearman",
  exact = FALSE
)


# ==========================================
# STAGE 9: EMPIRICAL HYPOTHESIS 1
# ==========================================

# Fit the regression model
model_EH1 <- lm(
  PAC ~ IA,
  data = composite_data
)

# Display the regression results
summary(model_EH1)


# R-squared from regression
summary(model_EH1)$r.squared

# Squared Pearson correlation
cor(
  composite_data$IA,
  composite_data$PAC
)^2

confint(
  model_EH1,
  level = 0.95
)

## Standardize slope

# Unstandardized slope
B <- coef(model_EH1)["IA"]

# Standard deviations
SD_IA <- sd(composite_data$IA)
SD_PAC <- sd(composite_data$PAC)

# Standardized coefficient
beta_standardized <- B * SD_IA / SD_PAC

beta_standardized



plot(
  composite_data$IA,
  composite_data$PAC,
  pch = 19,
  col = "darkblue",
  xlab = "Information Asymmetry",
  ylab = "Principal-Agent Conflict",
  main = "EH1: Information Asymmetry and Conflict"
)

abline(
  model_EH1,
  col = "red",
  lwd = 2
)


#Your next practical task
summary(model_EH1)

confint(model_EH1)

beta_standardized



# ========================================
# STAGE 9B: EMPIRICAL HYPOTHESIS 2
# ========================================

# Fit the regression model
model_EH2 <- lm(
  AC ~ PAC,
  data = composite_data
)

# Display regression results
summary(model_EH2)

# Obtain 95% confidence intervals
confint(model_EH2)


# Unstandardized regression coefficient
B_EH2 <- coef(model_EH2)["PAC"]

# Standardized coefficient
beta_EH2 <- B_EH2 *
  sd(composite_data$PAC) /
  sd(composite_data$AC)

beta_EH2


plot(
  composite_data$PAC,
  composite_data$AC,
  pch = 19,
  col = "darkblue",
  xlab = "Principal-Agent Conflict",
  ylab = "Agency Costs",
  main = "EH2: Principal-Agent Conflict and Agency Costs"
)

abline(
  model_EH2,
  col = "red",
  lwd = 2
)

#Your practical task
summary(model_EH2)

confint(model_EH2)

beta_EH2


# ==========================================
# STAGE 10: EH3 MEDIATION ANALYSIS
# ==========================================

# Path a: IA associated with PAC
model_a <- lm(
  PAC ~ IA,
  data = composite_data
)

# Total association c: IA associated with AC
model_c <- lm(
  AC ~ IA,
  data = composite_data
)

# Joint model: paths b and c'
model_bc <- lm(
  AC ~ IA + PAC,
  data = composite_data
)

# Examine all three regression models
summary(model_a)

summary(model_c)

summary(model_bc)


#Calculate the indirect association
# Extract path coefficients

a_path <- coef(model_a)[["IA"]]

c_total <- coef(model_c)[["IA"]]

b_path <- coef(model_bc)[["PAC"]]

c_direct <- coef(model_bc)[["IA"]]

# Calculate indirect association
indirect <- a_path * b_path

# Verify the mediation identity
decomposition <- c(
  Total = c_total,
  Direct = c_direct,
  Indirect = indirect,
  Direct_plus_Indirect = c_direct + indirect
)

round(decomposition, 6)

# Your practical task
summary(model_c)

summary(model_bc)

round(decomposition, 6)


# ==========================================
# STAGE 10B: BOOTSTRAP MEDIATION
# ==========================================

set.seed(20260929)

B <- 10000

n <- nrow(composite_data)

boot_indirect <- numeric(B)

for (i in 1:B) {
  
  # Resample complete respondents
  index <- sample(
    1:n,
    size = n,
    replace = TRUE
  )
  
  boot_data <- composite_data[index, ]
  
  # Path a
  boot_model_a <- lm(
    PAC ~ IA,
    data = boot_data
  )
  
  # Paths b and c'
  boot_model_bc <- lm(
    AC ~ IA + PAC,
    data = boot_data
  )
  
  # Extract coefficients
  boot_a <- coef(boot_model_a)[["IA"]]
  
  boot_b <- coef(boot_model_bc)[["PAC"]]
  
  # Calculate the indirect association
  boot_indirect[i] <- boot_a * boot_b
}

# Original indirect association
indirect

# Mean bootstrap indirect association
mean(boot_indirect)

# Bootstrap standard error
sd(boot_indirect)

# Percentile bootstrap confidence interval
quantile(
  boot_indirect,
  probs = c(0.025, 0.975)
)

# Estimated bootstrap bias
mean(boot_indirect) - indirect

#Visualise the bootstrap distribution
hist(
  boot_indirect,
  breaks = 50,
  col = "lightblue",
  border = "white",
  main = "Bootstrap Distribution of the Indirect Association",
  xlab = "Bootstrapped Indirect Association (a x b)"
)

# Original sample estimate
abline(
  v = indirect,
  col = "darkgreen",
  lwd = 2
)

# Bootstrap confidence interval
CI <- quantile(
  boot_indirect,
  c(0.025, 0.975)
)

abline(
  v = CI,
  col = "purple",
  lwd = 2,
  lty = 2
)

# Null value
abline(
  v = 0,
  col = "red",
  lwd = 2,
  lty = 3
)


#Your practical task
indirect

mean(boot_indirect)

sd(boot_indirect)

quantile(boot_indirect, c(0.025, 0.975))

mean(boot_indirect) - indirect


# Proportion of bootstrap estimates at or below zero
mean(boot_indirect <= 0)

# Proportion above zero
mean(boot_indirect > 0)

# Distribution summary
summary(boot_indirect)


# ==========================================
# STAGE 11: EMPIRICAL HYPOTHESIS 4
# ==========================================

# Fit the regression model
model_EH4 <- lm(
  IA ~ IAE,
  data = composite_data
)

# Examine regression results
summary(model_EH4)

# 95% confidence intervals
confint(model_EH4)

# Calculate standardized coefficient
B_EH4 <- coef(model_EH4)[["IAE"]]

beta_EH4 <- B_EH4 *
  sd(composite_data$IAE) /
  sd(composite_data$IA)

beta_EH4

plot(
  composite_data$IAE,
  composite_data$IA,
  pch = 19,
  col = "darkblue",
  xlab = "Internal Audit Effectiveness",
  ylab = "Information Asymmetry",
  main = "EH4: Internal Audit Effectiveness and Information Asymmetry"
)

abline(
  model_EH4,
  col = "red",
  lwd = 2
)


#Your next practical task
summary(model_EH4)

confint(model_EH4)

beta_EH4




# ==========================================
# STAGE 12: EMPIRICAL HYPOTHESIS 5
# ==========================================

# Fit the model
model_EH5 <- lm(
  MA ~ IAE,
  data = composite_data
)

# Regression summary
summary(model_EH5)

# Confidence interval
confint(model_EH5)

# Standardized regression coefficient
B_EH5 <- coef(model_EH5)[["IAE"]]

beta_EH5 <- B_EH5 *
  sd(composite_data$IAE) /
  sd(composite_data$MA)

beta_EH5

##
plot(
  composite_data$IAE,
  composite_data$MA,
  pch = 19,
  col = "darkblue",
  xlab = "Internal Audit Effectiveness",
  ylab = "Managerial Accountability",
  main = "EH5: Internal Audit Effectiveness and Accountability"
)

abline(
  model_EH5,
  col = "red",
  lwd = 2
)


#Your next practical task
summary(model_EH5)

confint(model_EH5)

beta_EH5


# ==========================================
# STAGE 13: EMPIRICAL HYPOTHESIS 6
# Board Independence and Internal Audit Effectiveness
# ==========================================

# Fit the regression
model_EH6 <- lm(
  IAE ~ BI,
  data = composite_data
)

# Examine the regression results
summary(model_EH6)

# Obtain 95% confidence intervals
confint(model_EH6)

# Calculate the standardized coefficient
B_EH6 <- coef(model_EH6)[["BI"]]

beta_EH6 <- B_EH6 *
  sd(composite_data$BI) /
  sd(composite_data$IAE)

beta_EH6

#Visualise the relationship
plot(
  composite_data$BI,
  composite_data$IAE,
  pch = 19,
  col = "darkblue",
  xlab = "Board Independence",
  ylab = "Internal Audit Effectiveness",
  main = "EH6: Board Independence and Internal Audit Effectiveness"
)

abline(
  model_EH6,
  col = "red",
  lwd = 2
)


#Your practical task
summary(model_EH6)

confint(model_EH6)

beta_EH6


# ==========================================
# STAGE 14: EMPIRICAL HYPOTHESIS 7
# Board Independence and Managerial Accountability
# ==========================================

# Fit the regression model
model_EH7 <- lm(
  MA ~ BI,
  data = composite_data
)

# Display regression results
summary(model_EH7)

# Obtain 95% confidence intervals
confint(model_EH7)

# Calculate standardized regression coefficient
B_EH7 <- coef(model_EH7)[["BI"]]

beta_EH7 <- B_EH7 *
  sd(composite_data$BI) /
  sd(composite_data$MA)

beta_EH7


plot(
  composite_data$BI,
  composite_data$MA,
  pch = 19,
  col = "darkblue",
  xlab = "Board Independence",
  ylab = "Managerial Accountability",
  main = "EH7: Board Independence and Managerial Accountability"
)

abline(
  model_EH7,
  col = "red",
  lwd = 2
)


#Your practical task
summary(model_EH7)

confint(model_EH7)

beta_EH7



# ==========================================
# STAGE 15: EH8 MODERATION ANALYSIS
# ==========================================

moderation_data <- composite_data

# Mean-centre IAE
moderation_data$IAE_c <-
  moderation_data$IAE -
  mean(moderation_data$IAE)

# Mean-centre BI
moderation_data$BI_c <-
  moderation_data$BI -
  mean(moderation_data$BI)

# Check centred means
mean(moderation_data$IAE_c)

mean(moderation_data$BI_c)

#Create the interaction term
moderation_data$IAE_BI <-
  moderation_data$IAE_c *
  moderation_data$BI_c

# Inspect the first six respondents
head(
  moderation_data[
    c("IAE", "BI", "IAE_c", "BI_c", "IAE_BI")
  ]
)

#Estimate the moderation model
model_EH8 <- lm(
  MA ~ IAE_c + BI_c + IAE_BI,
  data = moderation_data
)

summary(model_EH8)

confint(model_EH8)



# Model without interaction
model_no_interaction <- lm(
  MA ~ IAE_c + BI_c,
  data = moderation_data
)

# Compare R-squared
R2_without <- summary(model_no_interaction)$r.squared

R2_with <- summary(model_EH8)$r.squared

delta_R2 <- R2_with - R2_without

c(
  R2_without = R2_without,
  R2_with = R2_with,
  Delta_R2 = delta_R2
)

# Nested model comparison
anova(model_no_interaction, model_EH8)


#Your next practical task
summary(model_EH8)

confint(model_EH8)

c(
  R2_without = R2_without,
  R2_with = R2_with,
  Delta_R2 = delta_R2
)

anova(model_no_interaction, model_EH8)


# ==========================================
# STAGE 16: JOINT GOVERNANCE REGRESSION
# ==========================================

model_joint <- lm(
  MA ~ BI + IAE,
  data = composite_data
)

# Full regression results
summary(model_joint)

# 95% confidence intervals
confint(model_joint)




# Compare BI alone with BI + IAE

model_BI_only <- lm(
  MA ~ BI,
  data = composite_data
)

R2_BI <- summary(model_BI_only)$r.squared

R2_joint <- summary(model_joint)$r.squared

c(
  BI_only = R2_BI,
  BI_and_IAE = R2_joint,
  Additional_R2 = R2_joint - R2_BI
)

# Formal comparison
anova(model_BI_only, model_joint)

install.packages(c("sandwich", "lmtest"))



# ==========================================
# STAGE 17: HC3 ROBUST INFERENCE
# ==========================================

library(sandwich)
library(lmtest)

# EH5 already estimated:
# model_EH5 <- lm(MA ~ IAE, data = composite_data)

# Conventional OLS inference
summary(model_EH5)

# HC3 covariance matrix
hc3_cov <- vcovHC(
  model_EH5,
  type = "HC3"
)

# HC3 coefficient tests
# Normal reference matches the published Python analysis
hc3_result <- coeftest(
  model_EH5,
  vcov. = hc3_cov,
  df = Inf
)

hc3_result


# HC3 standard error for IAE
hc3_se <- sqrt(
  diag(hc3_cov)
)["IAE"]

# Extract coefficient
hc3_B <- coef(model_EH5)["IAE"]

# Normal-reference 95% confidence interval
hc3_CI <- hc3_B +
  c(-1, 1) * qnorm(0.975) * hc3_se

hc3_se

hc3_CI


# ==========================================
# STAGE 18: HC3 FOR EH6 AND EH7
# ==========================================

# EH6: Board Independence -> Internal Audit Effectiveness

hc3_EH6 <- coeftest(
  model_EH6,
  vcov. = vcovHC(model_EH6, type = "HC3"),
  df = Inf
)

hc3_EH6


# EH7: Board Independence -> Managerial Accountability

hc3_EH7 <- coeftest(
  model_EH7,
  vcov. = vcovHC(model_EH7, type = "HC3"),
  df = Inf
)

hc3_EH7



# Function to calculate HC3 confidence intervals
hc3_ci <- function(model) {
  
  V <- vcovHC(model, type = "HC3")
  
  estimates <- coef(model)
  robust_se <- sqrt(diag(V))
  
  lower <- estimates - qnorm(0.975) * robust_se
  upper <- estimates + qnorm(0.975) * robust_se
  
  data.frame(
    Estimate = estimates,
    HC3_SE = robust_se,
    Lower_95 = lower,
    Upper_95 = upper
  )
}

# EH6 confidence intervals
hc3_ci(model_EH6)

# EH7 confidence intervals
hc3_ci(model_EH7)


#Your next practical task
hc3_EH6

hc3_EH7

hc3_ci(model_EH6)

hc3_ci(model_EH7)



# ==========================================
# STAGE 19: REGRESSION DIAGNOSTICS
# ==========================================

diagnostics_EH5 <- data.frame(
  Respondent = seq_len(nobs(model_EH5)),
  IAE = composite_data$IAE,
  MA = composite_data$MA,
  Predicted_MA = fitted(model_EH5),
  Residual = residuals(model_EH5),
  Studentized_Residual = rstudent(model_EH5),
  Leverage = hatvalues(model_EH5),
  Cooks_D = cooks.distance(model_EH5)
)

# Inspect the first six observations
head(diagnostics_EH5)



# Sort observations by Cook's distance
top_influential <- diagnostics_EH5[
  order(-diagnostics_EH5$Cooks_D),
]

# Display five largest
head(top_influential, 5)


n <- nobs(model_EH5)

p <- length(coef(model_EH5))

cook_cutoff <- 4 / n
leverage_cutoff <- 2 * p / n

cook_cutoff
leverage_cutoff

# Flag observations for inspection
flagged_EH5 <- subset(
  diagnostics_EH5,
  Cooks_D > cook_cutoff |
    Leverage > leverage_cutoff |
    abs(Studentized_Residual) > 3
)

flagged_EH5



# Display three diagnostic plots
par(mfrow = c(2, 2))

plot(
  model_EH5,
  which = c(1, 2, 4, 5)
)

# Restore normal plot layout
par(mfrow = c(1, 1))



head(top_influential, 5)

flagged_EH5

bptest(model_EH5)


# ==========================================
# STAGE 20: LEAVE-ONE-OUT SENSITIVITY
# ==========================================

library(sandwich)
library(lmtest)

# Function to examine a specified dataset
check_EH5 <- function(data) {
  
  model <- lm(MA ~ IAE, data = data)
  
  robust <- coeftest(
    model,
    vcov. = vcovHC(model, type = "HC3"),
    df = Inf
  )
  
  c(
    Sample_Size = nrow(data),
    Coefficient = coef(model)[["IAE"]],
    OLS_p = summary(model)$coefficients["IAE", 4],
    HC3_SE = robust["IAE", 2],
    HC3_p = robust["IAE", 4],
    R_squared = summary(model)$r.squared
  )
}

# Compare full sample and exclusions
results <- rbind(
  Full_Sample = check_EH5(composite_data),
  
  Without_28 = check_EH5(
    composite_data[-28, ]
  ),
  
  Without_26 = check_EH5(
    composite_data[-26, ]
  ),
  
  Without_21 = check_EH5(
    composite_data[-21, ]
  )
)

round(results, 6)


# ==============================================
# STAGE 21: SAMPLE ELIGIBILITY
# ==============================================

# Confirm both datasets have the same respondents
stopifnot(
  nrow(coded_data) == nrow(composite_data)
)

# Extract screening responses
A1 <- trimws(as.character(coded_data[[3]]))
A2 <- trimws(as.character(coded_data[[4]]))
A3 <- trimws(as.character(coded_data[[5]]))

# Full sample
sample_33 <- composite_data

# Currently in Nigerian financial institutions
sample_23 <- composite_data[
  A1 == "Yes",
  ,
  drop = FALSE
]

# Meets all three eligibility criteria
sample_20 <- composite_data[
  A1 == "Yes" &
    A2 == "Yes" &
    A3 == "Yes",
  ,
  drop = FALSE
]

# Verify sample sizes
c(
  Full = nrow(sample_33),
  Financial_Institutions = nrow(sample_23),
  Strictly_Eligible = nrow(sample_20)
)


# Define the models
models <- list(
  "IA -> PAC" = PAC ~ IA,
  "PAC -> AC" = AC ~ PAC,
  "IAE -> MA" = MA ~ IAE,
  "BI -> IAE" = IAE ~ BI,
  "BI -> MA" = MA ~ BI
)

# Function to analyse a sample
analyse_sample <- function(data, sample_name) {
  
  results <- lapply(names(models), function(name) {
    
    model <- lm(
      models[[name]],
      data = data
    )
    
    result <- summary(model)
    
    # Extract the slope (second coefficient)
    data.frame(
      Sample = sample_name,
      N = nrow(data),
      Relationship = name,
      B = coef(model)[2],
      P_value = result$coefficients[2, 4],
      R_squared = result$r.squared,
      row.names = NULL
    )
  })
  
  do.call(rbind, results)
}

# Run all three analyses
eligibility_results <- rbind(
  analyse_sample(sample_33, "All 33"),
  analyse_sample(sample_23, "Financial institutions 23"),
  analyse_sample(sample_20, "Strictly eligible 20")
)

# Display results
print(
  eligibility_results,
  row.names = FALSE,
  digits = 6
)




# Confirm the sample counts
c(
  Full = nrow(sample_33),
  Financial_Institutions = nrow(sample_23),
  Strictly_Eligible = nrow(sample_20)
)

# Display the full comparison
print(
  eligibility_results,
  row.names = FALSE,
  digits = 6
)


# ============================================
# STAGE 23: MEDIATION SENSITIVITY ANALYSIS
# ============================================

mediation_bootstrap <- function(data,
                                B = 10000,
                                seed = 20260929) {
  
  set.seed(seed)
  
  n <- nrow(data)
  
  # Original regression models
  model_a <- lm(PAC ~ IA, data = data)
  model_c <- lm(AC ~ IA, data = data)
  model_bc <- lm(AC ~ IA + PAC, data = data)
  
  # Extract original coefficients
  a <- coef(model_a)[["IA"]]
  b <- coef(model_bc)[["PAC"]]
  c_total <- coef(model_c)[["IA"]]
  c_direct <- coef(model_bc)[["IA"]]
  
  indirect <- a * b
  
  # Bootstrap resampling
  boot_indirect <- numeric(B)
  
  for (i in seq_len(B)) {
    
    index <- sample(
      seq_len(n),
      size = n,
      replace = TRUE
    )
    
    boot_data <- data[index, , drop = FALSE]
    
    boot_a <- lm(
      PAC ~ IA,
      data = boot_data
    )
    
    boot_bc <- lm(
      AC ~ IA + PAC,
      data = boot_data
    )
    
    boot_indirect[i] <-
      coef(boot_a)[["IA"]] *
      coef(boot_bc)[["PAC"]]
  }
  
  # Percentile confidence interval
  CI <- quantile(
    boot_indirect,
    probs = c(0.025, 0.975)
  )
  
  data.frame(
    N = n,
    Path_a = a,
    Path_b = b,
    Total_c = c_total,
    Direct_cprime = c_direct,
    Indirect_ab = indirect,
    CI_Lower = unname(CI[1]),
    CI_Upper = unname(CI[2]),
    Proportion_Positive = mean(boot_indirect > 0),
    Excludes_Zero = (
      CI[1] > 0 || CI[2] < 0
    )
  )
}




# Full original sample
mediation_33 <- mediation_bootstrap(
  sample_33
)

# Financial-institution respondents
mediation_23 <- mediation_bootstrap(
  sample_23
)

# Strictly eligible respondents
mediation_20 <- mediation_bootstrap(
  sample_20
)

# Combine results
mediation_comparison <- rbind(
  "All 33" = mediation_33,
  "FI 23" = mediation_23,
  "Strict 20" = mediation_20
)

round(mediation_comparison, 6)