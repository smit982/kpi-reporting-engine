-- Seed data for kpi-reporting-engine
-- All dates are relative to CURRENT_DATE so the KPI queries return live results.

-- ============================================================
-- Projects (8 rows)
-- ============================================================
INSERT INTO projects (name, budget_total, start_date, end_date, status) VALUES
('Platform Migration',          250000.00, CURRENT_DATE - INTERVAL '180 days', CURRENT_DATE + INTERVAL '90 days',  'active'),
('Mobile App v2',               180000.00, CURRENT_DATE - INTERVAL '120 days', CURRENT_DATE + INTERVAL '60 days',  'active'),
('Data Warehouse Build',        320000.00, CURRENT_DATE - INTERVAL '90 days',  CURRENT_DATE + INTERVAL '180 days', 'active'),
('Customer Portal Redesign',     95000.00, CURRENT_DATE - INTERVAL '60 days',  CURRENT_DATE + INTERVAL '30 days',  'active'),
('API Gateway Rollout',         140000.00, CURRENT_DATE - INTERVAL '200 days', CURRENT_DATE - INTERVAL '14 days',  'completed'),
('Security Compliance Audit',    75000.00, CURRENT_DATE - INTERVAL '45 days',  CURRENT_DATE + INTERVAL '45 days',  'active'),
('ML Pipeline v1',              210000.00, CURRENT_DATE - INTERVAL '150 days', CURRENT_DATE + INTERVAL '100 days', 'active'),
('Legacy System Decommission',   60000.00, CURRENT_DATE - INTERVAL '30 days',  CURRENT_DATE + INTERVAL '120 days', 'active');


-- ============================================================
-- Resources (25 rows — distributed across active projects)
-- project IDs: 1=Platform Migration, 2=Mobile App v2, 3=Data Warehouse,
--              4=Customer Portal, 6=Security Audit, 7=ML Pipeline, 8=Legacy Decommission
-- ============================================================
INSERT INTO resources (name, role, hourly_rate, project_id, hours_available_per_week) VALUES
-- Platform Migration (project 1) — 5 people
('Jordan Kim',       'Senior Backend Engineer',  145.00, 1, 40.0),
('Mia Patel',        'DevOps Engineer',          130.00, 1, 40.0),
('Carlos Rivera',    'Backend Engineer',          110.00, 1, 40.0),
('Leah Okonkwo',     'QA Engineer',               95.00, 1, 40.0),
('Sam Torres',       'Tech Lead',                165.00, 1, 40.0),
-- Mobile App v2 (project 2) — 4 people
('Priya Nair',       'iOS Engineer',             125.00, 2, 40.0),
('Ethan Brooks',     'Android Engineer',         120.00, 2, 40.0),
('Fatima Hussain',   'UX Designer',               90.00, 2, 40.0),
('Noah Osei',        'Frontend Engineer',        115.00, 2, 40.0),
-- Data Warehouse Build (project 3) — 4 people
('Yuki Tanaka',      'Data Engineer',            135.00, 3, 40.0),
('Amara Diallo',     'Analytics Engineer',       120.00, 3, 40.0),
('Ravi Shankar',     'Data Engineer',            130.00, 3, 40.0),
('Elena Petrov',     'Database Administrator',   125.00, 3, 40.0),
-- Customer Portal Redesign (project 4) — 3 people
('Marcus Webb',      'Frontend Engineer',        115.00, 4, 40.0),
('Chloe Bergstrom',  'Full-Stack Engineer',      120.00, 4, 40.0),
('Darius Mensah',    'UX Researcher',             85.00, 4, 32.0),
-- Security Compliance Audit (project 6) — 2 people
('Ingrid Johansson', 'Security Engineer',        155.00, 6, 40.0),
('Felix Ortega',     'Compliance Analyst',       100.00, 6, 32.0),
-- ML Pipeline v1 (project 7) — 4 people
('Sophia Chen',      'ML Engineer',              150.00, 7, 40.0),
('Kwame Asante',     'ML Engineer',              145.00, 7, 40.0),
('Nadia Volkov',     'Data Scientist',           140.00, 7, 40.0),
('Tariq Hassan',     'MLOps Engineer',           135.00, 7, 40.0),
-- Legacy System Decommission (project 8) — 3 people
('Bridget Callahan', 'Senior Engineer',          125.00, 8, 40.0),
('Luis Castillo',    'Systems Analyst',           95.00, 8, 40.0),
('Aiko Fujimoto',    'Backend Engineer',         110.00, 8, 40.0);


-- ============================================================
-- Tickets (50 rows)
-- Spread across current week, previous week, and older periods.
-- SLA deadlines set per priority:
--   critical = +4h, high = +24h, medium = +72h, low = +168h
-- ============================================================
INSERT INTO tickets (project_id, title, status, priority, created_at, resolved_at, sla_deadline, assigned_to) VALUES
-- Current week — critical/high, mix of resolved and open
(1, 'Connection pool exhaustion under peak write load',
 'resolved', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '1 hour',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '3 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '4 hours', 1),

(2, 'Push notifications not delivered on Android 14',
 'resolved', 'high',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '2 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '10 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '26 hours', 7),

(3, 'dbt model fails on incremental run with null partition key',
 'resolved', 'high',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '4 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '20 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '28 hours', 10),

(1, 'Terraform plan shows unexpected security group deletion',
 'resolved', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '5 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '7 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '9 hours', 2),

(4, 'OAuth redirect loop on password reset flow',
 'in_progress', 'high',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '8 hours',
 NULL,
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '32 hours', 15),

(7, 'Feature store writes timing out during batch ingestion',
 'open', 'high',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '9 hours',
 NULL,
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '33 hours', 19),

(6, 'TLS 1.0 still enabled on two legacy endpoints',
 'resolved', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '10 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '12 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '14 hours', 17),

(2, 'Dark mode colors bleed into system keyboard on iOS',
 'resolved', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '12 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '36 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '84 hours', 6),

(8, 'Cron job writing to decommissioned table in prod',
 'resolved', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '14 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '16 hours',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '18 hours', 23),

(3, 'Redshift COPY failing on files with embedded newlines',
 'open', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '16 hours',
 NULL,
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '88 hours', 12),

(1, 'Cache invalidation race condition on user session update',
 'in_progress', 'high',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '18 hours',
 NULL,
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '42 hours', 3),

(7, 'Model serving latency regression after dependency upgrade',
 'open', 'high',
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '20 hours',
 NULL,
 DATE_TRUNC('week', CURRENT_DATE) + INTERVAL '44 hours', 20),

-- Previous week — most resolved, some within SLA
(1, 'Rolling deploy left stale pods in service mesh',
 'resolved', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '2 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '18 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '26 hours', 5),

(2, 'App crashes on launch for users with no locale set',
 'resolved', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '3 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '5 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '7 hours', 9),

(3, 'Airflow DAG skipping tasks silently on sensor timeout',
 'resolved', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '4 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '28 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '28 hours', 11),

(4, 'Search results do not respect locale-specific sort order',
 'resolved', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '6 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '30 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '78 hours', 14),

(6, 'API key rotation script skipping keys older than 1 year',
 'resolved', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '7 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '9 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '11 hours', 18),

(7, 'Training pipeline OOM on large embedding batch',
 'resolved', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '8 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '22 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '32 hours', 22),

(8, 'Data export to S3 writing duplicate records',
 'resolved', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '9 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '20 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '33 hours', 25),

(1, 'Health check endpoint returning 200 despite degraded DB',
 'resolved', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '10 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '44 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '82 hours', 4),

(2, 'Session tokens not invalidated after password change',
 'resolved', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '11 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '13 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '15 hours', 6),

(3, 'Materialized view refresh blocking downstream queries for 8 min',
 'resolved', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '12 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '30 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '36 hours', 13),

(4, 'Pagination breaks on filtered results exceeding 10k rows',
 'resolved', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '14 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '55 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '86 hours', 15),

(7, 'Gradient explosion in fine-tuning run not caught by monitor',
 'resolved', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '16 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '60 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '7 days' + INTERVAL '88 hours', 21),

-- 2 weeks ago — mostly resolved, some SLA misses
(1, 'Deployment pipeline blocked by flaky integration test',
 'resolved', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '3 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '40 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '27 hours', 3),

(2, 'Analytics events dropped when app is backgrounded on iOS 17',
 'resolved', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '5 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '50 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '77 hours', 7),

(3, 'Stale read replica serving dashboard queries after failover',
 'resolved', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '6 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '9 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '10 hours', 10),

(6, 'Vulnerability scanner returning false negatives on Alpine images',
 'resolved', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '7 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '22 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '31 hours', 17),

(7, 'Model registry not tagging champion model after evaluation',
 'resolved', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '8 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '26 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '32 hours', 19),

(8, 'Foreign key constraints not dropped before table migration',
 'resolved', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '9 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '11 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '13 hours', 24),

(1, 'Rate limiter using wall clock instead of sliding window',
 'resolved', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '12 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '60 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '84 hours', 1),

(4, 'CSV export missing rows when filter includes null values',
 'resolved', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '14 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '66 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '14 days' + INTERVAL '86 hours', 16),

-- 3+ weeks ago — all resolved
(1, 'Docker image layer caching broken after registry migration',
 'resolved', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '4 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '50 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '76 hours', 2),

(2, 'Biometric auth failing on Samsung One UI 6.0',
 'closed', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '5 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '20 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '29 hours', 8),

(3, 'Incremental load duplicating rows on DST boundary',
 'closed', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '6 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '22 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '30 hours', 11),

(7, 'Prediction service returning cached results after model swap',
 'closed', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '7 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '10 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '11 hours', 20),

(8, 'Backup validation job silently succeeding with empty archives',
 'closed', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '8 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '11 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '12 hours', 23),

(6, 'MFA bypass possible via account merge flow',
 'closed', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '9 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '12 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '21 days' + INTERVAL '13 hours', 18),

(1, 'gRPC keepalive misconfigured causing silent connection drops',
 'closed', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '3 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '48 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '75 hours', 5),

(4, 'Date picker component ignoring timezone offset for UTC-5',
 'closed', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '4 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '52 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '76 hours', 14),

(3, 'Partitioned table query planner ignoring index on created_at',
 'closed', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '5 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '20 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '29 hours', 13),

(7, 'A/B test assignment inconsistent across service restarts',
 'closed', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '6 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '22 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '30 hours', 21),

(2, 'In-app purchase receipt validation failing for family sharing',
 'closed', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '7 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '18 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '28 days' + INTERVAL '31 hours', 9),

(8, 'Archive job not respecting retention policy for audit logs',
 'closed', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '4 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '55 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '76 hours', 25),

(1, 'Config reload triggering thundering herd on warm instances',
 'closed', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '5 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '19 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '29 hours', 3),

(6, 'Certificate pinning not applied to third-party analytics SDK',
 'closed', 'high',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '6 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '21 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '30 hours', 17),

(3, 'Schema migration locking table for 12 minutes on production',
 'closed', 'critical',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '7 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '9 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '11 hours', 12),

(7, 'Explainability service returning empty shap values for tabular model',
 'closed', 'medium',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '8 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '62 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '35 days' + INTERVAL '80 hours', 22),

(4, 'Broken image fallback renders 0x0 div instead of placeholder',
 'closed', 'low',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '42 days' + INTERVAL '4 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '42 days' + INTERVAL '120 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '42 days' + INTERVAL '172 hours', 16),

(2, 'Onboarding carousel skips step 3 on first install after reinstall',
 'closed', 'low',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '42 days' + INTERVAL '5 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '42 days' + INTERVAL '130 hours',
 DATE_TRUNC('week', CURRENT_DATE) - INTERVAL '42 days' + INTERVAL '173 hours', 7);


-- ============================================================
-- Resource Hours (50 rows — 25 resources × 2 weeks)
-- week_start values: current ISO week and previous ISO week
-- ============================================================
INSERT INTO resource_hours (resource_id, project_id, week_start, hours_logged, hours_available) VALUES
-- Current week
(1,  1, DATE_TRUNC('week', CURRENT_DATE)::date, 36.5, 40.0),
(2,  1, DATE_TRUNC('week', CURRENT_DATE)::date, 38.0, 40.0),
(3,  1, DATE_TRUNC('week', CURRENT_DATE)::date, 34.5, 40.0),
(4,  1, DATE_TRUNC('week', CURRENT_DATE)::date, 37.0, 40.0),
(5,  1, DATE_TRUNC('week', CURRENT_DATE)::date, 40.0, 40.0),
(6,  2, DATE_TRUNC('week', CURRENT_DATE)::date, 38.5, 40.0),
(7,  2, DATE_TRUNC('week', CURRENT_DATE)::date, 35.0, 40.0),
(8,  2, DATE_TRUNC('week', CURRENT_DATE)::date, 32.0, 40.0),
(9,  2, DATE_TRUNC('week', CURRENT_DATE)::date, 39.5, 40.0),
(10, 3, DATE_TRUNC('week', CURRENT_DATE)::date, 37.5, 40.0),
(11, 3, DATE_TRUNC('week', CURRENT_DATE)::date, 36.0, 40.0),
(12, 3, DATE_TRUNC('week', CURRENT_DATE)::date, 38.0, 40.0),
(13, 3, DATE_TRUNC('week', CURRENT_DATE)::date, 35.5, 40.0),
(14, 4, DATE_TRUNC('week', CURRENT_DATE)::date, 33.0, 40.0),
(15, 4, DATE_TRUNC('week', CURRENT_DATE)::date, 38.0, 40.0),
(16, 4, DATE_TRUNC('week', CURRENT_DATE)::date, 28.0, 32.0),
(17, 6, DATE_TRUNC('week', CURRENT_DATE)::date, 39.0, 40.0),
(18, 6, DATE_TRUNC('week', CURRENT_DATE)::date, 30.0, 32.0),
(19, 7, DATE_TRUNC('week', CURRENT_DATE)::date, 40.0, 40.0),
(20, 7, DATE_TRUNC('week', CURRENT_DATE)::date, 38.5, 40.0),
(21, 7, DATE_TRUNC('week', CURRENT_DATE)::date, 37.0, 40.0),
(22, 7, DATE_TRUNC('week', CURRENT_DATE)::date, 39.0, 40.0),
(23, 8, DATE_TRUNC('week', CURRENT_DATE)::date, 34.0, 40.0),
(24, 8, DATE_TRUNC('week', CURRENT_DATE)::date, 36.5, 40.0),
(25, 8, DATE_TRUNC('week', CURRENT_DATE)::date, 37.5, 40.0),
-- Previous week
(1,  1, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 38.0, 40.0),
(2,  1, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 35.5, 40.0),
(3,  1, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 32.0, 40.0),
(4,  1, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 36.0, 40.0),
(5,  1, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 39.5, 40.0),
(6,  2, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 36.0, 40.0),
(7,  2, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 32.5, 40.0),
(8,  2, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 30.0, 40.0),
(9,  2, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 38.0, 40.0),
(10, 3, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 35.0, 40.0),
(11, 3, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 34.5, 40.0),
(12, 3, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 36.0, 40.0),
(13, 3, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 33.0, 40.0),
(14, 4, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 30.0, 40.0),
(15, 4, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 36.5, 40.0),
(16, 4, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 26.0, 32.0),
(17, 6, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 37.5, 40.0),
(18, 6, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 28.0, 32.0),
(19, 7, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 38.0, 40.0),
(20, 7, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 36.0, 40.0),
(21, 7, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 35.5, 40.0),
(22, 7, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 37.0, 40.0),
(23, 8, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 32.0, 40.0),
(24, 8, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 35.0, 40.0),
(25, 8, DATE_TRUNC('week', CURRENT_DATE - INTERVAL '7 days')::date, 35.5, 40.0);


-- ============================================================
-- Milestones (25 rows across active projects)
-- ============================================================
INSERT INTO milestones (project_id, name, due_date, completed_at, status) VALUES
-- Platform Migration (project 1)
(1, 'Infrastructure audit and dependency mapping complete',
 CURRENT_DATE - INTERVAL '150 days',
 NOW() - INTERVAL '145 days', 'completed'),
(1, 'Dev environment parity with production achieved',
 CURRENT_DATE - INTERVAL '120 days',
 NOW() - INTERVAL '115 days', 'completed'),
(1, 'Staging cutover complete with zero data loss verified',
 CURRENT_DATE - INTERVAL '60 days',
 NOW() - INTERVAL '55 days', 'completed'),
(1, 'Production traffic shifted to new platform',
 CURRENT_DATE + INTERVAL '30 days',
 NULL, 'in_progress'),
(1, 'Decommission old infra and close out runbooks',
 CURRENT_DATE + INTERVAL '80 days',
 NULL, 'pending'),
-- Mobile App v2 (project 2)
(2, 'Design system tokens and component library finalized',
 CURRENT_DATE - INTERVAL '90 days',
 NOW() - INTERVAL '85 days', 'completed'),
(2, 'Core navigation and auth flows implemented',
 CURRENT_DATE - INTERVAL '60 days',
 NOW() - INTERVAL '58 days', 'completed'),
(2, 'Push notification and deep link infrastructure shipped',
 CURRENT_DATE - INTERVAL '30 days',
 NOW() - INTERVAL '28 days', 'completed'),
(2, 'Beta release to internal testers',
 CURRENT_DATE + INTERVAL '10 days',
 NULL, 'in_progress'),
(2, 'App Store submission and public launch',
 CURRENT_DATE + INTERVAL '50 days',
 NULL, 'pending'),
-- Data Warehouse Build (project 3)
(3, 'Source system connectors and ingestion pipelines live',
 CURRENT_DATE - INTERVAL '70 days',
 NOW() - INTERVAL '65 days', 'completed'),
(3, 'Historical backfill complete for all tier-1 sources',
 CURRENT_DATE - INTERVAL '45 days',
 NOW() - INTERVAL '40 days', 'completed'),
(3, 'Data quality framework and alerting deployed',
 CURRENT_DATE - INTERVAL '20 days',
 NOW() - INTERVAL '15 days', 'completed'),
(3, 'Self-serve analytics layer available to stakeholders',
 CURRENT_DATE + INTERVAL '20 days',
 NULL, 'in_progress'),
(3, 'SLA reporting and data freshness dashboards live',
 CURRENT_DATE + INTERVAL '60 days',
 NULL, 'pending'),
-- Customer Portal Redesign (project 4)
(4, 'Information architecture and user research synthesis done',
 CURRENT_DATE - INTERVAL '45 days',
 NOW() - INTERVAL '40 days', 'completed'),
(4, 'High-fidelity prototypes signed off by stakeholders',
 CURRENT_DATE - INTERVAL '20 days',
 NOW() - INTERVAL '18 days', 'completed'),
(4, 'Frontend implementation of core pages complete',
 CURRENT_DATE + INTERVAL '5 days',
 NULL, 'in_progress'),
(4, 'User acceptance testing sign-off',
 CURRENT_DATE + INTERVAL '20 days',
 NULL, 'pending'),
-- Security Compliance Audit (project 6)
(6, 'Asset inventory and threat model complete',
 CURRENT_DATE - INTERVAL '30 days',
 NOW() - INTERVAL '26 days', 'completed'),
(6, 'Remediation of critical and high findings',
 CURRENT_DATE + INTERVAL '10 days',
 NULL, 'in_progress'),
(6, 'External penetration test complete',
 CURRENT_DATE + INTERVAL '30 days',
 NULL, 'pending'),
-- ML Pipeline v1 (project 7)
(7, 'Feature store schema and backfill pipelines complete',
 CURRENT_DATE - INTERVAL '100 days',
 NOW() - INTERVAL '95 days', 'completed'),
(7, 'Model training infrastructure and experiment tracking live',
 CURRENT_DATE - INTERVAL '60 days',
 NOW() - INTERVAL '55 days', 'completed'),
(7, 'Champion model deployed to production serving endpoint',
 CURRENT_DATE + INTERVAL '25 days',
 NULL, 'in_progress');
