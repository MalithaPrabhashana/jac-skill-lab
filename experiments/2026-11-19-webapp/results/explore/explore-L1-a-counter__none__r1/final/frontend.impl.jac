"""Implementations for the counter frontend component."""

impl app.loadCount -> None {
    result = root spawn GetCount();
    count = result.reports[0].count;
}

impl app.addOne -> None {
    result = root spawn Increment();
    count = result.reports[0].count;
}

impl app.resetCount -> None {
    result = root spawn Reset();
    count = result.reports[0].count;
}
