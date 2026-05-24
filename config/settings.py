import os

DB_CONFIG = {
    "host": os.getenv("DB_HOST", "localhost"),
    "port": int(os.getenv("DB_PORT", "5432")),
    "dbname": os.getenv("DB_NAME", "kpi_reporting"),
    "user": os.getenv("DB_USER", "postgres"),
    "password": os.getenv("DB_PASSWORD", ""),
}

SMTP_CONFIG = {
    "host": os.getenv("SMTP_HOST", "smtp.gmail.com"),
    "port": int(os.getenv("SMTP_PORT", "587")),
    "user": os.getenv("SMTP_USER", ""),
    "password": os.getenv("SMTP_PASSWORD", ""),
    "use_tls": os.getenv("SMTP_TLS", "true").lower() == "true",
}

EMAIL_RECIPIENTS = [
    addr.strip()
    for addr in os.getenv("REPORT_RECIPIENTS", "").split(",")
    if addr.strip()
]

EMAIL_SENDER = os.getenv("REPORT_SENDER", SMTP_CONFIG["user"])
EMAIL_SUBJECT_TEMPLATE = "Weekly KPI Report — {date}"

POOL_MIN_CONN = int(os.getenv("POOL_MIN_CONN", "1"))
POOL_MAX_CONN = int(os.getenv("POOL_MAX_CONN", "5"))
