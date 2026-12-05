# Security

## Report a problem

Open a private security advisory: https://github.com/VortiMedia/asset-foundry/security/advisories/new

Do not put the details in a public issue. There is no promise of a response time.

## Keys stay in `.env`

The scripts read `AI_GATEWAY_API_KEY`, `UNSPLASH_ACCESS_KEY` and `PEXELS_API_KEY` from `.env` in the repository folder. Git ignores that file. Do not commit it, and do not paste a key into an issue.

`AI_GATEWAY_API_KEY` spends money. Give it a spend quota in Vercel AI Gateway, so a mistake or a leaked key has a ceiling.

## What leaves the machine

A search sends your query words to Unsplash and Pexels. A generation sends the prompt and every reference image of that manifest row to Vercel AI Gateway and its model provider. Do not put private text in a prompt or use a private image as a reference unless you would send it to them.

## The manifest is trusted input

`gen.sh` reads reference paths from `assets.tsv` and uploads those files. Read a manifest before you run one from someone else.
