# aidom.dat

Public geosite sidecar for routing AI / productivity domains in [Xray](https://github.com/XTLS/Xray-core) / compatible panels.

Built from [v2fly/domain-list-community](https://github.com/v2fly/domain-list-community) (`category-ai-!cn` and related lists) plus curated parent-domain extras in [`extras.txt`](extras.txt).

## Download (latest release)

```text
https://github.com/sadus174/aidom-dat/releases/latest/download/aidom.dat
```

SHA256 sidecar:

```text
https://github.com/sadus174/aidom-dat/releases/latest/download/aidom.dat.sha256
```

## Tags inside the file

| Tag | Purpose |
|-----|---------|
| `ai` | Combined list (recommended) |
| `openai`, `anthropic`, `cursor`, `xai`, `perplexity`, … | Vendor subsets |
| `category-ai-chat` | Expanded DLC `category-ai-!cn` |
| `meta-ai`, `github-copilot`, `jetbrains-ai`, `google-deepmind` | Focused subsets |

## Xray usage

Place `aidom.dat` in the Xray asset directory, then:

```json
{
  "type": "field",
  "domain": ["ext:aidom.dat:ai"],
  "outboundTag": "proxy"
}
```

## Build

Requires `git`, `go`, `python3`.

```bash
./build.sh
# writes dist/aidom.dat
```

## License

- Build tooling and `extras.txt`: MIT
- Upstream domain lists: see [v2fly/domain-list-community](https://github.com/v2fly/domain-list-community) (MIT)
