import from stdjac { env_name, plan, remote_url }

with entry {
    print(env_name("my-site", "LISTEN"));
    print(repr(plan().app), plan().spaces);
}
