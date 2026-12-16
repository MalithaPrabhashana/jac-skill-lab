"""Charts for progress: quizzes per day over 30 days with hover and a table view, and a strip of study days."""

def:pub short_day(day: str) -> str;

def:pub QuizChart(days: list[DayStat], title: str = "Quizzes taken, last 30 days") -> JsxElement;

def:pub StudyStrip(days: list[DayStat]) -> JsxElement;
