impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;
    has theme: str = "";

    async def load {
        who = await signed_in_as();
        ready = True;
    }

    async def leave {
        await sign_out();
        who = "";
    }

    def flip {
        current = theme;
        if current == "" {
            current = "dark"
                if window.matchMedia("(prefers-color-scheme: dark)").matches
                else "light";
        }
        theme = "light" if current == "dark" else "dark";
    }

    async can with entry {
        saved: any = localStorage.getItem("larder-theme");
        if saved is not None and saved is not JsNull {
            theme = str(saved);
        }
        await load();
    }

    can with [theme] entry {
        if theme != "" {
            document.documentElement.setAttribute("data-theme", theme);
            localStorage.setItem("larder-theme", theme);
        }
    }

    if not ready {
        return <div className="boot"><span className="spin" /></div>;
    }
    if who == "" {
        return <AuthCard onSignedIn={load} />;
    }
    return <div className="shell">
        <header className="bar">
            <Link to="/" className="brand"><span className="logo">◐</span> Larder</Link>
            <nav className="nav">
                <Link to="/ingredients">Ingredients</Link>
                <Link to="/recipes">Recipes</Link>
                <Link to="/import">Import</Link>
                <Link to="/week">Week</Link>
                <Link to="/shopping">Shopping</Link>
            </nav>
            <div className="who">
                <button
                    className="btn ghost small"
                    onClick={flip}
                    title="Switch light and dark"
                    aria-label="Switch light and dark"
                >◑</button>
                <span className="muted user">{who}</span>
                <button className="btn ghost small" onClick={leave}>Log out</button>
            </div>
        </header>
        <main className="main"><Outlet /></main>
    </div>;
}
