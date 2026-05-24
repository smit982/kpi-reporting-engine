from datetime import date, timedelta

from .db_connector import execute_query


def _week_start(offset_weeks: int = 0) -> date:
    today = date.today()
    monday = today - timedelta(days=today.weekday())
    return monday - timedelta(weeks=offset_weeks)


def _trend(current: float, previous: float) -> str:
    if previous == 0:
        return "flat"
    if current > previous:
        return "up"
    if current < previous:
        return "down"
    return "flat"


def utilization_rate(conn) -> dict:
    cw = _week_start(0)
    pw = _week_start(1)
    rows = execute_query(
        conn,
        """
        SELECT
            week_start,
            CASE WHEN SUM(hours_available) = 0 THEN 0
                 ELSE ROUND((SUM(hours_logged) / SUM(hours_available) * 100)::numeric, 1)
            END AS rate
        FROM resource_hours
        WHERE week_start IN (%s, %s)
        GROUP BY week_start
        """,
        (cw, pw),
    )
    by_week = {r["week_start"]: float(r["rate"] or 0) for r in rows}
    current = by_week.get(cw, 0.0)
    previous = by_week.get(pw, 0.0)
    return {
        "name": "Utilization Rate",
        "value": current,
        "unit": "%",
        "trend": _trend(current, previous),
        "previous": previous,
        "higher_is_better": True,
    }


def sla_compliance(conn) -> dict:
    cw = _week_start(0)
    pw = _week_start(1)
    rows = execute_query(
        conn,
        """
        SELECT
            DATE_TRUNC('week', created_at)::date AS week_start,
            COUNT(*) AS total,
            COUNT(*) FILTER (
                WHERE resolved_at IS NOT NULL AND resolved_at <= sla_deadline
            ) AS within_sla
        FROM tickets
        WHERE DATE_TRUNC('week', created_at)::date IN (%s, %s)
        GROUP BY 1
        """,
        (cw, pw),
    )

    def pct(row) -> float:
        if not row or row["total"] == 0:
            return 0.0
        return round(row["within_sla"] / row["total"] * 100, 1)

    by_week = {r["week_start"]: r for r in rows}
    current = pct(by_week.get(cw))
    previous = pct(by_week.get(pw))
    return {
        "name": "SLA Compliance",
        "value": current,
        "unit": "%",
        "trend": _trend(current, previous),
        "previous": previous,
        "higher_is_better": True,
    }


def avg_resolution_time(conn) -> dict:
    cw = _week_start(0)
    pw = _week_start(1)
    rows = execute_query(
        conn,
        """
        SELECT
            DATE_TRUNC('week', resolved_at)::date AS week_start,
            ROUND(
                AVG(EXTRACT(EPOCH FROM (resolved_at - created_at)) / 3600)::numeric, 1
            ) AS avg_hours
        FROM tickets
        WHERE resolved_at IS NOT NULL
          AND DATE_TRUNC('week', resolved_at)::date IN (%s, %s)
        GROUP BY 1
        """,
        (cw, pw),
    )
    by_week = {r["week_start"]: float(r["avg_hours"] or 0) for r in rows}
    current = by_week.get(cw, 0.0)
    previous = by_week.get(pw, 0.0)
    return {
        "name": "Avg Resolution Time",
        "value": current,
        "unit": "hrs",
        "trend": _trend(current, previous),
        "previous": previous,
        "higher_is_better": False,
    }


def open_ticket_count(conn) -> dict:
    cw_end = _week_start(0) + timedelta(days=6)
    pw_end = _week_start(1) + timedelta(days=6)
    rows = execute_query(
        conn,
        """
        SELECT
            COUNT(*) FILTER (
                WHERE created_at::date <= %(cw_end)s
                  AND (resolved_at IS NULL OR resolved_at::date > %(cw_end)s)
            ) AS current_open,
            COUNT(*) FILTER (
                WHERE created_at::date <= %(pw_end)s
                  AND (resolved_at IS NULL OR resolved_at::date > %(pw_end)s)
            ) AS prev_open
        FROM tickets
        """,
        {"cw_end": cw_end, "pw_end": pw_end},
    )
    row = rows[0] if rows else {}
    current = int(row.get("current_open") or 0)
    previous = int(row.get("prev_open") or 0)
    return {
        "name": "Open Ticket Count",
        "value": current,
        "unit": "tickets",
        "trend": _trend(current, previous),
        "previous": previous,
        "higher_is_better": False,
    }


def tickets_resolved_weekly(conn) -> dict:
    cw = _week_start(0)
    pw = _week_start(1)
    rows = execute_query(
        conn,
        """
        SELECT
            COUNT(*) FILTER (
                WHERE resolved_at >= %(cw)s::timestamp
                  AND resolved_at < %(cw)s::timestamp + INTERVAL '7 days'
            ) AS current_resolved,
            COUNT(*) FILTER (
                WHERE resolved_at >= %(pw)s::timestamp
                  AND resolved_at < %(pw)s::timestamp + INTERVAL '7 days'
            ) AS prev_resolved
        FROM tickets
        WHERE resolved_at IS NOT NULL
        """,
        {"cw": cw, "pw": pw},
    )
    row = rows[0] if rows else {}
    current = int(row.get("current_resolved") or 0)
    previous = int(row.get("prev_resolved") or 0)
    return {
        "name": "Tickets Resolved (Weekly)",
        "value": current,
        "unit": "tickets",
        "trend": _trend(current, previous),
        "previous": previous,
        "higher_is_better": True,
    }


def headcount_by_project(conn) -> dict:
    rows = execute_query(
        conn,
        """
        SELECT
            p.name AS project_name,
            COUNT(r.id) AS headcount
        FROM projects p
        LEFT JOIN resources r ON r.project_id = p.id
        WHERE p.status = 'active'
        GROUP BY p.id, p.name
        ORDER BY headcount DESC
        """,
    )
    total = sum(int(r["headcount"]) for r in rows)
    breakdown = [
        {"project": r["project_name"], "count": int(r["headcount"])} for r in rows
    ]
    return {
        "name": "Headcount by Project",
        "value": total,
        "unit": "people",
        "trend": "flat",
        "previous": total,
        "higher_is_better": None,
        "breakdown": breakdown,
    }


def budget_burn_rate(conn) -> dict:
    cw = _week_start(0)
    pw = _week_start(1)
    rows = execute_query(
        conn,
        """
        SELECT
            p.name,
            p.budget_total,
            COALESCE(SUM(rh.hours_logged * res.hourly_rate) FILTER (
                WHERE rh.week_start < %(cw)s + INTERVAL '7 days'
            ), 0) AS cost_current,
            COALESCE(SUM(rh.hours_logged * res.hourly_rate) FILTER (
                WHERE rh.week_start < %(pw)s + INTERVAL '7 days'
            ), 0) AS cost_prev
        FROM projects p
        JOIN resource_hours rh ON rh.project_id = p.id
        JOIN resources res ON res.id = rh.resource_id
        WHERE p.status = 'active'
        GROUP BY p.id, p.name, p.budget_total
        """,
        {"cw": cw, "pw": pw},
    )
    total_budget = sum(float(r["budget_total"]) for r in rows)
    total_cost_cw = sum(float(r["cost_current"]) for r in rows)
    total_cost_pw = sum(float(r["cost_prev"]) for r in rows)

    current = round(total_cost_cw / total_budget * 100, 1) if total_budget else 0.0
    previous = round(total_cost_pw / total_budget * 100, 1) if total_budget else 0.0
    breakdown = [
        {
            "project": r["name"],
            "burn_pct": round(
                float(r["cost_current"]) / float(r["budget_total"]) * 100, 1
            ) if float(r["budget_total"]) else 0.0,
        }
        for r in rows
    ]
    return {
        "name": "Budget Burn Rate",
        "value": current,
        "unit": "%",
        "trend": _trend(current, previous),
        "previous": previous,
        "higher_is_better": False,
        "breakdown": breakdown,
    }


def milestone_completion_pct(conn) -> dict:
    pw_end = _week_start(1) + timedelta(days=7)
    rows = execute_query(
        conn,
        """
        SELECT
            COUNT(*) AS total,
            COUNT(*) FILTER (WHERE status = 'completed') AS completed_now,
            COUNT(*) FILTER (
                WHERE status = 'completed' AND completed_at < %(pw_end)s
            ) AS completed_prev
        FROM milestones
        WHERE project_id IN (SELECT id FROM projects WHERE status = 'active')
        """,
        {"pw_end": pw_end},
    )
    row = rows[0] if rows else {}
    total = int(row.get("total") or 0)
    completed_now = int(row.get("completed_now") or 0)
    completed_prev = int(row.get("completed_prev") or 0)

    current = round(completed_now / total * 100, 1) if total else 0.0
    previous = round(completed_prev / total * 100, 1) if total else 0.0
    return {
        "name": "Milestone Completion",
        "value": current,
        "unit": "%",
        "trend": _trend(current, previous),
        "previous": previous,
        "higher_is_better": True,
    }
