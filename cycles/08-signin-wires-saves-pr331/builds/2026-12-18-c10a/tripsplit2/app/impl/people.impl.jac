impl person_of(who: str) -> Person {
    found = [root --> [?:Person, user == who]];
    if found {
        return found[0];
    }
    return root ++> Person(user=who, name=who);
}

impl me -> Person {
    who = caller();
    if who == "" {
        raise RemoteRejected(detail="This needs a signed-in person.");
    }
    return person_of(who);
}

impl profile_of(p: Person) -> Profile {
    return Profile(user=p.user, name=p.name, email=p.email);
}

impl save_profile(name: str, email: str) -> Profile {
    p = me();
    clean = name.strip();
    if clean == "" {
        raise RemoteRejected(detail="Give your name.");
    }
    if len(clean) > 40 {
        raise RemoteRejected(detail="A name is at most 40 characters.");
    }
    p.name = clean;
    p.email = email.strip().lower();
    return profile_of(p);
}

impl profile -> Profile {
    return profile_of(me());
}
