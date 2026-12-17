impl Shell(children: any) -> JsxElement {
    has name: str = "";

    async can with entry {
        if not await signed_in() {
            navigate("/signin");
            return;
        }
        try {
            p: Profile = await profile();
            name = p.name;
        } except RemoteError {
            navigate("/signin");
        }
    }

    async def leave {
        await sign_out();
        navigate("/signin");
    }

    return <div class="shell">
        <header class="bar">
            <Link to="/">Tripsplit</Link>
            <span class="who">{name}</span>
            <button type="button" class="ghost" onClick={leave}>Sign out</button>
        </header>
        <main class="page">{children}</main>
    </div>;
}
