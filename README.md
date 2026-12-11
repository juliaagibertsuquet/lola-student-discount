# Is a student discount fair? (LOLA, RDMAI WS 2026/27, Pricing 2)

Do professionals see a student discount on LOLA as fair, and does saying why change that?

## What is in here

| File | What it holds |
|---|---|
| PROJECT.md | Context file for the AI agent: who we are, the question, the rules |
| BRIEF.md | The first brief we gave the agent |
| LOG.md | One line per work session: what was done, by whom, which check passed |
| experiment/design.csv | The three versions of the listing: no discount, student discount, discount + reason |
| survey/items.csv | The survey questions |
| R/02_experiment.R | Simulates answers, analyses them, draws the chart, runs the checks |
| outputs/ | Simulated answers, cell means and the chart |

## How to run it

Open the folder in VS Code (or RStudio), then in R:

```r
source("R/02_experiment.R")
```

It prints the cell means and the model, writes the files in outputs/ and ends with "All checks passed."

## Important

The data in outputs/ is **simulated**. The effects were set by us to test the analysis. It is not a result.
Real answers will never be stored in this repository (see .gitignore).
