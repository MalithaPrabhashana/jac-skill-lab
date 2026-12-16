"""Small charts shared by the progress views: a stat tile and a single-series daily bar chart with hover readout."""

def short_day(day: str) -> str;

def StatTile(label: str, value: str, note: str) -> JsxElement;

def DayBars(days: list[DayStat], metric: str, title: str) -> JsxElement;
