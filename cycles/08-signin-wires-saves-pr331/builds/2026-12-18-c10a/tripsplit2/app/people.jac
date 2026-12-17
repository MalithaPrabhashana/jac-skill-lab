"""The people who use Tripsplit: each account's profile, kept under the account's own root."""

import from stdjac { RemoteRejected, caller }

node Person {
    has user: str,
        name: str,
        email: str = "";
}

def person_of(who: str) -> Person;

def me -> Person;

def profile_of(p: Person) -> Profile;

def:prot save_profile(name: str, email: str) -> Profile;

def:prot profile -> Profile;
