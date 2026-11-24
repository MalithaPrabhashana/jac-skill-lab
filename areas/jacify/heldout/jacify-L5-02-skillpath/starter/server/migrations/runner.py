"""Apply the numbered .sql files in this folder once each, in order.

Run with `python -m migrations.runner`; the server also runs it on startup.
"""

import logging
import re
from pathlib import Path

from sqlalchemy import text
from sqlalchemy.engine import Engine

log = logging.getLogger("skillpath.migrations")
HERE = Path(__file__).parent
NAME = re.compile(r"^(\d{4})_[a-z0-9_]+\.sql$")


def pending(applied: set[str]) -> list[Path]:
    files = sorted(p for p in HERE.iterdir() if NAME.match(p.name))
    return [p for p in files if NAME.match(p.name).group(1) not in applied]


def statements(sql: str) -> list[str]:
    lines = [ln for ln in sql.splitlines() if not ln.strip().startswith("--")]
    return [s.strip() for s in "\n".join(lines).split(";") if s.strip()]


def migrate(engine: Engine) -> list[str]:
    done: list[str] = []
    with engine.begin() as conn:
        conn.execute(text("CREATE TABLE IF NOT EXISTS schema_version (version VARCHAR(4) PRIMARY KEY)"))
        applied = {row[0] for row in conn.execute(text("SELECT version FROM schema_version"))}
        for path in pending(applied):
            version = NAME.match(path.name).group(1)
            for stmt in statements(path.read_text()):
                conn.execute(text(stmt))
            conn.execute(text("INSERT INTO schema_version (version) VALUES (:v)"), {"v": version})
            log.info("applied migration %s", path.name)
            done.append(path.name)
    return done


if __name__ == "__main__":
    from app.db import engine

    logging.basicConfig(level=logging.INFO)
    migrate(engine)
