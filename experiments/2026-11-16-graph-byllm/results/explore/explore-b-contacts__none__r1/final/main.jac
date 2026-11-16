"""Contact extractor built with byLLM.

Two `by llm` abilities do the actual extraction:
  - `extract_contacts` pulls every contact out of a block of free text.
  - `most_senior_person` picks out the single most senior person named in the text.

The model backing `llm` is swappable: this file wires up byLLM's `MockLLM` with
canned replies so the demo below runs with no API key and no network access, but
every `by llm()` call site below would work unchanged against a real model -
only the one line that builds `llm` would need to change, e.g.:

    glob llm = Model(model_name="gpt-4o");
"""

import from jaclang.byllm.lib { MockLLM }

obj Contact {
    has name: str;
    has email: str;
    has phone: str | None = None;
}

sem Contact = """A single person's contact details, as found in a piece of free
text such as an email signature block, a business card, or a short bio.""";
sem Contact.name = "The person's full name, as written in the text.";
sem Contact.email = "The person's email address, exactly as written in the text.";
sem Contact.phone = """The person's phone number, exactly as written in the text
(keep whatever formatting, spacing, and country code it was given with). None if
no phone number is given for this person anywhere in the text.""";

glob llm = MockLLM(
    outputs=[
        [
            {
                "name": "Jane Doe",
                "email": "jane.doe@acme.com",
                "phone": "+1 (555) 123-4567"
            },
            {"name": "Tom Lee", "email": "tom.lee@acme.com", "phone": None}
        ],
        "Jane Doe",
        None
    ]
);

"""Read a piece of free text - such as an email signature block, the footer of a
letter, or a short "contact us" paragraph - and extract every person mentioned in
it who has at least an email address or a phone number attached to their name.

Only report a person as a contact when the text actually names them alongside
contact details; do not invent a name, an email address, or a phone number that
is not present in the text. A person with no phone number given should have
`phone` set to None rather than a made-up value. If the text names nobody with
contact details, return an empty list."""
def extract_contacts(text: str) -> list[Contact] by llm();

"""Read a piece of free text that may name one or more people, each possibly
carrying a job title or role (for example in a signature block, an email thread,
or a company directory snippet), and decide who among them is the single most
senior person by typical organizational rank - for example, a Chief Executive
Officer or Founder outranks a Director, who outranks a Manager, who outranks an
Intern or Assistant; a person with no stated title is assumed to be more junior
than anyone whose title is given.

Return that one person's full name exactly as written in the text, and nothing
else. If the text does not name any person at all, return None instead of a
name."""
def most_senior_person(text: str) -> str | None by llm();

with entry {
    signature_block = (
        "Best regards,\n\n"
        "Jane Doe\n"
        "Chief Executive Officer, Acme Corp\n"
        "jane.doe@acme.com\n"
        "+1 (555) 123-4567\n\n"
        "--\n"
        "Also cc'ing our intern on this thread:\n"
        "Tom Lee\n"
        "Marketing Intern, Acme Corp\n"
        "tom.lee@acme.com\n"
    );
    no_people_text = "Please see the attached spreadsheet for the Q3 sales figures.";

    print("=== extract_contacts on a two-person signature block ===");
    contacts = extract_contacts(signature_block);
    for c in contacts {
        print(f"- {c.name} <{c.email}> phone={c.phone}");
    }

    print("\n=== most_senior_person on the same signature block ===");
    print(most_senior_person(signature_block));

    print("\n=== most_senior_person on text naming nobody ===");
    print(most_senior_person(no_people_text));
}
