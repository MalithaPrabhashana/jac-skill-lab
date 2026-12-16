impl page -> JsxPage {
    has ready: bool = False;
    has user: str = "";

    async can with entry {
        apply_theme(saved_theme());
        who = await signed_in_as();
        user = who;
        ready = True;
    }

    async def entered {
        who = await signed_in_as();
        user = who;
    }

    async def leave {
        await sign_out();
        user = "";
    }

    if not ready {
        return <div className="splash"><Spinner label="Loading StudyGraph" /></div>;
    }
    if user == "" {
        return <AuthScreen onDone={entered} />;
    }
    return <Shell user={user} onLogout={leave} />;
}
