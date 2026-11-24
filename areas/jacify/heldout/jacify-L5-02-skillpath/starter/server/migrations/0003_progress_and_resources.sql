-- Learned topics and study resources.
CREATE TABLE progress (
    topic_id INTEGER PRIMARY KEY REFERENCES topics(id) ON DELETE CASCADE,
    learned_at DATETIME DEFAULT CURRENT_TIMESTAMP
);

CREATE TABLE resources (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    topic_id INTEGER NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    title VARCHAR(300) NOT NULL,
    url VARCHAR(1000) NOT NULL,
    position INTEGER NOT NULL DEFAULT 0
);
CREATE INDEX ix_resources_topic_id ON resources(topic_id);
