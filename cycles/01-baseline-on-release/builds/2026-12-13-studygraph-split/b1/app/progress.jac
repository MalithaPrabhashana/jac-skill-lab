import datetime;
import from stdjac { ByError }

def:prot study_streak -> StreakInfo;
def:prot course_progress(course_id: str) -> CourseProgress;
def:prot weekly_summary(course_id: str, refresh: bool = False) -> WeeklySummary;
