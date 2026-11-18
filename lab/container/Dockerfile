# Student sandbox: a Linux box with the pinned jac and nothing else that teaches Jac.
# Built by lab/container/build.sh. Students get a normal shell here (mkdir, rm, grep, background
# servers) but no network, no Jac docs, and only their own work folder from the host.
FROM debian:bookworm-slim

RUN apt-get update \
 && apt-get install -y --no-install-recommends ca-certificates curl procps jq rsync less file chromium \
 && rm -rf /var/lib/apt/lists/*

# Students and graders run as the host user (so files in the shared folder keep the host owner).
# The user must exist here: the embedded Postgres refuses to start for an unnamed uid.
ARG UID=1000
ARG GID=1000
RUN (getent group "$GID" >/dev/null || groupadd -g "$GID" student) \
 && useradd -o -u "$UID" -g "$GID" -d /home/student -m student \
 && mkdir -p /opt/jsl /opt/jac && chown "$UID:$GID" /opt/jsl

ENV HOME=/home/student
# `jac browse` (headless browser over CDP) uses this Chromium; graders drive client UIs with it.
ENV JACBROWSER_CHROME=/usr/bin/chromium
COPY jac /opt/jac/jac-real
COPY jac-wrapper.sh /usr/local/bin/jac
USER student

# Pre-warm everything jac would otherwise download on first use (network is off at run time):
# the runtime, the embedded Postgres, the npm packages a web app needs, and byLLM's litellm.
# The web-app scaffold is kept as /opt/jsl/webapp-skel: jac.toml and installed packages only, its
# sample guestbook code is removed so it cannot serve as a worked example.
RUN cd /opt/jsl \
 && /opt/jac/jac-real --version \
 && /opt/jac/jac-real create webapp-skel --kind web-app \
 && cd webapp-skel \
 && printf 'import from endpoints { ListMessages }\n\ntest "warm" {\n    r = root spawn ListMessages();\n    assert len(r.reports) == 0;\n}\n' > warm_test.jac \
 && /opt/jac/jac-real test warm_test.jac \
 && rm -rf warm_test.jac AGENTS.md main.jac endpoints.jac frontend.jac frontend.impl.jac components \
 && printf 'import from jaclang.project.capabilities { ensure_global_capability }\n\nwith entry {\n    assert ensure_global_capability("llm");\n}\n' > /tmp/llm.jac \
 && /opt/jac/jac-real run /tmp/llm.jac && rm -f /tmp/llm.jac \
 && rm -rf .jac/data .jac/cache

# Remove every Jac doc, guide, example and site template from the runtime, so the arm's skills
# are the only guidance.
RUN rt=$(find $HOME/.cache/jac/rt -mindepth 1 -maxdepth 1 -type d) \
 && rm -rf $rt/site/jaclang/cli/docs $rt/site/jaclang/cli/skills $rt/site/jaclang/scale/docs \
           $rt/site/jaclang/cli/mcp/content $rt/site/awesome_template $rt/site/awetiny_template \
 && find $rt/site/jaclang -name '*.md' -delete \
 && find $rt/site/jaclang -type d -name examples -prune -exec rm -rf {} +

WORKDIR /home/student
CMD ["sleep", "infinity"]
