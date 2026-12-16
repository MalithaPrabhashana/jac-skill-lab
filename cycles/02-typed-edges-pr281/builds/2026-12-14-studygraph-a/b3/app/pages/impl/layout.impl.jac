impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;

    async can with entry {
        apply_theme(load_theme());
        who = await signed_in_as();
        ready = True;
    }

    if not ready {
        return <div className="boot"><Spinner label="Loading StudyGraph…" /></div>;
    }
    if who == "" {
        return <AuthScreen onSignedIn={lambda (name: str) { who = name; }} />;
    }
    return <div className="shell">
        <Sidebar who={who} onSignedOut={lambda { who = ""; }} />
        <main className="main"><Outlet /></main>
    </div>;
}
