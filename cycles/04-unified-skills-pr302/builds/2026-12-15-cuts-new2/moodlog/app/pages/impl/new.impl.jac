impl page -> JsxPage {
    return <section>
        <h1>New entry</h1>
        <EntryForm start={EntryView(id="", day="", mood=3, tags=[], note="")} />
    </section>;
}
