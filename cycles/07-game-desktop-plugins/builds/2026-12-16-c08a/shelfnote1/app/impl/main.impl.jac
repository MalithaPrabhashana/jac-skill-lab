impl listened(at: str) {
    heard_at = at;
    listening.set();
}

impl serves {
    serve(os.environ.get("SHELFNOTE_LISTEN", "127.0.0.1:0"), listened);
}
