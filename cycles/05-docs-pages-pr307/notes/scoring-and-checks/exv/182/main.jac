obj Contact {
    has name: str,
        email: str = "";
}

sem Contact.email = "Empty when the text gives none.";

def read_contact(text: str) -> Contact by llm();

sem read_contact = "Find the person the text is about.";

with entry {
    print(read_contact("Mail Ann Lee at ann@example.com about the trip."));
}
