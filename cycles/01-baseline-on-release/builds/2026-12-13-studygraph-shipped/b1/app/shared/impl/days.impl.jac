impl day_number(at: float, offset: int) -> int {
    return int((at - offset * 60) // 86400);
}

impl streak(days: list[int], today: int) -> int {
    studied = set(days);
    at = today if today in studied else today - 1;
    run = 0;
    while at in studied {
        run += 1;
        at -= 1;
    }
    return run;
}
