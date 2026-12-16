impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;

    async def refresh {
        who = await signed_in_as();
        ready = True;
    }

    async can with entry {
        await refresh();
    }

    async def leave {
        await sign_out();
        who = "";
    }

    if not ready {
        return <p className="loading">Loading…</p>;
    }
    if who == "" {
        return <div className="shell">
            <header className="bar"><span className="brand">Moodlog</span></header>
            <main>
                <p
                    className="lead"
                >A short daily journal: a mood from 1 to 5, a few tags and a note in Markdown.</p>
                <AuthForm onDone={refresh} />
            </main>
        </div>;
    }
    return <div className="shell">
        <header className="bar">
            <Link to="/" className="brand">Moodlog</Link>
            <nav>
                <Link to="/">Entries</Link>
                <Link to="/chart">Chart</Link>
                <Link to="/new">New entry</Link>
            </nav>
            <span className="who">{who}</span>
            <button type="button" className="link" onClick={leave}>Log out</button>
        </header>
        <main><Outlet /></main>
    </div>;
}
