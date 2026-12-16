impl pct(value: float) -> str {
    return str(int(round(value * 100))) + "%";
}

impl level_color(level: str) -> str {
    if level == "strong" {
        return "var(--strong)";
    }
    if level == "learning" {
        return "var(--learning)";
    }
    return "var(--weak)";
}

impl level_label(level: str) -> str {
    if level == "strong" {
        return "Strong";
    }
    if level == "learning" {
        return "Learning";
    }
    return "Weak";
}

impl level_of(mastery: float) -> str {
    if mastery >= 0.75 {
        return "strong";
    }
    if mastery >= 0.4 {
        return "learning";
    }
    return "weak";
}

impl now_seconds -> float {
    stamp: float = Date.now();
    return stamp / 1000.0;
}

impl ago(t: float) -> str {
    if t <= 0.0 {
        return "";
    }
    diff = now_seconds() - t;
    if diff < 60.0 {
        return "just now";
    }
    if diff < 3600.0 {
        return str(int(diff / 60.0)) + " min ago";
    }
    if diff < 86400.0 {
        return str(int(diff / 3600.0)) + " h ago";
    }
    if diff < 86400.0 * 30.0 {
        return str(int(diff / 86400.0)) + " d ago";
    }
    return date_text(t);
}

impl date_text(t: float) -> str {
    shown: str = new(Date, t * 1000.0).toLocaleDateString();
    return shown;
}

impl due_text(t: float) -> str {
    diff = t - now_seconds();
    if diff <= 0.0 {
        return "due now";
    }
    if diff < 3600.0 {
        return "due in " + str(max(1, int(diff / 60.0))) + " min";
    }
    if diff < 86400.0 {
        return "due in " + str(int(diff / 3600.0)) + " h";
    }
    return "due in " + str(int(round(diff / 86400.0))) + " d";
}

impl initial_theme -> str {
    saved: any = localStorage.getItem("sg-theme");
    if saved == "dark" or saved == "light" {
        return str(saved);
    }
    if window.matchMedia("(prefers-color-scheme: dark)").matches {
        return "dark";
    }
    return "light";
}

impl error_text(err: any) -> str {
    detail: any = getattr(err, "detail", None);
    if detail is not None and str(detail) != "" {
        return str(detail);
    }
    return "Something went wrong. Check your connection and try again.";
}

impl Spinner(label: str = "", center: bool = False) -> JsxElement {
    return <div className={"spinner-wrap" + (" center" if center else "")}>
        <div className="spinner" />
        <span>{label}</span>
    </div>;
}

impl ErrorBox(
    message: str, onRetry: any = None, title: str = "Something went wrong"
) -> JsxElement {
    return <div className="error-box" role="alert">
        <span>⚠️</span>
        <div className="err-msg"><strong>{title}.</strong> {message}</div>
        {<button className="btn sm" onClick={onRetry}>Retry</button>
            if onRetry is not None
            else None}
    </div>;
}

impl Empty(icon: str, title: str, text: str, children: any = None) -> JsxElement {
    return <div className="empty">
        <div className="big">{icon}</div>
        <h2>{title}</h2>
        <p>{text}</p>
        {children}
    </div>;
}

impl MasteryBar(value: float) -> JsxElement {
    return <div className="bar" title={pct(value)}>
        <span
            style={{"width": pct(max(value, 0.02)), "background": level_color(level_of(value))}}
        />
    </div>;
}

impl LevelBadge(level: str) -> JsxElement {
    return <span className={"badge " + level}>
        <span className={"dot " + level} />
        {level_label(level)}
    </span>;
}

impl inline_parts(text: str, base: str) -> list[JsxElement] {
    out: list[JsxElement] = [];
    rest = text;
    n = 0;
    while rest != "" {
        n += 1;
        k = base + "-" + str(n);
        bold = rest.find("**");
        cite = rest.find("[[");
        if bold < 0 and cite < 0 {
            out.append(<span key={k}>{rest}</span>);
            rest = "";
        } elif cite >= 0 and (bold < 0 or cite < bold) {
            close = rest.find("]]", cite + 2);
            if close < 0 {
                out.append(<span key={k}>{rest}</span>);
                rest = "";
            } else {
                if cite > 0 {
                    out.append(<span key={k + "a"}>{rest[:cite]}</span>);
                }
                out.append(<span key={k + "c"} className="cite">📄 {rest[cite + 2:close]}</span>);
                rest = rest[close + 2:];
            }
        } else {
            close = rest.find("**", bold + 2);
            if close < 0 {
                out.append(<span key={k}>{rest}</span>);
                rest = "";
            } else {
                if bold > 0 {
                    out.append(<span key={k + "a"}>{rest[:bold]}</span>);
                }
                out.append(<strong key={k + "b"}>{rest[bold + 2:close]}</strong>);
                rest = rest[close + 2:];
            }
        }
    }
    return out;
}

impl bullet_text(line: str) -> str {
    s = line.strip();
    if s.startswith("- ") or s.startswith("* ") or s.startswith("• ") {
        return s[2:];
    }
    return "";
}

impl numbered_text(line: str) -> str {
    s = line.strip();
    dot = s.find(". ");
    if dot > 0 and dot <= 3 and s[:dot].isdigit() {
        return s[dot + 2:];
    }
    return "";
}

impl rich_blocks(text: str) -> list[JsxElement] {
    blocks: list[JsxElement] = [];
    para: list[str] = [];
    items: list[str] = [];
    list_kind = "";
    n = 0;
    for raw in (text + "\n").split("\n") {
        line = raw.strip();
        b = bullet_text(line);
        o = numbered_text(line);
        if b != "" or o != "" {
            kind = "ul" if b != "" else "ol";
            if para {
                n += 1;
                blocks.append(
                    <p key={"p" + str(n)}>{inline_parts(" ".join(para), "p" + str(n))}</p>
                );
                para = [];
            }
            if items and kind != list_kind {
                n += 1;
                blocks.extend(list_block(list_kind, items, "l" + str(n)));
                items = [];
            }
            list_kind = kind;
            items.append(b if b != "" else o);
            continue;
        }
        if line == "" {
            if para {
                n += 1;
                blocks.append(
                    <p key={"p" + str(n)}>{inline_parts(" ".join(para), "p" + str(n))}</p>
                );
                para = [];
            }
            continue;
        }
        if items {
            n += 1;
            blocks.extend(list_block(list_kind, items, "l" + str(n)));
            items = [];
        }
        if line.startswith("#") {
            if para {
                n += 1;
                blocks.append(
                    <p key={"p" + str(n)}>{inline_parts(" ".join(para), "p" + str(n))}</p>
                );
                para = [];
            }
            n += 1;
            blocks.append(<p key={"h" + str(n)}><strong>{line.lstrip("#").strip()}</strong></p>);
            continue;
        }
        para.append(line);
    }
    if items {
        n += 1;
        blocks.extend(list_block(list_kind, items, "l" + str(n)));
    }
    if para {
        n += 1;
        blocks.append(<p key={"p" + str(n)}>{inline_parts(" ".join(para), "p" + str(n))}</p>);
    }
    return blocks;
}

impl list_block(kind: str, items: list[str], k: str) -> list[JsxElement] {
    rows = [<li key={k + str(i)}>{inline_parts(t, k + str(i))}</li> for (i, t) in enumerate(items)];
    if kind == "ol" {
        return [<ol key={k}>{rows}</ol>];
    }
    return [<ul key={k}>{rows}</ul>];
}

impl RichText(text: str) -> JsxElement {
    return <div className="rich">{rich_blocks(text)}</div>;
}
