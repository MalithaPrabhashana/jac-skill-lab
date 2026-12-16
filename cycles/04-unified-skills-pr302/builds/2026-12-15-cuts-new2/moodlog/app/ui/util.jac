"""Small helpers the pages share: today's date where the browser is, and the face that shows a mood."""

def today_iso -> str;

def mood_face(mood: int) -> str;

def problem_text(err: any) -> str;

def query_tag -> str;

def show_tag_in_address(tag: str);

def days_back(count: int) -> list[str];
