# Codebook: simulated_answers.csv

File: `outputs/simulated_answers.csv`, written by `R/02_experiment.R`.
These data are **SIMULATED** (120 made-up people). The effects were set by us to test the analysis. They are not a result.
The real survey answers will use the same columns. One row per person.

| Column | Type | Values | Meaning | Source in survey/items.csv |
|---|---|---|---|---|
| id | text | sim001 to sim120 | Made-up person id. No names, no e-mails | none |
| group | text | Professional, Student | Which describes you best (60 of each) | role |
| condition | text | no_discount, discount, discount_reason | The ONE version of the listing this person saw, assigned at random (40 each) | experiment/design.csv (A, B, C) |
| fair1 | integer | 1 to 7 | "The pricing on this listing is fair." 1 = strongly disagree, 7 = strongly agree | fair1 |
| fair2 | integer | 1 to 7 | "The pricing on this listing is reasonable." Same scale | fair2 |
| fair3 | integer | 1 to 7 | "The pricing on this listing is acceptable." Same scale | fair3 |
| fairness | number | 1.00 to 7.00 | Mean of fair1, fair2, fair3, rounded to 2 decimals. Our main outcome | derived |
| mc1 | text | yes, no, don't remember | Manipulation check: did the listing show a student price? | mc1 |
| mc2 | text | yes, no, don't remember | Manipulation check: did the listing say why there is a student price? | mc2 |

## Conditions

| condition | Version | What the person sees |
|---|---|---|
| no_discount | A | Sony FX3 cinema camera, 80 EUR per day, no student price |
| discount | B | Same listing, student price 64 EUR (20 % off) |
| discount_reason | C | Same as B, plus one line: why there is a student price |

## Rules the checks test

- One row per person; ids are unique.
- fair1 to fair3 are whole numbers from 1 to 7.
- Every condition appears in both groups.
- The correct answer to mc1 is "yes" for discount and discount_reason. The correct answer to mc2 is "yes" only for discount_reason.
