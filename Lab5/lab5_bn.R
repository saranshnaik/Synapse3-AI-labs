# --------------------------------------------------------
# Lab 5 - Bayesian Networks + Naive Bayes Classification
# Dataset: 2020_bn_nb_data.txt
# --------------------------------------------------------

library(bnlearn)
library(gRain)
library(e1071)

set.seed(123)

# ----------------------------------------------
# 1. Load DATA
# ----------------------------------------------
df <- read.table("c:/Users/Saransh/Desktop/Coding/AI/Lab5/2020_bn_nb_data.txt",
				 header = TRUE, sep = "\t", stringsAsFactors = TRUE)

# Ensure ALL variables are factors (grades + QP)
df[] <- lapply(df, as.factor)

cat("Structure of the dataset:\n")
str(df)


# ----------------------------------------------
# 2. Learn Bayesian Network Structure
# ----------------------------------------------
bn_struct <- hc(df, score = "bic")	 # Hill-climbing
plot(bn_struct)

# Fit CPTs
bn_fit <- bn.fit(bn_struct, df)

cat("\nCPT for PH100:\n")
print(bn_fit$PH100)


# ----------------------------------------------
# 3. Inference:
#	P(PH100 | EC100=DD, IT101=CC, MA101=CD)
# ----------------------------------------------
net_grain <- compile(as.grain(bn_fit))

evidence <- list(
  EC100 = "DD",
  IT101 = "CC",
  MA101 = "CD"
)

query_ev <- setEvidence(net_grain, evidence = evidence)

# FIX: gRain version only supports "marginal"
result <- querygrain(query_ev, nodes = "PH100", type = "marginal")

cat("\nPosterior distribution of PH100 given evidence:\n")
print(result)


# ----------------------------------------------
# 4. Naive Bayes Classifier (features independent)
# ----------------------------------------------
label_col <- "QP"

run_naive <- function(df, runs = 20, train_frac = 0.7) {
  acc <- numeric(runs)
  
  for (i in 1:runs) {
	set.seed(100 + i)
	idx <- sample(nrow(df))
	ntrain <- floor(train_frac * nrow(df))
	
	train <- df[idx[1:ntrain], ]
	test  <- df[idx[(ntrain+1):nrow(df)], ]
	
	feats <- setdiff(names(df), label_col)
	formula <- as.formula(paste(label_col, "~", paste(feats, collapse = "+")))
	
	model <- naiveBayes(formula, data = train)
	pred <- predict(model, test)
	
	acc[i] <- mean(pred == test[[label_col]])
	cat(sprintf("Naive Bayes run %2d: accuracy = %.3f\n", i, acc[i]))
  }
  return(acc)
}

cat("\nRunning Naive Bayes (independent features)...\n")
nb_accs <- run_naive(df)
cat(sprintf("\nMean Accuracy: %.3f (SD=%.3f)\n", mean(nb_accs), sd(nb_accs)))


# ----------------------------------------------
# 5. Dependency-aware BN Classifier
# ----------------------------------------------
run_bn_clf <- function(df, runs = 20, train_frac = 0.7) {
  acc <- numeric(runs)
  label <- "QP"
  feats <- setdiff(names(df), label)
  
  for (i in 1:runs) {
	set.seed(200 + i)
	idx <- sample(nrow(df))
	ntrain <- floor(train_frac * nrow(df))
	
	train <- df[idx[1:ntrain], ]
	test  <- df[idx[(ntrain+1):nrow(df)], ]
	
	# Learn BN on training data with Bayesian smoothing (IMPORTANT)
	bn_s <- hc(train, score = "bic")
	bn_f <- bn.fit(bn_s, train, method = "bayes")   # << FIXED
	g <- compile(as.grain(bn_f))
	
	correct <- 0
	for (r in 1:nrow(test)) {

	  # Build evidence
	  ev <- lapply(as.list(test[r, feats]), as.character)
	  ev_net <- setEvidence(g, evidence = ev)

	  # Safe query
	  qnode <- querygrain(ev_net, nodes = label, type = "marginal")[[1]]

	  # If distribution empty → skip as incorrect
	  if (length(qnode) == 0) {
		next
	  }

	  pred <- names(which.max(qnode))

	  if (pred == as.character(test[r, label])) 
		correct <- correct + 1
	}
	
	acc[i] <- correct / nrow(test)
	cat(sprintf("BN classifier run %2d: accuracy = %.3f\n", i, acc[i]))
  }
  
  return(acc)
}

cat("\nRunning Dependency-aware BN Classifier...\n")
bn_accs <- run_bn_clf(df)
cat(sprintf("\nBN Classifier Mean Accuracy: %.3f (SD=%.3f)\n",
			mean(bn_accs), sd(bn_accs)))

cat("\nDONE.\n")
