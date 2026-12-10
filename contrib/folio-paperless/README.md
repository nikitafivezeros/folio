# Paperless plugin for Files

A Folio plugin that lists recent Paperless-ngx documents and searches them
through Paperless's own full-text/OCR index. The search needs the patched
Folio from this branch; the stock app ignores `view.search` and only
narrows the listed names.

Install to `~/.local/share/folio/plugins/paperless/` (the install script
does this), then create two files next to the scripts:

```sh
cd ~/.local/share/folio/plugins/paperless
printf 'http://127.0.0.1:8000\n' > url
chmod 600 url
# Username and password of a Paperless account; the token is what is kept.
curl -sS -X POST http://127.0.0.1:8000/api/token/ \
  -H 'Content-Type: application/json' \
  -d '{"username":"admin","password":"..."}' | jq -r .token > token
chmod 600 token
```

The scripts need `curl` and `jq`, and are executable. Then open Paperless
in Files, choose Documents and press `/`.
