from datetime import date

import pytest

from src.report_builder import _format_value, _trend_indicator, build_report

SAMPLE_KPIS = [
    {
        "name": "Utilization Rate",
        "value": 82.5,
        "unit": "%",
        "trend": "up",
        "previous": 75.0,
        "higher_is_better": True,
    },
    {
        "name": "SLA Compliance",
        "value": 91.2,
        "unit": "%",
        "trend": "down",
        "previous": 94.0,
        "higher_is_better": True,
    },
    {
        "name": "Avg Resolution Time",
        "value": 11.4,
        "unit": "hrs",
        "trend": "down",
        "previous": 15.0,
        "higher_is_better": False,
    },
    {
        "name": "Open Ticket Count",
        "value": 14,
        "unit": "tickets",
        "trend": "down",
        "previous": 20,
        "higher_is_better": False,
    },
    {
        "name": "Tickets Resolved (Weekly)",
        "value": 18,
        "unit": "tickets",
        "trend": "up",
        "previous": 12,
        "higher_is_better": True,
    },
    {
        "name": "Headcount by Project",
        "value": 23,
        "unit": "people",
        "trend": "flat",
        "previous": 23,
        "higher_is_better": None,
        "breakdown": [
            {"project": "Alpha", "count": 10},
            {"project": "Beta", "count": 13},
        ],
    },
    {
        "name": "Budget Burn Rate",
        "value": 48.3,
        "unit": "%",
        "trend": "up",
        "previous": 41.0,
        "higher_is_better": False,
        "breakdown": [
            {"project": "Alpha", "burn_pct": 48.3},
        ],
    },
    {
        "name": "Milestone Completion",
        "value": 68.0,
        "unit": "%",
        "trend": "up",
        "previous": 60.0,
        "higher_is_better": True,
    },
]


class TestBuildReport:
    def test_returns_valid_html_structure(self):
        html = build_report(SAMPLE_KPIS)
        assert html.strip().startswith("<!DOCTYPE html>")
        assert "</html>" in html
        assert "<body" in html

    def test_contains_all_kpi_names(self):
        html = build_report(SAMPLE_KPIS)
        for kpi in SAMPLE_KPIS:
            assert kpi["name"] in html, f"Missing KPI name: {kpi['name']}"

    def test_contains_kpi_values(self):
        html = build_report(SAMPLE_KPIS)
        assert "82.5" in html
        assert "91.2" in html
        assert "11.4" in html
        assert "48.3" in html

    def test_contains_current_year(self):
        html = build_report(SAMPLE_KPIS)
        assert str(date.today().year) in html

    def test_dark_header_color_present(self):
        html = build_report(SAMPLE_KPIS)
        assert "#1a252f" in html

    def test_breakdown_project_names_rendered(self):
        html = build_report(SAMPLE_KPIS)
        assert "Alpha" in html
        assert "Beta" in html

    def test_uses_inline_styles_only(self):
        html = build_report(SAMPLE_KPIS)
        assert '<link rel="stylesheet"' not in html
        assert "style=" in html

    def test_previous_week_values_shown(self):
        html = build_report(SAMPLE_KPIS)
        assert "prev week" in html

    def test_empty_kpi_list_returns_valid_html(self):
        html = build_report([])
        assert "<!DOCTYPE html>" in html
        assert "KPI Dashboard" in html

    def test_single_kpi_renders(self):
        html = build_report([SAMPLE_KPIS[0]])
        assert "Utilization Rate" in html
        assert "82.5%" in html

    def test_charset_utf8_declared(self):
        html = build_report(SAMPLE_KPIS)
        assert "UTF-8" in html or "utf-8" in html


class TestTrendIndicator:
    def test_up_higher_is_better_is_green(self):
        html = _trend_indicator("up", True)
        assert "#27ae60" in html

    def test_up_lower_is_better_is_red(self):
        html = _trend_indicator("up", False)
        assert "#e74c3c" in html

    def test_down_lower_is_better_is_green(self):
        html = _trend_indicator("down", False)
        assert "#27ae60" in html

    def test_down_higher_is_better_is_red(self):
        html = _trend_indicator("down", True)
        assert "#e74c3c" in html

    def test_flat_trend_is_neutral_color(self):
        html = _trend_indicator("flat", True)
        assert "#95a5a6" in html

    def test_none_higher_is_better_is_neutral(self):
        html = _trend_indicator("up", None)
        assert "#95a5a6" in html

    def test_up_arrow_character_included(self):
        html = _trend_indicator("up", True)
        assert "&#9650;" in html

    def test_down_arrow_character_included(self):
        html = _trend_indicator("down", True)
        assert "&#9660;" in html

    def test_flat_arrow_character_included(self):
        html = _trend_indicator("flat", True)
        assert "&#9644;" in html


class TestFormatValue:
    def test_percent_no_space(self):
        assert _format_value(82.5, "%") == "82.5%"

    def test_whole_float_no_decimal(self):
        assert _format_value(82.0, "%") == "82%"

    def test_integer_with_space(self):
        assert _format_value(14, "tickets") == "14 tickets"

    def test_float_hours_with_space(self):
        assert _format_value(11.4, "hrs") == "11.4 hrs"

    def test_whole_float_people(self):
        assert _format_value(23.0, "people") == "23 people"

    def test_integer_people(self):
        assert _format_value(23, "people") == "23 people"

    def test_zero_percent(self):
        assert _format_value(0.0, "%") == "0%"

    def test_zero_tickets(self):
        assert _format_value(0, "tickets") == "0 tickets"
