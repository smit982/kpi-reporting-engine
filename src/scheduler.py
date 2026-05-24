import logging
import smtplib
import time
from datetime import date
from email.mime.multipart import MIMEMultipart
from email.mime.text import MIMEText
from pathlib import Path

import schedule

from .db_connector import close_pool, get_connection, release_connection
from .kpi_calculator import (
    avg_resolution_time,
    budget_burn_rate,
    headcount_by_project,
    milestone_completion_pct,
    open_ticket_count,
    sla_compliance,
    tickets_resolved_weekly,
    utilization_rate,
)
from .report_builder import build_report
from config.settings import (
    EMAIL_RECIPIENTS,
    EMAIL_SENDER,
    EMAIL_SUBJECT_TEMPLATE,
    SMTP_CONFIG,
)

_LOG_DIR = Path(__file__).resolve().parent.parent / "logs"
_LOG_DIR.mkdir(exist_ok=True)

logging.basicConfig(
    level=logging.INFO,
    format="%(asctime)s  %(levelname)-8s  %(name)s — %(message)s",
    handlers=[
        logging.FileHandler(_LOG_DIR / "report.log"),
        logging.StreamHandler(),
    ],
)
logger = logging.getLogger(__name__)


def _collect_kpis(conn) -> list:
    return [
        utilization_rate(conn),
        sla_compliance(conn),
        avg_resolution_time(conn),
        open_ticket_count(conn),
        tickets_resolved_weekly(conn),
        headcount_by_project(conn),
        budget_burn_rate(conn),
        milestone_completion_pct(conn),
    ]


def _send_email(html: str) -> None:
    if not EMAIL_RECIPIENTS:
        logger.warning("No recipients configured — skipping email delivery")
        return

    msg = MIMEMultipart("alternative")
    msg["Subject"] = EMAIL_SUBJECT_TEMPLATE.format(
        date=date.today().strftime("%B %d, %Y")
    )
    msg["From"] = EMAIL_SENDER
    msg["To"] = ", ".join(EMAIL_RECIPIENTS)
    msg.attach(MIMEText(html, "html", "utf-8"))

    with smtplib.SMTP(SMTP_CONFIG["host"], SMTP_CONFIG["port"]) as server:
        if SMTP_CONFIG["use_tls"]:
            server.starttls()
        if SMTP_CONFIG["user"]:
            server.login(SMTP_CONFIG["user"], SMTP_CONFIG["password"])
        server.sendmail(EMAIL_SENDER, EMAIL_RECIPIENTS, msg.as_string())

    logger.info("Email delivered to %d recipient(s)", len(EMAIL_RECIPIENTS))


def run_report() -> None:
    logger.info("Starting KPI report generation")
    conn = None
    try:
        conn = get_connection()
        kpis = _collect_kpis(conn)
        html = build_report(kpis)
        _send_email(html)
        logger.info("Report pipeline completed successfully")
    except Exception:
        logger.exception("Report pipeline failed")
    finally:
        if conn is not None:
            release_connection(conn)


if __name__ == "__main__":
    schedule.every().monday.at("06:00").do(run_report)
    logger.info("Scheduler started — fires every Monday at 06:00")
    try:
        while True:
            schedule.run_pending()
            time.sleep(60)
    except KeyboardInterrupt:
        logger.info("Scheduler stopped by user")
    finally:
        close_pool()
