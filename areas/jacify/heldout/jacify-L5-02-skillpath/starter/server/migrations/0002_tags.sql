-- Tags, shared by the topics of one owner.
CREATE TABLE tags (
    id INTEGER PRIMARY KEY AUTOINCREMENT,
    owner_id INTEGER NOT NULL REFERENCES users(id) ON DELETE CASCADE,
    name VARCHAR(80) NOT NULL,
    CONSTRAINT uq_tags_owner_name UNIQUE (owner_id, name)
);
CREATE INDEX ix_tags_owner_id ON tags(owner_id);

CREATE TABLE topic_tags (
    topic_id INTEGER NOT NULL REFERENCES topics(id) ON DELETE CASCADE,
    tag_id INTEGER NOT NULL REFERENCES tags(id) ON DELETE CASCADE,
    PRIMARY KEY (topic_id, tag_id)
);
CREATE INDEX ix_topic_tags_tag_id ON topic_tags(tag_id);
