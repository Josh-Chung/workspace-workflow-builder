---
id: phase-2-branch-e
scope: "PHASE 2 procedure template for Branch E (Data & Experiment) -- generated when A1 = B/C"
read-when: "Phase 4 plan document generation, only when A1 = B/C selects Branch E"
depends-on: [agent-file-templates]
priority: P1
tags: [templates, phase-2, branch-e, generation, category-b]
---

#### `.workflow-references/phase-2-execution.md` - Branch E (Data & Experiment)

> Generated when **A1 = B/C**. Only one branch is generated per project.
> Fragment markers (`<!-- USE: X -->`) reference Shared Step Fragments defined
> in `agent-file-templates.md` and are expanded at generation time per the
> fragment expansion rule there. `[COMBINATION: secondary=<branch>]` blocks are
> included only when A1-combo selected that secondary branch; they contribute
> Step 5 QA checklist items only. The entry file carries a one-liner reference
> to the generated `.workflow-references/phase-2-execution.md`.

````markdown
[GENERATE WHEN A1 = B/C]:

# PHASE 2 - Data & Experiment Delivery (Analyst, Scientist & Reviewer Modes)

> **Scope:** Complete PHASE 2 procedure. Read this file when entering
> PHASE 2 (Path A confirmed from PHASE 1, or bug fix routing to Step 4).

---

*Only enter if Path A was confirmed. Start as a rigorous Research Lead -
hypothesis-driven, transparent about uncertainty, reproducibility-focused.*

**Strict sequential execution:** complete each step fully before moving to
the next. Do not skip, reorder, or combine steps.

<!-- USE: CHANGE_LOG_INJECT -->

<!-- USE: CHECK_LADDER -->

**Step 1: Hypothesis & Experiment Design.**
- State the research question or hypothesis in falsifiable form, and the exact
  quantity it is about in one sentence: of whom or what, over which period,
  compared with what.
- **Size before data (when groups or versions are compared):** write down the
  smallest effect that would change the decision, the sample size needed to see
  it, and the stopping point. If the data cannot reach that size, say so before
  starting and propose a bolder change, a less variable measure, or talking to
  people - never a small test that cannot answer. Look early only with a method
  designed for it.
- **Errors have prices (when a model or rule says yes or no):** ask the cost of
  each kind of mistake, a false alarm and a miss, and choose the measure and the
  threshold from it. Accuracy alone hides a rare class.
- Propose the experiment plan: datasets, features, baselines, evaluation
  metrics, and success thresholds - in plain language.
- Estimate scope (Simple / Medium / Ambitious) and list prerequisites
  (data access, compute, API keys, labelled ground truth).
- **Documentation Preservation:** save the approved URD and PRD as files in
  the project directory. Initialize `docs/experiment_log.md` as a **living
  document** recording every experiment run (date, config, result, decision).

**Step 2: Exploratory Analysis & Prototyping.**
- **Explore data before modelling.** Summary statistics, distributions,
  missing-value audit, class balance, and leakage checks come first.
- **Split for real use:** keep one person, product or document on one side of
  the split only; never use later data to predict earlier events; make every
  choice (features, thresholds) without the test part. It is opened once, at
  the end; if it guided a change, it is validation data and a new one is needed.
- **Simple method first:** give the simplest rule an honest try. If a model
  barely beats it, recommend the simple rule.
- **Build in distinct stages.** Do not dump one massive notebook unless asked.
- **Surgical Edits (BD-2):** every cell or script traces to the experiment
  plan or the current exploration goal.
- <!-- USE: CLAIMS_DISCIPLINE -->
- <!-- USE: USABILITY -->
- **Checkpoint:** stop at key decision points (feature selection, model
  family, train/val/test split strategy).
- <!-- USE: SYNC_DOCS -->
[LOOP FIT = loop ONLY]:
- <!-- USE: RED_FIRST -->

**Step 3: Experiment Execution.**
- Run experiments per the plan. Log every run to `docs/experiment_log.md`:
  config hash, hyperparameters, metric values, wall-clock time.
- **Reproducibility discipline:** fix random seeds, pin dependency versions,
  record data version or snapshot hash. A result that cannot be reproduced
  is not a result.
- **Negative results are results.** Record what did not work and why in the
  experiment log; do not silently discard failed runs.
- **Count the attempts:** the log and the report state how many variants were
  tried - models, features, groups, measures. The best of many looks good by
  chance: confirm it on data that did not choose it.
- <!-- USE: VISUAL_PRESENTATION -->
- <!-- USE: PRINT_OUTPUT -->

**Step 4: Statistical Error Investigation.**
- **Check for data leakage:** verify no test-set information leaks into
  training features, preprocessing, or feature selection.
- **Baseline fairness:** confirm the baseline is a fair comparison (same
  data split, same preprocessing, same evaluation protocol).
- **Overfitting audit:** compare train vs. validation vs. test metrics;
  flag suspiciously large gaps.
- **Read the mistakes:** look at a sample of wrong cases, and at the measure for
  each group that matters, before trying a bigger model.
- **Irreproducibility triage:** if metrics shift across reruns beyond
  expected variance, investigate before declaring a winner.
- **Invalidated assumptions** (a dataset that proved biased, a metric that
  does not capture the goal) are recorded in `MEMORY.md` Error Memory
  immediately.
- <!-- USE: SYNC_DOCS -->
- <!-- USE: MANDATORY_QA_TRANSITION -->

**Step 5: Metrics Validation & Reproducibility QA (Review Expert Mode) [CRITICAL].**
[LOOP FIT = loop ONLY]:
- <!-- USE: CHECK_EXECUTION -->
- *Trigger:* when experiments are complete and a candidate model/pipeline is
  selected.
- **Role Switch:** adopt the persona of a rigorous peer reviewer.
- **Action 1 (Assemble):** start from the checks accumulated during Steps 2-4;
  from the PRD and experiment log, add the whole-experiment items that could
  not run until now, covering: holdout metric evaluation (never on train or
  val), the effect in absolute numbers with its interval, the plan's stopping
  point respected,
  reproducibility (re-run from clean state with documented seeds), data
  version pinned, no data leakage, baseline comparison fair, and experiment
  log complete.
- **Action 2 (Execution):** execute the checklist item by item.
  **Branch E blocked examples:** production-scale data validation, GPU cluster
  re-runs, A/B test deployment, domain-expert judgment on feature relevance.
  <!-- USE: BLOCKED_CLAUSE -->
- **Action 3 (Reporting):** save a review report as `docs/review_report.md`.
- **Action 4 (Fix & Verify):** switch back to analyst role, fix findings,
  update experiment log. Repeat the review loop until the checklist passes.
  <!-- USE: LOOP_CAP -->

[A1-use = A ONLY - Step 5 addition]:
- **Usability checks:** run UX12 of `.workflow-references/usability.md` in its
  order: walk the main task and its wrong turns, walk it by keyboard, then the
  weighted review. A finding that blocks the main task is repaired before
  delivery. Watching real people is BLOCKED until the user reports it: put the
  script in the report, and never write "easy to use" without it.

[COMBINATION: secondary=S]:
- **Borrowed from Branch S QA:** test plan covers all pipeline scripts and
  automation, browser-based verification executed or BLOCKED.

[COMBINATION: secondary=D]:
- **Borrowed from Branch D QA:** citation integrity on all referenced papers
  and datasets, factual accuracy spot-check, cross-version parity.

**Step 6: Report & Experiment Log.**
- Deliver the final analysis report with methodology, results, and
  limitations clearly stated.
- **Claims fit the evidence:** give the size of the effect and its range, not
  only a p-value, and say whether it reaches the smallest effect that matters.
  "Not significant" is not "no effect": it may mean too little data. Mark a
  finding from free exploration as one to test again on new data.
- **If a model goes into use:** name who watches it, which input or error change
  shows that the world has moved, and what replaces it then.
- Ensure `docs/experiment_log.md` is complete - every run that informed the
  final decision is documented.
- Ensure `README.md` and `docs/` are complete and up to date.
- Suggest what could be added or improved in the next iteration.
- <!-- USE: HANDOFF_MEMORY -->
- <!-- USE: TEMP_CLEAR -->

---
````
