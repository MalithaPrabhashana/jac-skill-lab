"""The demo app's endpoints: a rate-limited ping, and a text file that is uploaded, kept, and read back.

Calls are counted by the limits plugin and files kept by the files plugin, so every instance that opens their files shares them.
"""

@limit(3, per=60.0)
def:pub ping -> str;

@accepts(most=1048576, kinds=["text/plain"])
def:pub upload(doc: File) -> File;

@accepts(most=1048576, kinds=["text/plain"])
def:pub download(doc: File) -> str;
