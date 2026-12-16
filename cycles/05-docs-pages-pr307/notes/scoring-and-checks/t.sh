python3 -I - apps/receiptbox/REQUEST.md 0.6.11 /X/app <<'PY'
import re,sys
t=open(sys.argv[1]).read()
row=[c.strip() for c in re.search(r'\n\|---\|---\|\n\|(.*)\|\n',t).group(1).split(' | ')]
body=re.search(r'## Text\n\n```\n(.*)```',t,re.S).group(1)
setup=row[1].replace('<version>',sys.argv[2]).replace('<folder>',sys.argv[3])
print(body.replace('{FIRST_LINE}',row[0]).replace('{SETUP_LINE}',setup).strip())
PY
