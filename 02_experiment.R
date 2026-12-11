# R/02_experiment.R
# Student-discount fairness on LOLA: simulate answers, analyse them, draw the chart.
# Today this runs on SIMULATED data with effects we chose ourselves, to test the analysis.
# Later the same analysis runs on the real survey answers.
# Run from the project folder:  source("R/02_experiment.R")   or   Rscript R/02_experiment.R

set.seed(2026)
dir.create("outputs", showWarnings = FALSE)

# ---- 1. The design table (the two versions people see) ----
design <- read.csv("experiment/design.csv", stringsAsFactors = FALSE)
stopifnot(
  "design has two versions" = nrow(design) == 2,
  "versions differ only in the reason" =
    all(design[1, c("listing_title", "day_rate_eur", "student_price_eur")] ==
        design[2, c("listing_title", "day_rate_eur", "student_price_eur")])
)

# ---- 2. Simulated answers (NOT real data) ----
# 40 professionals and 40 students; each person rates both versions (within-subject).
# Effects we set on purpose, on a 1-7 fairness scale:
true_mean <- c(Professional_no = 3.4, Professional_yes = 4.6,
               Student_no      = 5.5, Student_yes      = 5.8)
n_per_group <- 40
people <- data.frame(
  id    = sprintf("sim%03d", 1:(2 * n_per_group)),
  group = rep(c("Professional", "Student"), each = n_per_group)
)
people$person_effect <- rnorm(nrow(people), 0, 0.6)

answers <- merge(people, data.frame(reason = c("no", "yes")))
key <- paste(answers$group, answers$reason, sep = "_")
answers$fairness <- round(true_mean[key] + answers$person_effect + rnorm(nrow(answers), 0, 0.9))
answers$fairness <- pmin(pmax(answers$fairness, 1), 7)
answers$person_effect <- NULL
answers <- answers[order(answers$id, answers$reason), ]
write.csv(answers, "outputs/simulated_answers.csv", row.names = FALSE)

# ---- 3. Cell means first ----
cell_means <- aggregate(fairness ~ group + reason, data = answers, FUN = mean)
cell_means$fairness <- round(cell_means$fairness, 2)
print(cell_means)
write.csv(cell_means, "outputs/cell_means.csv", row.names = FALSE)

# ---- 4. One model ----
# (With real data we will also account for repeated answers per person.)
model <- lm(fairness ~ reason * group, data = answers)
print(summary(model))

# ---- 5. The chart ----
m <- xtabs(fairness ~ reason + group, data = cell_means)
png("outputs/simulated_results.png", width = 1600, height = 1000, res = 160)
bp <- barplot(m, beside = TRUE, ylim = c(1, 7), xpd = FALSE,
              col = c("#9AA8B8", "#E8692E"), border = NA,
              ylab = "Perceived fairness (1-7)",
              main = "Perceived fairness of a student discount (SIMULATED data)",
              legend.text = c("No reason", "Reason given"),
              args.legend = list(x = "topleft", bty = "n"))
text(bp, m + 0.2, labels = format(m, nsmall = 2))
abline(h = 1)
dev.off()

# ---- 6. Checks: pass or fail ----
stopifnot(
  "80 people, 2 answers each" = nrow(answers) == 160,
  "every person answered both versions" = all(table(answers$id) == 2),
  "all answers between 1 and 7" = all(answers$fairness >= 1 & answers$fairness <= 7),
  "four cells" = nrow(cell_means) == 4,
  "model recovers: reason helps professionals" =
    cell_means$fairness[cell_means$group == "Professional" & cell_means$reason == "yes"] >
    cell_means$fairness[cell_means$group == "Professional" & cell_means$reason == "no"],
  "chart written" = file.exists("outputs/simulated_results.png")
)
cat("All checks passed.\n")
