from datetime import date, timedelta
from decimal import Decimal
from unittest.mock import MagicMock, patch

import pytest

from src.kpi_calculator import (
    _trend,
    _week_start,
    avg_resolution_time,
    budget_burn_rate,
    headcount_by_project,
    milestone_completion_pct,
    open_ticket_count,
    sla_compliance,
    tickets_resolved_weekly,
    utilization_rate,
)

CW = _week_start(0)
PW = _week_start(1)


@pytest.fixture
def conn():
    return MagicMock()


class TestWeekStartHelper:
    def test_returns_monday(self):
        result = _week_start(0)
        assert result.weekday() == 0

    def test_offset_one_is_previous_monday(self):
        assert _week_start(1) == _week_start(0) - timedelta(weeks=1)


class TestTrendHelper:
    def test_up_when_current_greater(self):
        assert _trend(80.0, 70.0) == "up"

    def test_down_when_current_less(self):
        assert _trend(60.0, 70.0) == "down"

    def test_flat_when_equal(self):
        assert _trend(70.0, 70.0) == "flat"

    def test_flat_when_previous_zero(self):
        assert _trend(50.0, 0.0) == "flat"


class TestUtilizationRate:
    def test_returns_correct_percentage(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [
                {"week_start": CW, "rate": Decimal("85.0")},
                {"week_start": PW, "rate": Decimal("78.0")},
            ]
            result = utilization_rate(conn)

        assert result["name"] == "Utilization Rate"
        assert result["value"] == 85.0
        assert result["unit"] == "%"
        assert result["trend"] == "up"
        assert result["previous"] == 78.0
        assert result["higher_is_better"] is True

    def test_trend_down_when_rate_drops(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [
                {"week_start": CW, "rate": Decimal("70.0")},
                {"week_start": PW, "rate": Decimal("85.0")},
            ]
            result = utilization_rate(conn)

        assert result["trend"] == "down"

    def test_returns_zero_when_no_data(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = utilization_rate(conn)

        assert result["value"] == 0.0
        assert result["trend"] == "flat"

    def test_handles_none_rate(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [{"week_start": CW, "rate": None}]
            result = utilization_rate(conn)

        assert result["value"] == 0.0


class TestSlaCompliance:
    def test_calculates_percentage_correctly(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [
                {"week_start": CW, "total": 10, "within_sla": 9},
                {"week_start": PW, "total": 8, "within_sla": 6},
            ]
            result = sla_compliance(conn)

        assert result["value"] == 90.0
        assert result["previous"] == 75.0
        assert result["trend"] == "up"

    def test_handles_zero_tickets(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [{"week_start": CW, "total": 0, "within_sla": 0}]
            result = sla_compliance(conn)

        assert result["value"] == 0.0

    def test_handles_empty_result(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = sla_compliance(conn)

        assert result["value"] == 0.0
        assert result["unit"] == "%"

    def test_higher_is_better_true(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = sla_compliance(conn)

        assert result["higher_is_better"] is True


class TestAvgResolutionTime:
    def test_returns_hours(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [
                {"week_start": CW, "avg_hours": Decimal("12.5")},
                {"week_start": PW, "avg_hours": Decimal("18.0")},
            ]
            result = avg_resolution_time(conn)

        assert result["value"] == 12.5
        assert result["unit"] == "hrs"
        assert result["trend"] == "down"

    def test_higher_is_better_false(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = avg_resolution_time(conn)

        assert result["higher_is_better"] is False

    def test_trend_up_when_time_increases(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [
                {"week_start": CW, "avg_hours": Decimal("20.0")},
                {"week_start": PW, "avg_hours": Decimal("15.0")},
            ]
            result = avg_resolution_time(conn)

        assert result["trend"] == "up"

    def test_handles_no_resolved_tickets(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = avg_resolution_time(conn)

        assert result["value"] == 0.0


class TestOpenTicketCount:
    def test_returns_current_open_count(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [{"current_open": 14, "prev_open": 20}]
            result = open_ticket_count(conn)

        assert result["value"] == 14
        assert result["previous"] == 20
        assert result["trend"] == "down"

    def test_higher_is_better_false(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = open_ticket_count(conn)

        assert result["higher_is_better"] is False

    def test_handles_empty_result(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[{}]):
            result = open_ticket_count(conn)

        assert result["value"] == 0
        assert result["previous"] == 0

    def test_trend_up_when_open_tickets_increase(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [{"current_open": 25, "prev_open": 14}]
            result = open_ticket_count(conn)

        assert result["trend"] == "up"


class TestTicketsResolvedWeekly:
    def test_counts_resolved_this_week(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [{"current_resolved": 7, "prev_resolved": 4}]
            result = tickets_resolved_weekly(conn)

        assert result["value"] == 7
        assert result["previous"] == 4
        assert result["trend"] == "up"

    def test_unit_is_tickets(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[{}]):
            result = tickets_resolved_weekly(conn)

        assert result["unit"] == "tickets"

    def test_higher_is_better_true(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = tickets_resolved_weekly(conn)

        assert result["higher_is_better"] is True

    def test_handles_no_resolutions(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [{"current_resolved": 0, "prev_resolved": 0}]
            result = tickets_resolved_weekly(conn)

        assert result["value"] == 0
        assert result["trend"] == "flat"


class TestHeadcountByProject:
    def test_returns_total_headcount(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [
                {"project_name": "Alpha", "headcount": 5},
                {"project_name": "Beta", "headcount": 8},
            ]
            result = headcount_by_project(conn)

        assert result["value"] == 13
        assert len(result["breakdown"]) == 2

    def test_breakdown_structure(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [{"project_name": "Gamma", "headcount": 3}]
            result = headcount_by_project(conn)

        assert result["breakdown"][0]["project"] == "Gamma"
        assert result["breakdown"][0]["count"] == 3

    def test_trend_always_flat(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = headcount_by_project(conn)

        assert result["trend"] == "flat"

    def test_higher_is_better_none(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = headcount_by_project(conn)

        assert result["higher_is_better"] is None

    def test_zero_headcount_project(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [{"project_name": "Ghost Project", "headcount": 0}]
            result = headcount_by_project(conn)

        assert result["value"] == 0


class TestBudgetBurnRate:
    def test_calculates_burn_percentage(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [
                {
                    "name": "Project X",
                    "budget_total": Decimal("100000"),
                    "cost_current": Decimal("45000"),
                    "cost_prev": Decimal("38000"),
                }
            ]
            result = budget_burn_rate(conn)

        assert result["value"] == 45.0
        assert result["previous"] == 38.0
        assert result["trend"] == "up"

    def test_handles_zero_budget(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = budget_burn_rate(conn)

        assert result["value"] == 0.0

    def test_breakdown_contains_project_burn(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [
                {
                    "name": "Project Y",
                    "budget_total": Decimal("50000"),
                    "cost_current": Decimal("25000"),
                    "cost_prev": Decimal("20000"),
                }
            ]
            result = budget_burn_rate(conn)

        assert result["breakdown"][0]["project"] == "Project Y"
        assert result["breakdown"][0]["burn_pct"] == 50.0

    def test_higher_is_better_false(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = budget_burn_rate(conn)

        assert result["higher_is_better"] is False

    def test_aggregates_multiple_projects(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [
                {
                    "name": "A",
                    "budget_total": Decimal("100000"),
                    "cost_current": Decimal("30000"),
                    "cost_prev": Decimal("20000"),
                },
                {
                    "name": "B",
                    "budget_total": Decimal("100000"),
                    "cost_current": Decimal("50000"),
                    "cost_prev": Decimal("40000"),
                },
            ]
            result = budget_burn_rate(conn)

        assert result["value"] == 40.0
        assert result["previous"] == 30.0


class TestMilestoneCompletionPct:
    def test_calculates_completion_percentage(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [
                {"total": 20, "completed_now": 15, "completed_prev": 12}
            ]
            result = milestone_completion_pct(conn)

        assert result["value"] == 75.0
        assert result["previous"] == 60.0
        assert result["trend"] == "up"

    def test_handles_no_milestones(self, conn):
        with patch("src.kpi_calculator.execute_query") as mock_eq:
            mock_eq.return_value = [{"total": 0, "completed_now": 0, "completed_prev": 0}]
            result = milestone_completion_pct(conn)

        assert result["value"] == 0.0

    def test_handles_empty_result(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = milestone_completion_pct(conn)

        assert result["value"] == 0.0

    def test_higher_is_better_true(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = milestone_completion_pct(conn)

        assert result["higher_is_better"] is True

    def test_unit_is_percent(self, conn):
        with patch("src.kpi_calculator.execute_query", return_value=[]):
            result = milestone_completion_pct(conn)

        assert result["unit"] == "%"
