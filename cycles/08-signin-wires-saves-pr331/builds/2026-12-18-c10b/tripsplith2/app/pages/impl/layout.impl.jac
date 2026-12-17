impl layout -> JsxLayout {
    async def leave {
        await sign_out();
        window.location.reload();
    }

    return <div>
        <header class="bar"><h1>Tripsplit</h1><button onClick={leave}>Sign out</button></header>
        <Outlet />
    </div>;
}
