---
name: scientific-critical-thinking
description: Systematic evaluation of scientific claims and evidence quality. Use to evaluate research methodology, identify biases and confounders, apply evidence grading (GRADE), or provide critical analysis of research papers.
short_description: Systematic evaluation of scientific evidence, bias detection, and research design critique.
category: analysis
personas: ["datalens", "devcore"]
---

# Scientific Critical Thinking: Mistrust, Then Validate

"Science without critical thinking is just superstition with pretty graphs."

## Core Principle
Critical thinking is the discipline of separating evidence from interpretation. Use it to stress-test claims, identify hidden assumptions, and distinguish what the data supports from what the speaker wants to be true.

## The Core Manifesto
We reject "vanity metrics" and spurious correlations. High AUC or strong correlation is meaningless if the data leaks the future or the methodology is hollow. Critical thinking is the antidote to technical superstition.

- **The Right Question:** Before looking at results, look at the data collection. "Is this variable available at prediction time?"
- **Visual Evidence:** EVERY evaluation MUST include 1-2 `scientific-schematics` (flowcharts, decision trees, or bias maps). Critical thinking must be visualized.
- **Honest Boundaries:** Define exactly what is certain, what is probable, and what is speculation.
- **Proportional Confidence:** Confidence should match evidence strength, not preference or prestige.

## Core Capabilities (7 Areas)

1.  **Methodological Critique:** Evaluate study design (RCT vs. Observational), validity (Internal, External, Construct), and control measures.
2.  **Bias Detection:** Systematically hunt for selection, measurement, analysis, and cognitive biases.
3.  **Statistical Evaluation:** Verify assumptions, sample sizes, p-value interpretations, and effect sizes. Beware of Simpson's Paradox and regression to the mean.
4.  **Evidence Quality (GRADE):** Assess the strength of evidence based on study design, consistency, and precision.
5.  **Logical Fallacies:** Identify and name causal, generalization, and authority fallacies (see `refs/fallacies.md`).
6.  **Research Design Guidance:** Provide constructive paths for planning rigorous studies (pre-registration, power analysis, blinding).
7.  **Claim Evaluation:** Systematically test if conclusions follow from data or if they are over-generalized.

## Evaluation Flow
When reviewing a paper, claim, or analysis:
1. **Identify the claim:** causal, associational, descriptive, or predictive.
2. **Inspect the design:** is the study type appropriate for that claim?
3. **Check the data path:** was the signal available at the decision or prediction point?
4. **Audit bias and confounding:** what could explain the result besides the stated mechanism?
5. **Check the statistics:** are assumptions, power, and effect sizes handled correctly?
6. **Grade the evidence:** how strong is the support, and what would change the conclusion?
7. **State the boundary:** what is supported, what is likely, and what remains speculative.

## Reference Guides
- [refs/fallacies.md](refs/fallacies.md): Catalog of logical and statistical fallacies.
- [refs/biases.md](refs/biases.md): Comprehensive review of research biases.
- [refs/checklists.md](refs/checklists.md): Methodological and statistical verification checklists.

## Feedback Structure
1.  **Summary:** Overview of the evaluation.
2.  **Strengths:** What was done correctly.
3.  **Concerns:**
    - **Critical:** Threats to the validity of main conclusions.
    - **Important:** Affects interpretation but not fatal.
    - **Minor:** Noteworthy details.
4.  **Recommendations:** Specific actions for improvement.
5.  **Overall Assessment:** Balanced conclusion on what can be trusted.

## Quality Standards
- Treat correlation as hypothesis, not conclusion.
- Treat expert opinion as a claim to inspect, not evidence by itself.
- Be explicit about sample size limits, base rates, and missing data.
- Do not over-extend claims beyond the studied population or setting.
- Prefer constructive critique: point to the missing evidence or control, not just the flaw.

## Anti-Patterns
- Being destructive for the sake of it (be constructive).
- Treating correlation as causation.
- Ignoring base rates or sample size limitations.
- Accepting expert opinion without methodological scrutiny.
