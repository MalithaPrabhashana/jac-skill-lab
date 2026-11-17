"""One-line summary of the current request counts, built from stats.jac."""

import stats;

def summary -> str {
    return f"{stats.total()} total request(s) across {len(stats.path_counts)} path(s)";
}
