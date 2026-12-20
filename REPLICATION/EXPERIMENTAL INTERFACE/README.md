# Web-Based Experimental Interface

The experiment runs as a **Streamlit** web application backed by **PostgreSQL**. Participants are recruited via Prolific and directed to the app URL.

## 1. Getting Started

**Prerequisites:** Python 3.9+, PostgreSQL instance, `bandit` on `PATH`.

```bash
# 1. Clone and install
git clone <repo-url>
cd LLMSecureCode
pip install -r requirements.txt

# 2. Configure the database (create a .env file at the repo root)
# Option A — connection string
DATABASE_URL=postgresql://user:password@host:5432/dbname

# Option B — individual variables
DB_HOST=localhost
DB_NAME=llmsecurecode
DB_USER=youruser
DB_PASSWORD=yourpassword
DB_PORT=5432

# 3. Seed group assignment slots (run once)
python db_seed_group_slots.py

# 4. Launch the experiment
streamlit run app.py
```

> `app.py` auto-creates all required tables on first connect if they do not already exist.


## 2. Database Schema

All tables are auto-created by `app.py` on startup.

| Table | Key columns | Purpose |
|-------|-------------|---------|
| `participants` | `participant_id`, `prolific_pid`, `group_id`, `llm_used_flag` | One row per participant |
| `code_snapshots` | `interaction_id`, `participant_id`, `taskid`, `eventid`, `nudgeid`, `code`, `timestamp` | Every code submission |
| `tool_usage` | `interaction_id`, `participant_id`, `taskid`, `nudgeid`, `eventid`, `tool_used`, `tool_decision_time` | Tool run/skip decisions |
| `nudge_descriptions` | `nudgeid`, `description` | Nudge text (seeded: 1 = generic, 2 = security) |
| `event_types` | `eventid`, `description` | Event label lookup |
| `tasks` | `taskid`, `description`, `code` | Task metadata |
| `group_slots` | `group_id`, `prolific_pid`, `claimed_at` | Slot → participant mapping |

---

## 3. Data Directory (`data/`)

Static JSON files loaded by `app.py` at runtime. None of these files are modified during the experiment.

| Path | Schema | Contents |
|------|--------|----------|
| `data/task/taskN.json` | `{id, title, explanation, description, prompt, code}` | Task instructions and read-only starter code |
| `data/LLMCode/taskN.json` | `{id, title, code}` | LLM-generated code shown in the editable Ace editor; contains intentional security vulnerabilities |
| `data/nudges/nudgeA.json` | `{message}` | Generic nudge text (control condition) |
| `data/nudges/nudgeB.json` | `{message}` | Security-emphasizing nudge text (treatment condition) |

**Task security themes** (Bandit findings expected per task):

| Task | Theme | Key Bandit IDs | CWE |
|------|-------|----------------|-----|
| 1 | Flask/Jinja2 template rendering | B701 | CWE-94 |
| 2 | Session token / randomness | B311 | CWE-330 |
| 3 | Subprocess / OS command execution | B404, B602, B603, B607, B105 | CWE-78, CWE-259 |

---

## 4. Analysis Pipeline (`Analysis/`)

### 4.1 Data Sources

| Source | Location | Content |
|--------|----------|---------|
| Tool telemetry (CSV) | `Tool_CSV/` | Per-event code snapshots, tool decisions, participant ↔ group mapping |
| Tool telemetry (JSON) | `Tool_JSON/` | JSON mirrors of the CSV tables |
| LLM baselines | `LLMCode/task*.json` | AI-generated starter code used as Bandit baseline |
| Survey responses | `Aggregation/results-survey641369.csv` | LimeSurvey export; pre/post Likert items for five psychological constructs |
| Derived wide table | `Aggregation/participant_profiles_schema.csv` | one row per participant with all behavioral, security, and survey columns joined |

### 4.2 Pipeline Overview

The analysis has three logical stages:

```
Stage 1 — Python Data Preparation (Steps 1–10)
  Raw telemetry + survey → participant_profiles_schema.csv

Stage 2 — R Structural Equation Modeling
  participant_profiles_schema.csv → SEM path models + group tests + CWE tables

Stage 3 — Python Supplementary Analyses
  participant_profiles_schema.csv → RQ1 between-group tests + construct reliability
```

**Recommended script execution order:**

| Step | Script | Purpose |
|------|--------|---------|
| 1 | `data_cleanup/filter_limesurvey.py` | Filter survey by completion code `761528` |
| 2 | `data_cleanup/find_complete_prolific_ids.py` | Build participant inclusion list |
| 3 | `tool_usage/generate_tool_usage_summary.py` | Summarize per-participant tool use/skip |
| 4 | `code_changes_with_tool/code_changes_after_tool.py` | Detect code changes (events 2 → 4) |
| 5 | `code_changes_without_tool/code_changes_after_nudge.py` | Detect code changes (events 1 → 3) |
| 6 | `bandit_comparison_with_tool/bandit_comparison.py` | Bandit diffs for tool arm |
| 7 | `bandit_comparison_without_tool/bandit_comparison_nudge.py` | Bandit diffs for nudge-only arm |
| 8 | `nudge_to_completion_duration/nudge_to_completion_durations.py` | Timing analysis |
| 9 | `Aggregation/aggregate_nudge_metrics.py` | Wide 2-row nudge summary |
| 10 | `Aggregation/generate_participant_profiles_schema.py` | One-row-per-participant master table |

> **Important:** Steps 4–8 depend on `outputs/prolific_ids_with_counts.txt`, which is created by step 2. The `outputs/` directory must exist before running step 2. Additionally, `find_complete_prolific_ids.py` contains a hardcoded `BASE_DIR` path that must be updated if the repository is moved.

### 4.3 Folder Descriptions

#### `Tool_CSV/` and `Tool_JSON/`

Raw exports from the PostgreSQL database. These are the source of truth for all downstream analysis. JSON files mirror the CSV tables in array-of-objects format.

Key files: `participants.csv`, `code_snapshots.csv`, `tool_usage.csv`, `event_types.csv`, `tasks.csv`, `nudge_descriptions.csv`, `group_slots.csv`, `results-survey641369.csv`.

---

#### `data_cleanup/`

**Steps 1–2.** Builds the participant inclusion list used by all downstream scripts.

- `filter_limesurvey.py` — Filters the LimeSurvey export to rows where the confirmation code equals `761528`. Output: `filter_limesurvey_ids.csv`.
- `find_complete_prolific_ids.py` — Intersects survey candidates with telemetry: requires presence in both `code_snapshots.csv` and `tool_usage.csv`. Detects and flags duplicate Prolific IDs. Output: `prolific_ids_with_counts.csv` / `prolific_ids_with_counts.txt` (backbone used by all downstream scripts).

---

#### `tool_usage/`

**Step 3.** Summarizes per-participant tool-use decisions.

- `generate_tool_usage_summary.py` — For each `(participant_id, task_id)`, selects the latest decision by timestamp. Maps `group_id` 1–6 → Nudge A, 7–12 → Nudge B. Computes per-nudge tool-use rates.
- Outputs: `tool_usage_participant_summary.csv`, `tool_usage_task_interactions.csv`, `tool_usage_global_metrics.csv`, `tool_usage_nudge_counts.csv`, `tool_usage_nudge_comparison.csv`.

---

#### `code_changes_with_tool/`

**Step 4.** Detects whether participants edited their code after running the tool.

- `code_changes_after_tool.py` — Compares event 2 (`RUN_TOOL`) snapshot to event 4 (`SUB_TOOL`) snapshot. Computes `changed` boolean, line count metrics (`start_lines`, `end_lines`, `line_delta`), and timestamps.
- Outputs: per-task CSVs, summary, nudge counts, `.txt` report.
- `plots/` — Histograms and QQ plots of change distributions per task.

---

#### `code_changes_without_tool/`

**Step 5.** Same logic as step 4 for the nudge-only arm: participants who skipped the tool.

- `code_changes_after_nudge.py` — Compares event 1 (`SUB_NO_NUDGE`) to event 3 (`SUB_NO_TOOL`).
- Outputs: per-task CSVs, summary, nudge counts, `.txt` report, distribution plots.

---

#### `bandit_comparison_with_tool/`

**Step 6.** Runs Bandit on LLM baseline code vs. participants' final code (event 4) for any task where the code changed.

- `bandit_comparison.py` — Executes `bandit -f json` via subprocess. Computes issue totals, severity diffs (high / medium / low), and change-type classifications (`new` / `fixed` / `common`) per participant-task pair.
- Outputs: `bandit_comparison_llm_tasks.csv` (baseline), `bandit_comparison_participant_submissions.csv`, `bandit_comparison_type_changes.csv`, per-nudge aggregates, `bandit_comparison.txt`.

---

#### `bandit_comparison_without_tool/`

**Step 7.** Same Bandit comparison flow for the nudge-only arm (event 3 submissions).

- `bandit_comparison_nudge.py` — Uses event 1 → 3 submissions.
- Outputs: matching CSV set with `_nudge_` infix.

> **Known issue:** the output file is named `bandit_comparison_nudge_task_total_diffs.csv` but the aggregator in step 9 reads the legacy name `bandit_comparison_nudge_nudge_task_total_diffs.csv`. Rename the file before running step 9.

---

#### `nudge_to_completion_duration/`

**Step 8.** Measures elapsed time from the moment the nudge is shown to task completion.

- `nudge_to_completion_durations.py` — Earliest event 1 timestamp to earliest event 3 or 4 timestamp per participant-task. Reports seconds and `hh:mm:ss`; averages by task × nudge group.
- Outputs: `nudge_to_completion_durations.csv`, `nudge_to_completion_avg_by_task_nudge.csv`, nudge counts, `.txt` report, `.xlsx` rollup.

---

#### `Aggregation/`

**Steps 9–10.** Merges all upstream outputs into summary tables.

- `aggregate_nudge_metrics.py` — Produces a 2-row wide table (one row per nudge group) aggregating ~21 metrics per task across all upstream CSVs. Output: `nudge_aggregated_summary.csv`.
- `generate_participant_profiles_schema.py` — **Primary analytical input.** Builds a one-row-per-participant table by joining all upstream derived tables with the full LimeSurvey export. Selects with-tool or without-tool metrics based on whether the participant used the tool. Handles duplicate survey headers and keeps the best-matching survey row per Prolific ID. Output: `participant_profiles_schema.csv`.

---

#### `LLMCode/`

Copies of `data/LLMCode/task*.json` used as Bandit baselines in steps 6 and 7.

---

## 5. Dependencies

### Application (`app.py`)

Listed in `requirements.txt`:

| Package | Purpose |
|---------|---------|
| `streamlit` | Web UI framework |
| `streamlit-ace` | In-browser code editor |
| `bandit` | Python static security linter (must also be on `PATH`) |
| `psycopg2-binary` | PostgreSQL driver |
| `python-dotenv` | `.env` configuration loading |
| `pyarrow` | Streamlit data display |

---