"""How the pages write times and sizes: a change today by its time, an older one by its date; sizes in B, KB, MB, GB."""

def when(changed: float) -> str;

def size_label(size: int) -> str;
