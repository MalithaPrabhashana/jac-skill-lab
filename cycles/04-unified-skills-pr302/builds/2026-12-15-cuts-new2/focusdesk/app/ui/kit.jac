"""What every view of the page shares: clock and duration text, local day boundaries and the chime."""

glob audio: any = None;

def now_seconds -> float;

def clock_text(seconds: float) -> str;

def span_text(seconds: int) -> str;

def day_starts -> list[float];

def today_start -> float;

def time_of(ts: float) -> str;

def weekday_of(ts: float) -> str;

def unlock_audio;

def chime(kind: str);
