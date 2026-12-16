import from stdjac { RemoteError, RemoteFailed, RemoteRejected }

with entry {
    e = RemoteRejected(
        space="api", endpoint="notes.MyNotes", detail="This needs a signed-in caller."
    );
    print(isinstance(e, RemoteError), isinstance(e, RemoteFailed));
    print(e.space, e.endpoint);
    print(e);
}
