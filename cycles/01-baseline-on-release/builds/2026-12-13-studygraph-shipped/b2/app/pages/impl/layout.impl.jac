impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;

    async def check {
        who = await signed_in_as();
        ready = True;
    }

    async can with entry {
        first_theme();
        await check();
    }

    if not ready {
        return <main className="center"><Spinner label="Opening StudyGraph" /></main>;
    }
    if who == "" {
        return <AuthScreen on_done={check} />;
    }
    return <Shell who={who} on_leave={lambda { who = ""; }}><Outlet /></Shell>;
}
