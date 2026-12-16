def Picture(photo: Photo | None) -> JsxElement {
    has shown: File | None = photo.image if photo else None;

    async def picked(e: ChangeEvent) {
        chosen = File(e.target.files[0]);
        shown = chosen;
        await add_photo(chosen, "new");
    }

    return <label>
        if shown is not None {
            <img src={shown.url()} alt="" />
        }
        <input type="file" accept="image/png,image/jpeg" onChange={picked} />
    </label>;
}
