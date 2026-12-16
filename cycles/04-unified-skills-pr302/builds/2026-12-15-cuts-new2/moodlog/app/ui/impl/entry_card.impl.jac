impl EntryCard(item: EntryView, onTag: any, onDelete: any) -> JsxElement {
    return <article className="card entry" id={"day-" + item.day}>
        <header>
            <Link to={"/entry/" + item.id} className="day">{item.day}</Link>
            <span className={"mood m" + str(item.mood)} title={mood_label(item.mood)}>{mood_face(
                    item.mood
                )} {item.mood}/5 · {mood_label(item.mood)}</span>
        </header>
        <div className="tags">
            {[
                <button
                    type="button"
                    key={t}
                    className="tag"
                    onClick={lambda { onTag(t); }}
                >#{t}</button>
                for t in item.tags
            ]}
        </div>
        {<Markdown text={item.note} /> if item.note.strip() != "" else None}
        <footer>
            <Link to={"/edit/" + item.id}>Edit</Link>
            <button
                type="button"
                className="link danger"
                onClick={lambda { onDelete(item) }}
            >Delete</button>
        </footer>
    </article>;
}
