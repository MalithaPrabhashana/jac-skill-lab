import time;
import from stdjac { RemoteRejected, ByError }

glob SPAN: int = 28;

def study_days(offset: int) -> list[int];

def day_views(done: list[Quiz], today: int, offset: int) -> list[DayView];

def:prot progress_of(course: str, offset: int) -> ProgressView;

def:prot write_summary(course: str, offset: int) -> SummaryView;
