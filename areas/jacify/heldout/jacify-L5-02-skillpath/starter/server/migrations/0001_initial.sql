-- Accounts, topics and prerequisites.
CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username VARCHAR(80) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE topics (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(200) NOT NULL,
    name_key VARCHAR(200) NOT NULL,
    summary TEXT NOT NULL DEFAULT '',
    hours INTEGER NOT NULL DEFAULT 0,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP,
    CONSTRAINT uq_topics_owner_name UNIQUE (owner_id, name_key)
);
CREATE INDEX ix_topics_owner_id ON topics(owner_id);

CREATE TABLE prerequisites (
    topic_id INTEGER NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    requires_id INTEGER NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    PRIMARY KEY (topic_id, requires_id)
);
CREATE INDEX ix_prerequisites_requires_id ON prerequisites(requires_id);
