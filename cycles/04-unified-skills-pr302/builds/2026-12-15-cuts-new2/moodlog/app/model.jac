"""What an entry is as it crosses between the server and a page, and the rules its day, mood and tags keep."""

obj EntryView {
    has id: str,
        day: str,
        mood: int,
        tags: list[str] = [],
        note: str = "";
}

def clean_tags(raw: list[str]) -> list[str];

def split_tags(text: str) -> list[str];

def day_problem(day: str) -> str;

def mood_problem(mood: int) -> str;

def mood_label(mood: int) -> str;
