# Brief 1: the experiment table

Goal: an experiment table for our study on student-discount fairness. Three versions of one LOLA listing: A without a student price, B with a student price, C with the same student price plus one line that gives the reason. Everything else identical.

Done when: experiment/design.csv holds all three versions, and R/02_experiment.R reads it, runs on simulated answers and passes its checks.

You may change: experiment/ and R/02_experiment.R only.

Stop: after the plan, and again after the design table.

Do not deploy the form. Propose a plan first and wait.

---

# Brief 2: one version per person, folders, script

Goal: switch the study from within-subject (everyone rates all three versions) to between-subjects: each person is randomly assigned ONE version and answers the fairness items (fair1 to fair3) and the two manipulation checks (mc1, mc2) once, right after the listing. Role is asked at the start.

Also: put every file in the folder the README names (experiment/, survey/, R/, outputs/).

Done when: R/02_experiment.R simulates one answer per person, shows the six cell means with the number of people in each, fits lm(fairness ~ condition * group), and passes its checks (one row per person, values 1-7, all three versions in both groups, manipulation checks, "All checks passed.").

You may change: experiment/, survey/, R/, outputs/, PROJECT.md, BRIEF.md, README.md, LOG.md.

Stop: after the plan, and again after the changes.

Do not deploy the form. Propose a plan first and wait.

