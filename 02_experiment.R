# R/02_experiment.R
# Student-discount fairness on LOLA: simulate answers, analyse them, draw the chart.
# Three versions of one listing: A no discount (baseline), B student discount, C student discount + reason.
# Today this runs on SIMULATED data with effects we chose ourselves, to test the analysis.
# Later the same analysis runs on the real survey answers.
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
# 40 professionals and 40 students; each person rates all three versions in random order (within-subject).
# Outcome: "The pricing on this listing is fair", 1-7. Effects we set on purpose:
conditions <- c("no_discount", "discount", "discount_reason")
true_mean <- c(Professional_no_discount = 5.2, Professional_discount = 3.4, Professional_discount_reason = 4.6,
               Student_no_discount      = 4.8, Student_discount      = 5.5, Student_discount_reason      = 5.8)
n_per_group <- 40
people <- data.frame(
  id    = sprintf("sim%03d", 1:(2 * n_per_group)),
  group = rep(c("Professional", "Student"), each = n_per_group)
)
people$person_effect <- rnorm(nrow(people), 0, 0.6)

answers <- merge(people, data.frame(condition = conditions))
key <- paste(answers$group, answers$condition, sep = "_")
answers$fairness <- round(true_mean[key] + answers$person_effect + rnorm(nrow(answers), 0, 0.9))
answers$fairness <- pmin(pmax(answers$fairness, 1), 7)
answers$person_effect <- NULL
answers$condition <- factor(answers$condition, levels = conditions)
answers <- answers[order(answers$id, answers$condition), ]
write.csv(answers, "outputs/simulated_answers.csv", row.names = FALSE)

# ---- 3. Cell means first ----
cell_means <- aggregate(fairness ~ group + condition, data = answers, FUN = mean)
cell_means$fairness <- round(cell_means$fairness, 2)
print(cell_means)
write.csv(cell_means, "outputs/cell_means.csv", row.names = FALSE)

# ---- 4. One model: baseline = no discount ----
# (With real data we will also account for repeated answers per person.)
model <- lm(fairness ~ condition * group, data = answers)
print(summary(model))

# ---- 5. The chart ----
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

# ---- 6. Checks: pass or fail ----
cm <- function(g, c) cell_means$fairness[cell_means$group == g & cell_means$condition == c]
stopifnot(
  "80 people, 3 answers each" = nrow(answers) == 240,
  "every person answered all three versions" = all(table(answers$id) == 3),
  "all answers between 1 and 7" = all(answers$fairness >= 1 & answers$fairness <= 7),
  "six cells" = nrow(cell_means) == 6,
  "recovered: discount lowers fairness for professionals" =
    cm("Professional", "discount") < cm("Professional", "no_discount"),
  "recovered: reason helps professionals" =
    cm("Professional", "discount_reason") > cm("Professional", "discount"),
  "chart written" = file.exists("outputs/simulated_results.png")
)
cat("All checks passed.\n")
