-- Accounts, people and connections.
CREATE TABLE users (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    username VARCHAR(80) NOT NULL UNIQUE,
    password_hash VARCHAR(255) NOT NULL,
    created_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE people (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(200) NOT NULL,
    name_key VARCHAR(200) NOT NULL,
    headline VARCHAR(300) NOT NULL DEFAULT '',
    skills_csv TEXT NOT NULL DEFAULT '',
    CONSTRAINT uq_people_owner_name UNIQUE (owner_id, name_key)
);
CREATE INDEX ix_people_owner_id ON people(owner_id);

CREATE TABLE connections (
    from_id INTEGER NOT NULL REFERENCES people(id) ON DELETE CASCADE,
    to_id INTEGER NOT NULL REFERENCES people(id) ON DELETE CASCADE,
    PRIMARY KEY (from_id, to_id)
);
CREATE INDEX ix_connections_to_id ON connections(to_id);
