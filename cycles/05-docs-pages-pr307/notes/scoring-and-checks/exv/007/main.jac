@accepts(most=393216, kinds=["image/jpeg", "image/png", "image/webp"])
def:prot set_avatar(image: File | None) -> Profile {
    mine = [root --> [?:Profile]][0];
    mine.avatar = image;
    return mine;
}
