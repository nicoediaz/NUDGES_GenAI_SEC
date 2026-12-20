# Replication Package

This repository contains the replication package for the study:

> *"Digital Nudges for Secure Development: A Controlled Experiment on LLM-Assisted Coding"* by Díaz Ferreyra et al. (2027)

## Abstract

_Large Language Models (LLMs) are rapidly changing the way software systems are developed thanks to their code generation and semantic reasoning capabilities. Yet, LLM-generated code may contain security weaknesses that require close scrutiny by software developers who often lack the expertise, motivation, or awareness to address them. **Objective:** This work explores the use of *digital nudges* to guide developers' security behavior when interacting with LLM coding assistants. **Method:** We conducted a controlled between-subjects experiment with 97 software practitioners to compare two nudge variants (risk-framed vs. non-risk-framed) encouraging the use of a Static Analysis Tool (SAT) to identify security weaknesses in LLM-generated code. Using a custom web-based experimental interface, we recorded participants' interactions (e.g., SAT-mediated code changes) across three security-relevant coding tasks. These behavioral data were complemented by pre- and post-experiment questionnaires assessing psychological factors relevant to secure coding behavior, including *motivation*, *risk tolerance*, *self-efficacy*, *trust*, and *behavioral intentions*. **Results:** Participants exposed to the risk-framed variant (Nudge 2) made significantly more scanner-mediated code changes than those exposed to the standard variant without explicit security-risk information (Nudge 1). Trust in LLM-based coding tools increased significantly after exposure to Nudge 2 but did not change significantly after Nudge 1. Path analysis found no significant association between scanner-mediated changes and changes in risk tolerance, self-efficacy, or trust. Increases in self-efficacy were nevertheless positively associated with increases in behavioral intention. **Implications:** Although risk-framed interventions can promote security-aware behavior in LLM-assisted coding, strengthening self-efficacy may help yield more enduring effects._

## Repository Structure

```text
REPLICATION/
├── ANALYSIS/
│   ├── PATH ANALYSIS/
│   │   ├── DATA_PATH_ANALYSIS.csv
│   │   ├── PATH_ANALYSIS.pdf
│   │   └── SEC_NUDGES-PATH_ANALYSIS.R
│   └── STATISTICAL_ANALYSIS.xlsx
├── DATASET/
│   └── ALL_SEC_NUDGES_DATA.csv
├── EXPERIMENTAL INTERFACE/
└── SURVEY/
    ├── ETHICS/
    ├── PART 1.pdf
    └── PART 2.pdf
```

## Contents

| Artifact | Description |
| --- | --- |
| [ANALYSIS/STATISTICAL_ANALYSIS.xlsx](ANALYSIS/STATISTICAL_ANALYSIS.xlsx) | Workbook containing the statistical analyses conducted in the study. |
| [ANALYSIS/PATH ANALYSIS/](ANALYSIS/PATH%20ANALYSIS/) | Dataset, R script, and supporting documentation for the path analysis. |
| [DATASET/ALL_SEC_NUDGES_DATA.csv](DATASET/ALL_SEC_NUDGES_DATA.csv) | Dataset containing the experimental and questionnaire data used in the study. |
| [EXPERIMENTAL INTERFACE/](EXPERIMENTAL%20INTERFACE/) | Web-based experimental interface used to administer the coding tasks and security nudges. |
| [SURVEY/PART 1.pdf](SURVEY/PART%201.pdf) | Screening questionnaire and technical assessment. |
| [SURVEY/PART 2.pdf](SURVEY/PART%202.pdf) | Main study questionnaire, including pre- and post-experiment assessments. |
| [SURVEY/ETHICS/](SURVEY/ETHICS/) | Study ethics and consent materials. |
