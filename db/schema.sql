CREATE TABLE IF NOT EXISTS projects (
    id           SERIAL PRIMARY KEY,
    name         VARCHAR(100)    NOT NULL,
    budget_total DECIMAL(12, 2)  NOT NULL,
    start_date   DATE            NOT NULL,
    end_date     DATE,
    status       VARCHAR(20)     NOT NULL DEFAULT 'active',
    created_at   TIMESTAMP       NOT NULL DEFAULT NOW(),
    CONSTRAINT projects_status_check CHECK (status IN ('active', 'on_hold', 'completed', 'cancelled'))
);

CREATE TABLE IF NOT EXISTS resources (
    id                     SERIAL PRIMARY KEY,
    name                   VARCHAR(100)  NOT NULL,
    role                   VARCHAR(60)   NOT NULL,
    hourly_rate            DECIMAL(8, 2) NOT NULL,
    project_id             INTEGER       REFERENCES projects(id) ON DELETE SET NULL,
    hours_available_per_week DECIMAL(5, 2) NOT NULL DEFAULT 40.0,
    created_at             TIMESTAMP     NOT NULL DEFAULT NOW()
);

CREATE TABLE IF NOT EXISTS tickets (
    id          SERIAL PRIMARY KEY,
    project_id  INTEGER      REFERENCES projects(id) ON DELETE CASCADE,
    title       VARCHAR(200) NOT NULL,
    status      VARCHAR(20)  NOT NULL DEFAULT 'open',
    priority    VARCHAR(10)  NOT NULL DEFAULT 'medium',
    created_at  TIMESTAMP    NOT NULL DEFAULT NOW(),
    resolved_at TIMESTAMP,
    sla_deadline TIMESTAMP,
    assigned_to INTEGER      REFERENCES resources(id) ON DELETE SET NULL,
    CONSTRAINT tickets_status_check   CHECK (status   IN ('open', 'in_progress', 'resolved', 'closed')),
    CONSTRAINT tickets_priority_check CHECK (priority IN ('low', 'medium', 'high', 'critical'))
);

CREATE TABLE IF NOT EXISTS resource_hours (
    id              SERIAL PRIMARY KEY,
    resource_id     INTEGER       NOT NULL REFERENCES resources(id) ON DELETE CASCADE,
    project_id      INTEGER       NOT NULL REFERENCES projects(id)  ON DELETE CASCADE,
    week_start      DATE          NOT NULL,
    hours_logged    DECIMAL(5, 2) NOT NULL,
    hours_available DECIMAL(5, 2) NOT NULL DEFAULT 40.0,
    CONSTRAINT resource_hours_positive CHECK (hours_logged >= 0 AND hours_available > 0),
    UNIQUE (resource_id, week_start)
);

CREATE TABLE IF NOT EXISTS milestones (
    id           SERIAL PRIMARY KEY,
    project_id   INTEGER      NOT NULL REFERENCES projects(id) ON DELETE CASCADE,
    name         VARCHAR(200) NOT NULL,
    due_date     DATE,
    completed_at TIMESTAMP,
    status       VARCHAR(20)  NOT NULL DEFAULT 'pending',
    CONSTRAINT milestones_status_check CHECK (status IN ('pending', 'in_progress', 'completed', 'blocked'))
);

CREATE INDEX IF NOT EXISTS idx_tickets_project_id   ON tickets(project_id);
CREATE INDEX IF NOT EXISTS idx_tickets_status        ON tickets(status);
CREATE INDEX IF NOT EXISTS idx_tickets_created_at    ON tickets(created_at);
CREATE INDEX IF NOT EXISTS idx_tickets_resolved_at   ON tickets(resolved_at);
CREATE INDEX IF NOT EXISTS idx_rh_week_start         ON resource_hours(week_start);
CREATE INDEX IF NOT EXISTS idx_rh_resource_id        ON resource_hours(resource_id);
CREATE INDEX IF NOT EXISTS idx_milestones_project_id ON milestones(project_id);
CREATE INDEX IF NOT EXISTS idx_milestones_status     ON milestones(status);
