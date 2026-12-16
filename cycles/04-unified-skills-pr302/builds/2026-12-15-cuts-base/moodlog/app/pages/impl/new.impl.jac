impl page -> JsxPage {
    start = EntryView(id="", date=today_iso(), mood=0, tags=[], note="");
    return <section className="card"><h1>New entry</h1><EntryForm start={start} /></section>;
}
