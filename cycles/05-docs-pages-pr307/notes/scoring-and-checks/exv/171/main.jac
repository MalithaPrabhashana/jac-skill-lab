obj Cat {
    has name: str;
}

with entry {
    count = 3;
    ratio: float = count;
    label: int | str = 1;
    label = "one";
    pet: Cat | None = Cat(name="Tom");
    if pet is not None {
        print(pet.name);
    }
    print(count, ratio, label);
}
