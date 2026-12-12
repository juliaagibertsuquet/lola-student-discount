# R/02_experiment.R
# Student-discount fairness on LOLA: simulate answers, analyse them, draw the chart.
# Three versions of one listing: A no discount (baseline), B student discount, C student discount + reason.
# Design: BETWEEN-subjects. Each person is randomly assigned ONE version and answers once.
# Today this runs on SIMULATED data with effects we chose ourselves, to test the analysis.
# Later the same analysis runs on the real survey answers (same columns as simulated_answers.csv).
# Run from the project folder:  source("R/02_experiment.R")   or   Rscript R/02_experiment.R

set.seed(2026)
dir.create("outputs", showWarnings = FALSE)

# ---- 1. The design table (the three versions people see) ----
design <- read.csv("experiment/design.csv", stringsAsFactors = FALSE)
stopifnot(
  "design has three versions" = nrow(design) == 3,
  "same listing and day rate in every version" =
    length(unique(design$listing_title)) == 1 && length(unique(design$day_rate_eur)) == 1,
  "A has no discount" = design$student_discount[design$version == "A"] == "no",
  "B and C show the same student price" =
    design$student_price_eur[design$version == "B"] == design$student_price_eur[design$version == "C"],
  "only C gives a reason" =
    sum(nchar(design$reason_text) > 0) == 1 && nchar(design$reason_text[design$version == "C"]) > 0
)

# ---- 2. Simulated answers (NOT real data) ----
# 60 professionals and 60 students. Each person is randomly assigned ONE version (balanced inside each group)
# and answers three fairness items (1-7) and two manipulation checks once.
# Effects we set on purpose (mean fairness on the 1-7 scale):
conditions <- c("no_discount", "discount", "discount_reason")
true_mean <- c(Professional_no_discount = 5.2, Professional_discount = 3.4, Professional_discount_reason = 4.6,
               Student_no_discount      = 4.8, Student_discount      = 5.5, Student_discount_reason      = 5.8)
n_per_group <- 60

people <- data.frame(
  id    = sprintf("sim%03d", 1:(2 * n_per_group)),
  group = rep(c("Professional", "Student"), each = n_per_group)
)
# random assignment of ONE version per person, balanced within each group
people$condition <- NA_character_
for (g in unique(people$group)) {
  idx <- which(people$group == g)
  people$condition[idx] <- sample(rep(conditions, length.out = length(idx)))
}
people$condition <- factor(people$condition, levels = conditions)

key <- paste(people$group, people$condition, sep = "_")
person_effect <- rnorm(nrow(people), 0, 0.6)
sim_item <- function() {
  pmin(pmax(round(true_mean[key] + person_effect + rnorm(nrow(people), 0, 0.7)), 1), 7)
}
people$fair1 <- sim_item()
people$fair2 <- sim_item()
people$fair3 <- sim_item()
people$fairness <- round(rowMeans(people[, c("fair1", "fair2", "fair3")]), 2)

# manipulation checks: mostly correct, some wrong, some "don't remember"
sim_check <- function(truth_yes) {
  truth <- ifelse(truth_yes, "yes", "no")
  wrong <- ifelse(truth_yes, "no", "yes")
  u <- runif(length(truth))
  ifelse(u < 0.90, truth, ifelse(u < 0.95, wrong, "don't remember"))
}
people$mc1 <- sim_check(people$condition != "no_discount")      # saw a student price?
people$mc2 <- sim_check(people$condition == "discount_reason")  # saw a reason?
answers <- people
write.csv(answers, "outputs/simulated_answers.csv", row.names = FALSE)

# ---- 3. Cell means first ----
cell_means <- aggregate(fairness ~ group + condition, data = answers, FUN = mean)
cell_means$fairness <- round(cell_means$fairness, 2)
cell_means$n <- as.vector(table(answers$group, answers$condition)[cbind(cell_means$group, as.character(cell_means$condition))])
print(cell_means)
write.csv(cell_means, "outputs/cell_means.csv", row.names = FALSE)

# ---- 4. Manipulation check: did people notice what their version showed? ----
mc1_ok <- mean(answers$mc1[answers$mc1 != "don't remember"] ==
                 ifelse(answers$condition[answers$mc1 != "don't remember"] != "no_discount", "yes", "no"))
mc2_ok <- mean(answers$mc2[answers$mc2 != "don't remember"] ==
                 ifelse(answers$condition[answers$mc2 != "don't remember"] == "discount_reason", "yes", "no"))
cat(sprintf("Manipulation check correct (excluding 'don't remember'): student price %.0f%%, reason %.0f%%\n",
            100 * mc1_ok, 100 * mc2_ok))

# ---- 5. One model: baseline = no discount ----
# One answer per person, so a plain linear model is appropriate.
model <- lm(fairness ~ condition * group, data = answers)
print(summary(model))
# Does the effect of the version depend on the group? F-test of the two interaction terms.
# This is our research question, so the check below tests it, not just the model fit.
model_additive <- lm(fairness ~ condition + group, data = answers)
interaction_test <- anova(model_additive, model)
print(interaction_test)
interaction_p <- interaction_test[["Pr(>F)"]][2]
b <- coef(model)  # reference cell: Professional, no_discount

# ---- 6. The chart ----
m <- xtabs(fairness ~ condition + group, data = cell_means)
png("outputs/simulated_results.png", width = 1600, height = 1000, res = 160)
bp <- barplot(m, beside = TRUE, ylim = c(1, 7), xpd = FALSE,
              col = c("#1B2A3A", "#9AA8B8", "#E8692E"), border = NA,
              ylab = "Perceived fairness (1-7)",
              main = "Perceived fairness of the listing price (SIMULATED data)",
              legend.text = c("A: no discount", "B: student discount", "C: discount + reason"),
              args.legend = list(x = "topleft", bty = "n"))
text(bp, m + 0.2, labels = format(m, nsmall = 2))
abline(h = 1)
dev.off()

# ---- 7. Checks: pass or fail ----
cm <- function(g, c) cell_means$fairness[cell_means$group == g & cell_means$condition == c]
stopifnot(
  "120 people, one row each" = nrow(answers) == 120 && !any(duplicated(answers$id)),
  "every person has exactly one version" = all(!is.na(answers$condition)),
  "all answers between 1 and 7" = all(unlist(answers[, c("fair1", "fair2", "fair3", "fairness")]) >= 1 &
                                      unlist(answers[, c("fair1", "fair2", "fair3", "fairness")]) <= 7),
  "all three versions present in both groups" = nrow(cell_means) == 6 && all(cell_means$n > 0),
  "manipulation check: most people noticed the student price" = mc1_ok >= 0.8,
  "manipulation check: most people noticed the reason" = mc2_ok >= 0.8,
  "recovered: discount lowers fairness for professionals" =
    cm("Professional", "discount") < cm("Professional", "no_discount"),
  "recovered: reason helps professionals" =
    cm("Professional", "discount_reason") > cm("Professional", "discount"),
  "recovered: discount raises fairness for students" =
    cm("Student", "discount") > cm("Student", "no_discount"),
  "recovered: reason helps students too" =
    cm("Student", "discount_reason") > cm("Student", "discount"),
  "model: discount lowers fairness for professionals (coefficient below 0)" =
    b[["conditiondiscount"]] < 0,
  "model: effect differs by group (interaction coefficients above 0)" =
    b[["conditiondiscount:groupStudent"]] > 0 && b[["conditiondiscount_reason:groupStudent"]] > 0,
  "model: interaction is significant (F-test, p below 0.05)" = interaction_p < 0.05,
  "chart written" = file.exists("outputs/simulated_results.png")
)
cat("All checks passed.\n")
