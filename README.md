# bayankhalighi.com

Personal portfolio site — Bayan Khalighi, SRE · SDET · AI enablement.

Live: [bayankhalighi.com](https://bayankhalighi.com)

## Structure
- `index.html` — the site (single self-contained page, no build step)
- `variants/` — design directions explored before the Signal design was chosen (kept for reference)
- `deploy/` — deployment scripts and CloudFront/S3 notes

## Design
Dark engineering-log aesthetic ("Signal"): carbon-black canvas, one emerald accent,
mono type for anything terminal-shaped. Hero pitch: *AI agents as first-class lab users.*

## Deploy
S3 website bucket behind CloudFront, served at bayankhalighi.com via Route 53.
Deploy script: `deploy/publish.sh` (syncs `index.html` + assets to S3 and invalidates the cache).
