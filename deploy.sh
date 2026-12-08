#!/usr/bin/env bash
# deploy.sh — build content, then deploy the-lede-site to Cloudflare Pages.
# Ports the exact commands from DEPLOY.md. Only public assets are staged —
# templates/, content/, and *.md docs never leave the repo (the cp glob
# below only ever matches root *.html, which is what we want).
set -euo pipefail
cd "$(dirname "$0")"

# Always build first so root index.html / thanks.html reflect content/copy.json.
node build.mjs

STAGE=$(mktemp -d) && cp *.html styles.css *.png *.webp _redirects robots.txt sitemap.xml llms.txt "$STAGE"/ && cp -R fonts "$STAGE"/fonts
cp -R press-kit "$STAGE"/press-kit   # /press assets + the downloadable zip (site#6)
cp -R film "$STAGE"/film             # the homepage brand film: web encodes and posters
cp -R img "$STAGE"/img               # the redesign's iPhone Duo captures
cp -R vendor "$STAGE"/vendor         # Hairline 0.5.1, vendored (MIT); loaded only by How it works
cp -R notes "$STAGE"/notes           # dated desk notes, /notes/ and one page per note
cp -R .well-known "$STAGE"/.well-known   # security.txt (RFC 9116): Contact and Expires only; renew Expires by Oct 2027
rm -f "$STAGE"/og-card-source.html   # internal source for og-card.png, never served
# Secrets come from 1Password through `op run`: .env.op lists them as
# references (no secret values, safe to commit; never staged, the cp lines
# above name every file that ships). `op run` fetches both and starts the
# deploy in one call, so one fingerprint, and it stops with an error if a
# secret cannot be read instead of deploying with an empty token.
op run --env-file=.env.op -- pnpm dlx wrangler pages deploy "$STAGE" --project-name the-lede-site --branch main --commit-dirty=true
rm -rf "$STAGE"
