set -u
t() { timeout 60 jac browse "$@" 2>&1 | tail -3; }
body() { timeout 60 jac browse eval "document.body.innerText" 2>/dev/null | tr '\n' ' '; }
clickt() { timeout 60 jac browse eval "(() => { const el=[...document.querySelectorAll('button')].find(e=>e.textContent.trim()==='$1'); if(!el) return 'none'; el.click(); return 'clicked'; })()"; sleep 2; }
jac check . 2>&1 | grep -E "error|Error|ok \[100" | head -5
jac build 2>&1 | tail -2
jac run main.jac > serve.log 2>&1 &
for i in $(seq 1 90); do curl -s -o /dev/null localhost:8000 && break; sleep 1; done
t open http://localhost:8000/login; sleep 3
echo "1 login page, logged out: $(body)"
t fill 'input[placeholder="Username"]' alice; t fill 'input[placeholder="Password"]' pass-word-123
clickt "Sign up"; sleep 2
echo "2 after sign up at $(jac browse eval location.pathname 2>/dev/null): $(body)"
clickt Triage; sleep 2
echo "3 after triage: $(body)"
clickt "Log out"; sleep 2
echo "4 after log out at $(jac browse eval location.pathname 2>/dev/null): $(body)"
t fill 'input[placeholder="Username"]' alice; t fill 'input[placeholder="Password"]' pass-word-123
clickt "Log in"; sleep 2
echo "5 after log in: $(body)"
