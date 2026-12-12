# Is a student discount fair? (LOLA, RDMAI WS 2026/27, Pricing 2)

Do professionals see a student discount on LOLA as fair, and does saying why change that?

## What is in here

| File | What it holds |
|---|---|
| PROJECT.md | Context file for the AI agent: who we are, the question, the rules |
| BRIEF.md | The first brief we gave the agent |
| LOG.md | One line per work session: what was done, by whom, which check passed |
| experiment/design.csv | The three versions of the listing: no discount, student discount, discount + reason. Each person sees only one |
| survey/items.csv | The survey questions. Fairness items adapted from Priester, Robbert & Roth (2020) |
| R/02_experiment.R | Simulates one answer per person, analyses them, draws the chart, runs the checks |
| codebook/simulated_answers.md | What every column of the simulated answers means |
| outputs/ | Simulated answers, cell means and the chart (the script writes them again each time you run it) |

## How to run it

Open the folder in VS Code (or RStudio), then in R:

```r
source("R/02_experiment.R")
```

It prints the cell means and the model, writes the files in outputs/ and ends with "All checks passed."

## Important

The data in outputs/ is **simulated** (120 made-up people, each assigned one version at random). The effects were set by us to test the analysis. It is not a result.
Real answers will never be stored in this repository.
