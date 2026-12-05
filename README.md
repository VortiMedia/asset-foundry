<p align="center">
  <img src="docs/asset-foundry-mark.svg" alt="Asset Foundry — controlled image generation" width="900">
</p>

<p align="center"><strong>A real photo when one fits. A generated image when none does.</strong></p>

<p align="center">
  <a href="https://github.com/VortiMedia/asset-foundry/actions/workflows/ci.yml"><img alt="CI status" src="https://github.com/VortiMedia/asset-foundry/actions/workflows/ci.yml/badge.svg"></a>
  <a href="LICENSE"><img alt="License: MIT" src="https://img.shields.io/badge/license-MIT-242321"></a>
  <img alt="Shell: Bash" src="https://img.shields.io/badge/shell-Bash-242321">
</p>

Asset Foundry is a small, controlled workflow for image assets. You define assets in a tab-separated manifest. One script searches [Unsplash](https://unsplash.com) and [Pexels](https://www.pexels.com) for a free real photo and records its credit. A second script generates the assets that no photo fits, with `openai/gpt-image-2` through [Vercel AI Gateway](https://vercel.com/ai-gateway), after you approve that paid batch.

## Why Asset Foundry

A real photo usually beats a generated one, and it is free. When nothing real fits, one well-written generation call beats a round of drafts. Asset Foundry makes each requested asset explicit and repeatable.

- The manifest records the name, ratio, references, and prompt.
- A search runs before any paid call. A taken photo keeps its credit and license.
- The batch defines the paid-call boundary before generation starts.
- Generation uses one model at high quality. There is no draft route.
- Existing outputs are skipped.
- A failed generation stops the batch.
- The workflow never retries automatically.

## Quick start

Prerequisites: Bash, `curl`, `jq`, and a free [Unsplash](https://unsplash.com/developers) or [Pexels](https://www.pexels.com/api/) key. Generation also needs Node.js, `ai-cli@0.4.3` and a [Vercel AI Gateway](https://vercel.com/ai-gateway) key.

```sh
git clone https://github.com/VortiMedia/asset-foundry && cd asset-foundry
tests/run.sh
cp .env.example .env
```

`tests/run.sh` needs no key and no network. It prints `34 passed, 0 failed`. Then put your keys in `.env`. The file is ignored by git. A search needs one of the two library keys.

Search for a real photo for one row of the example manifest. A search is free.

```sh
./find.sh ceramic-vessel-study handmade ceramic vase
```

It prints one line for each candidate and saves the previews in `out/candidates/ceramic-vessel-study/`. If one fits, take it by the id in the first column:

```sh
./find.sh --take ceramic-vessel-study unsplash-aB1c2D3
```

The output is `out/ceramic-vessel-study.jpg`, with its credit and license in `out/ceramic-vessel-study.credit.tsv`.

If no photo fits, generate the asset. This is one paid call.

```sh
npm install --global ai-cli@0.4.3
./gen.sh ceramic-vessel-study
```

It prints `made ceramic-vessel-study` and writes `out/ceramic-vessel-study.png`. If a PNG or a taken JPEG already exists, it prints `skip ceramic-vessel-study` and makes no paid call. `./gen.sh --all` generates every missing manifest asset.

## Repository map

| Path | Purpose |
| --- | --- |
| [`assets.tsv`](assets.tsv) | The manifest: name, ratio, references, prompt |
| [`find.sh`](find.sh) | Free photo search and take |
| [`gen.sh`](gen.sh) | Generation |
| [`tests/run.sh`](tests/run.sh) | Offline tests with fake `curl` and `ai` |
| [`prompts/recipes.md`](prompts/recipes.md) | Search queries and prompt patterns |
| [`brand/`](brand/README.md) | Ignored folder for private reference images |
| [`docs/getting-started.md`](docs/getting-started.md) | Setup, keys and the first asset, step by step |
| [`docs/operator-guide.md`](docs/operator-guide.md) | The daily workflow, revisions and two-pass edits |
| [`docs/architecture.md`](docs/architecture.md) | Components, sequences and trust boundaries |
| [`docs/reference.md`](docs/reference.md) | Commands, sizes and exit codes |
| [`AGENTS.md`](AGENTS.md) | Rules for an agent that runs the workflow |
| [`CONTRIBUTING.md`](CONTRIBUTING.md), [`SECURITY.md`](SECURITY.md) | Contributing and security |

## Environment

| Variable | Purpose |
| --- | --- |
| `UNSPLASH_ACCESS_KEY` | Unsplash search and take |
| `PEXELS_API_KEY` | Pexels search and take |
| `AI_GATEWAY_API_KEY` | Generation through Vercel AI Gateway |

## Current limitations

- Generation uses one model, `openai/gpt-image-2` at high quality. There is no model option.
- No script retries. A failed generation stops the batch.
- The scripts do not ask before a paid call. The operator, or the agent that follows `AGENTS.md`, confirms the batch first.
- The tests and CI replace `curl` and `ai` with fakes. They make no live search and no paid call.
- `gen.sh` is written for `ai-cli@0.4.3`. Another version is not tested.
- Bash only. Windows needs WSL.

## License

[MIT](LICENSE).
