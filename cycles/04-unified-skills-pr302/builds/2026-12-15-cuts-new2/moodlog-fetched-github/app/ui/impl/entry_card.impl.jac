impl EntryCard(item: EntryView, tag: str, onTag: Callable[[str], None]) -> JsxElement {
    return <article className="entry-card" style={{"--mood": mood_color(item.mood)}}>
        <header>
            <Link className="entry-day" to={f"/entry/{item.id}"}>{pretty_day(item.day)}</Link>
            <MoodBadge mood={item.mood} />
        </header>
        {<div className="tags">
            {[<TagChip key={t} tag={t} active={t == tag} onPick={onTag} /> for t in item.tags]}
        </div>
            if len(item.tags) > 0
            else None}
        {<Markdown text={item.note} className="note-preview" quiet={True} />
            if item.note.strip() != ""
            else <p className="muted">No note.</p>}
        <footer>
            <Link to={f"/entry/{item.id}"}>Open</Link>
            <Link to={f"/edit/{item.id}"}>Edit</Link>
        </footer>
    </article>;
}
