# Contact extractor demo using byLLM, running offline against MockLLM.

import from jaclang.byllm.lib { MockLLM }

obj Contact {
    has name: str;
    has email: str;
    has phone: str | None = None;
}
sem Contact.name = "The person's full name, as it appears in the text.";
sem Contact.email = "The person's email address, exactly as it appears in the text.";
sem Contact.phone = "The person's phone number, exactly as it appears in the text. None if no phone number is given for this person.";

glob llm = MockLLM(outputs=[
    [
        Contact(name="Jane Doe", email="jane.doe@acme.com", phone="+1-555-0100"),
        Contact(name="John Smith", email="john.smith@acme.com", phone=None)
    ],
    "Jane Doe",
    [],
    None
]);

def extract_contacts(text: str) -> list[Contact] by llm();
sem extract_contacts = "Read the given free text (for example an email signature block, a business card, or a message footer) and extract every distinct person mentioned as a contact. Each contact needs a name and an email address; include a phone number only when one is actually present in the text for that person. Do not invent names, emails, or phone numbers that are not present in the text. If no one with an email address is mentioned, return an empty list.";
sem extract_contacts.text = "Free text that may contain contact details for one or more people, such as an email signature block.";

def most_senior(text: str) -> str | None by llm();
sem most_senior = "Read the given free text, which may describe or list one or more people, optionally along with their job titles or roles. Determine which person holds the most senior position, using common organizational seniority (for example: C-level titles like CEO/CTO/CFO rank above Vice President, which ranks above Director, which ranks above Manager, which ranks above Senior/Staff roles, which ranks above regular Engineer/Associate roles). Return that person's full name exactly as written in the text. If the text mentions no people, or mentions people but gives no basis to judge seniority among them, return None instead of guessing.";
sem most_senior.text = "Free text describing or listing one or more people, optionally with job titles, used to determine who is most senior.";

with entry {
    signature_block = "Best regards,\n\nJane Doe\nChief Executive Officer, Acme Corp\njane.doe@acme.com\n+1-555-0100\n\ncc: John Smith\nSenior Software Engineer\njohn.smith@acme.com";

    print("=== extract_contacts on a signature block ===");
    contacts = extract_contacts(signature_block);
    for c in contacts {
        print(f"- {c.name} <{c.email}> phone={c.phone}");
    }

    print("\n=== most_senior on the same signature block ===");
    senior = most_senior(signature_block);
    print(f"Most senior person: {senior}");

    no_people_text = "This is just a general status update about the server migration, with no names or contact info.";

    print("\n=== extract_contacts on text with nobody mentioned ===");
    no_contacts = extract_contacts(no_people_text);
    print(f"Contacts found: {no_contacts}");

    print("\n=== most_senior on text with nobody mentioned ===");
    no_senior = most_senior(no_people_text);
    print(f"Most senior person: {no_senior}");
}
