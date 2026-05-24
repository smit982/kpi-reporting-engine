from datetime import date

ARROW_UP = "&#9650;"
ARROW_DOWN = "&#9660;"
ARROW_FLAT = "&#9644;"

_COLOR_POSITIVE = "#27ae60"
_COLOR_NEGATIVE = "#e74c3c"
_COLOR_NEUTRAL = "#95a5a6"


def _trend_indicator(trend: str, higher_is_better) -> str:
    if trend == "flat" or higher_is_better is None:
        return f'<span style="color:{_COLOR_NEUTRAL};font-size:16px;">{ARROW_FLAT}</span>'
    is_positive = (trend == "up" and higher_is_better) or (
        trend == "down" and not higher_is_better
    )
    color = _COLOR_POSITIVE if is_positive else _COLOR_NEGATIVE
    arrow = ARROW_UP if trend == "up" else ARROW_DOWN
    return f'<span style="color:{color};font-size:16px;font-weight:bold;">{arrow}</span>'


def _format_value(value, unit: str) -> str:
    sep = "" if unit == "%" else " "
    if isinstance(value, float):
        if value == int(value):
            return f"{int(value)}{sep}{unit}"
        return f"{value:.1f}{sep}{unit}"
    return f"{value}{sep}{unit}"


def _breakdown_table(items: list, unit: str) -> str:
    rows = "".join(
        f"""<tr>
            <td style="padding:4px 8px;color:#555;font-size:12px;border-bottom:1px solid #f0f0f0;">
                {item.get("project", "")}
            </td>
            <td style="padding:4px 8px;text-align:right;color:#333;font-size:12px;
                       border-bottom:1px solid #f0f0f0;font-weight:500;">
                {_format_value(item.get("count", item.get("burn_pct", 0)), unit)}
            </td>
        </tr>"""
        for item in items
    )
    return f"""<table style="width:100%;border-collapse:collapse;margin-top:10px;">
        {rows}
    </table>"""


def _kpi_card(kpi: dict) -> str:
    trend_html = _trend_indicator(kpi["trend"], kpi.get("higher_is_better"))
    value_str = _format_value(kpi["value"], kpi["unit"])
    prev_str = _format_value(kpi["previous"], kpi["unit"])

    breakdown_html = ""
    if kpi.get("breakdown"):
        breakdown_html = _breakdown_table(kpi["breakdown"], kpi["unit"])

    return f"""<div style="
        background:#ffffff;
        border:1px solid #e0e4e8;
        border-radius:6px;
        padding:18px 22px;
        margin-bottom:14px;
    ">
        <table width="100%" cellpadding="0" cellspacing="0">
            <tr>
                <td style="font-size:11px;color:#8a9bb0;text-transform:uppercase;
                           letter-spacing:0.8px;font-weight:600;">
                    {kpi["name"]}
                </td>
                <td style="text-align:right;vertical-align:top;">
                    {trend_html}
                </td>
            </tr>
        </table>
        <div style="margin-top:8px;">
            <span style="font-size:30px;font-weight:700;color:#1a252f;
                         letter-spacing:-0.5px;">{value_str}</span>
        </div>
        <div style="margin-top:5px;font-size:12px;color:#aab4be;">
            prev week: {prev_str}
        </div>
        {breakdown_html}
    </div>"""


def build_report(kpis: list) -> str:
    report_date = date.today().strftime("%B %d, %Y")
    cards = "".join(_kpi_card(k) for k in kpis)

    return f"""<!DOCTYPE html>
<html lang="en">
<head>
    <meta charset="UTF-8">
    <meta name="viewport" content="width=device-width,initial-scale=1.0">
    <title>Weekly KPI Report</title>
</head>
<body style="margin:0;padding:0;background:#f0f2f5;
             font-family:-apple-system,BlinkMacSystemFont,'Segoe UI',Roboto,sans-serif;">
    <table width="100%" cellpadding="0" cellspacing="0"
           style="background:#f0f2f5;min-height:100vh;">
        <tr>
            <td align="center" style="padding:36px 16px;">
                <table width="600" cellpadding="0" cellspacing="0"
                       style="max-width:600px;width:100%;">

                    <tr>
                        <td style="background:#1a252f;border-radius:8px 8px 0 0;
                                   padding:30px 32px 26px;">
                            <p style="margin:0 0 4px;font-size:11px;color:#5d7a8a;
                                      text-transform:uppercase;letter-spacing:1.2px;
                                      font-weight:600;">
                                Automated Weekly Report
                            </p>
                            <h1 style="margin:0;font-size:24px;font-weight:700;
                                       color:#ffffff;letter-spacing:-0.3px;">
                                KPI Dashboard
                            </h1>
                            <p style="margin:10px 0 0;font-size:13px;color:#7f9aaa;">
                                Week of {report_date}
                            </p>
                        </td>
                    </tr>

                    <tr>
                        <td style="background:#f0f2f5;padding:20px 32px 8px;">
                            {cards}
                        </td>
                    </tr>

                    <tr>
                        <td style="background:#e8ebef;border-radius:0 0 8px 8px;
                                   padding:14px 32px;text-align:center;">
                            <p style="margin:0;font-size:11px;color:#9aaab4;">
                                Delivered every Monday at 06:00
                                &nbsp;&middot;&nbsp;
                                kpi-reporting-engine
                            </p>
                        </td>
                    </tr>

                </table>
            </td>
        </tr>
    </table>
</body>
</html>"""
