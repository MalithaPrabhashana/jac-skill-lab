import from stdjac { decode, encode }

obj Animal {
    has name: str;
}

obj Dog(Animal) {
    has barks: bool = True;
}

obj Kennel {
    has pet: Animal;
}

with entry {
    sent = encode(Kennel(pet=Dog(name="rex")));
    back = decode[Kennel](sent);
    print(sent);
    print(type(back.pet).__name__, back);
    print(encode(Kennel(pet=Animal(name="cat"))));
}
