impl layout -> JsxLayout {
    has who: str = "";
    has ready: bool = False;
    has error: str = "";

    async def enter {
        error = "";
        try {
            if await sign_in() {
                who = await me();
            }
        } except RemoteError as e {
            error = e.detail;
        }
    }

    async can with entry {
        try {
            if await signed_in() {
                who = await me();
            }
        } except RemoteError as e {
            error = e.detail;
        }
        ready = True;
        if who == "" {
            await enter();
        }
    }

    async def leave {
        await sign_out();
        who = "";
    }

    return <div>
        <header>
            <Link to="/">Tripsplit</Link>
            {<span>{who}</span> if who != "" else None}
            {<button onClick={leave}>Sign out</button> if who != "" else None}
        </header>
        {<p role="alert">{error}</p> if error != "" else None}
        {<p>Loading...</p> if not ready else None}
        {<Outlet /> if who != "" else None}
        {<div><p>You are not signed in.</p><button onClick={enter}>Sign in</button></div>
            if ready and who == ""
            else None}
    </div>;
}
