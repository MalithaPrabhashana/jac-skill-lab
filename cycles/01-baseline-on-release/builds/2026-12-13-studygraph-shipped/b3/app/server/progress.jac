import time;
import from stdjac { ByError }

glob SPAN: int = 14;

def last_week(course: Course) -> WeekCard | None;

def day_bars(course: Course, offset: int, now: float) -> list[DayBar];

def:prot progress_board(course_id: str, offset: int) -> ProgressBoard;

def standings(course: Course, now: float) -> list[Standing];

def:prot write_week(course_id: str) -> WeekReply;
