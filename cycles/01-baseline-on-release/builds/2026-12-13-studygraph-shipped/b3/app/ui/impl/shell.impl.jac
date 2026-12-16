impl first_theme -> str {
    kept = __getLocalStorage("studygraph_theme");
    if kept == "light" or kept == "dark" {
        return kept;
    }
    return "dark" if window.matchMedia("(prefers-color-scheme: dark)").matches else "light";
}

impl Shell(children: any) -> JsxElement {
    has who: str = "";
    has asked: bool = False;
    has overview_now: Overview | None = None;
    has problem: str = "";
    has drawer: bool = False;
    has theme: str = first_theme();
    place: any = useLocation();
    parts: list[str] = str(place.pathname).split("/");
    current = parts[2] if len(parts) > 2 and parts[1] == "course" else "";

    can with [theme] entry {
        document.documentElement.setAttribute("data-theme", theme);
        __setLocalStorage("studygraph_theme", theme);
    }

    async can with entry {
        await load();
    }

    async def load {
        problem = "";
        try {
            me: any = await signed_in_account();
            if me is None {
                who = "";
                overview_now = None;
            } else {
                overview_now = await overview(clock_offset());
                who = me.name;
            }
            asked = True;
        } except RemoteError as e {
            problem = said(e);
        }
    }

    async def leave {
        try {
            await sign_out();
        } except RemoteError as e {
            print(e.detail);
        }
        who = "";
        overview_now = None;
        navigate("/");
    }

    if problem and overview_now is None {
        return <main className="middle"><Problem text={problem} onRetry={load} /></main>;
    }
    if not asked {
        return <main className="middle"><Busy label="Opening StudyGraph" /></main>;
    }
    if not who or overview_now is None {
        return <AuthScreen onDone={load} />;
    }
    session = Session(
        who=who,
        overview=overview_now,
        reload=load,
        theme=theme,
        flip=lambda { theme = "dark" if theme == "light" else "light"; },
        leave=leave,
    );
    return <@Shared.Provider value={session}>
        <div className="shell">
            <header className="top">
                <button
                    type="button"
                    className="quiet"
                    aria-label="Courses"
                    aria-expanded={drawer}
                    onClick={lambda { drawer = not drawer; }}
                ><Icon name={"close" if drawer else "menu"} /></button>
                <span className="brand"><Logo />StudyGraph</span>
            </header>
            <Sidebar open={drawer} current={current} onPick={lambda { drawer = False; }} />
            {<div className="scrim" onClick={lambda { drawer = False; }} /> if drawer else None}
            <main className="main">{children}</main>
        </div>
    </@Shared.Provider>;
}
