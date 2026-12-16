node Photo {
    has image: File,
        caption: str;
}

@accepts(most=5000000, kinds=["image/png", "image/jpeg"])
def:prot add_photo(image: File, caption: str) -> Photo {
    made = Photo(image=image, caption=caption);
    root ++> made;
    return made;
}
