# kpi-reporting-engine

Scheduled job that pulls operational data from PostgreSQL, computes 8 business KPIs, and emails an HTML report every Monday at 06:00.

## Why I built this

The team was manually assembling these numbers from three different dashboards every Monday morning and dropping them into a shared doc before standup. It took 20-30 minutes and still ended up with stale or inconsistent figures. This runs automatically so the report lands in everyone's inbox before the first meeting.

The KPIs were chosen because they're the ones that actually get asked about — utilization, SLA, ticket throughput, and burn rate. Anything more exotic can be added as another function in `kpi_calculator.py`.

## Tech stack

| Component | Library / approach |
|---|---|
| Database connectivity | psycopg2 with `SimpleConnectionPool` |
| Job scheduling | schedule |
| Email delivery | smtplib (stdlib) |
| HTML report | Python string formatting, inline CSS only |
| Testing | pytest + unittest.mock (no real DB needed) |

## Setup

### 1. Create the PostgreSQL database and load the schema

```bash
createdb kpi_reporting
psql kpi_reporting < db/schema.sql
```

Optionally seed it with realistic sample data (dates are relative to `CURRENT_DATE` so KPIs return live-looking numbers):

```bash
psql kpi_reporting < sample_data/seed.sql
```

### 2. Install dependencies

```bash
python -m venv venv
source venv/bin/activate
pip install -r requirements.txt
```

### 3. Configure via environment variables

The app reads all configuration from environment variables. There is no config file to edit.

```bash
# Database
export DB_HOST=localhost
export DB_PORT=5432
export DB_NAME=kpi_reporting
export DB_USER=postgres
export DB_PASSWORD=yourpassword

# SMTP (example shows Gmail with an app password)
export SMTP_HOST=smtp.gmail.com
export SMTP_PORT=587
export SMTP_USER=you@example.com
export SMTP_PASSWORD=your-app-password

# Report delivery
export REPORT_SENDER=you@example.com
export REPORT_RECIPIENTS=alice@company.com,bob@company.com
```

Defaults are set in `config/settings.py`. `DB_HOST` defaults to `localhost`, `SMTP_HOST` defaults to `smtp.gmail.com`. You need to set credentials and recipients explicitly.

### 4. Run the scheduler

```bash
python -m src.scheduler
```

The process sits in a loop and fires the report pipeline every Monday at 06:00. Logs go to `logs/report.log` and stdout simultaneously.

## Running tests

```bash
pytest tests/ -v
```

No database connection required. All KPI functions are tested with mocked `execute_query` return values, and the report builder tests check the rendered HTML directly.

## Trigger a one-off report

Useful for testing email delivery or generating a mid-week report on demand:

```bash
python -c "from src.scheduler import run_report; run_report()"
```

Run from the project root so imports resolve correctly.

## KPIs

| KPI | Query logic |
|---|---|
| Utilization Rate | `SUM(hours_logged) / SUM(hours_available)` from `resource_hours`, current ISO week vs previous |
| SLA Compliance | tickets resolved on or before `sla_deadline` / total tickets, grouped by creation week |
| Avg Resolution Time | mean hours from `created_at` to `resolved_at` for tickets resolved this week |
| Open Ticket Count | tickets in `open` or `in_progress` state as of end of each ISO week |
| Tickets Resolved (Weekly) | count of tickets where `resolved_at` falls in the current ISO week |
| Headcount by Project | active resources per project with per-project breakdown |
| Budget Burn Rate | cumulative `hours_logged × hourly_rate` / `budget_total`, per active project |
| Milestone Completion | completed milestones / total milestones for active projects |

Week-over-week trend arrows are colored green/red based on whether movement is favorable for each metric (e.g., a drop in open ticket count is green; a drop in SLA compliance is red).

## Project layout

```
kpi-reporting-engine/
├── config/settings.py        env-based configuration
├── db/schema.sql             table definitions with indexes
├── sample_data/seed.sql      50 rows per table, dates relative to CURRENT_DATE
├── src/
│   ├── db_connector.py       psycopg2 connection pool + execute_query helper
│   ├── kpi_calculator.py     one function per KPI, returns {name, value, unit, trend, previous}
│   ├── report_builder.py     HTML email renderer with inline CSS
│   └── scheduler.py          schedule loop + smtplib delivery + logging
└── tests/
    ├── test_kpi_calculator.py    unit tests for all 8 KPI functions
    └── test_report_builder.py    HTML output assertions
```
