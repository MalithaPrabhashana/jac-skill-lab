impl use_session -> Session {
    return useContext(Shared);
}

impl clock_offset -> int {
    return -int(new(Date).getTimezoneOffset());
}
