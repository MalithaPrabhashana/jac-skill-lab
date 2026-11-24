-- Companies, a person's current job, and job openings.
CREATE TABLE companies (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(200) NOT NULL,
    name_key VARCHAR(200) NOT NULL,
    CONSTRAINT uq_companies_owner_name UNIQUE (owner_id, name_key)
);
CREATE INDEX ix_companies_owner_id ON companies(owner_id);

CREATE TABLE employments (
    person_id INTEGER PRIMARY KEY REFERENCES people(id) ON DELETE CASCADE,
    company_id INTEGER NOT NULL REFERENCES companies(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL DEFAULT ''
);
CREATE INDEX ix_employments_company_id ON employments(company_id);

CREATE TABLE jobs (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    title VARCHAR(200) NOT NULL,
    company VARCHAR(200) NOT NULL,
    description TEXT NOT NULL DEFAULT ''
);
CREATE INDEX ix_jobs_owner_id ON jobs(owner_id);
