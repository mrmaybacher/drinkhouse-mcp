<!-- mcp-name: io.github.mrmaybacher/drinkhouse-bg -->
# Drinkhouse.bg MCP server

**Drinkhouse.bg** is Bulgaria's curated online whisky, spirits and wine store (1,500+ original bottles, spirits with the Bulgarian excise stamp, prices in EUR, transparent 30-day price history, free nationwide delivery over €80 via Speedy and Pigeon Express to an address, courier office or parcel locker, card or cash on delivery, 18+ only, Bulgaria only).

This repository describes the shop's **public, hosted MCP server**. There is nothing to install or run: point your MCP client at the URL below. No API key, no account.

| | |
|---|---|
| Endpoint | `https://drinkhouse.bg/mcp` |
| Transport | Streamable HTTP (protocol versions 2025-06-18, 2025-03-26, 2024-11-05) |
| Auth | none |
| Discovery | [`/.well-known/mcp.json`](https://drinkhouse.bg/.well-known/mcp.json) |
| For LLMs | [`/llms.txt`](https://drinkhouse.bg/llms.txt) · [`/llms-full.txt`](https://drinkhouse.bg/llms-full.txt) |
| Markdown pages | product, category, comparison and buying-guide pages answer `Accept: text/markdown` |

> Online ordering opens on **1 February 2027**. Until then the tools answer with `store_mode: "preview"` and `ordering_live: false`; search, details and delivery estimates already work with live data.

## Connect

**Claude Code**

```bash
claude mcp add --transport http drinkhouse https://drinkhouse.bg/mcp
```

**Claude Desktop / claude.ai:** Settings → Connectors → Add custom connector → URL `https://drinkhouse.bg/mcp`.

**Cursor** (`~/.cursor/mcp.json` or `.cursor/mcp.json`)

```json
{ "mcpServers": { "drinkhouse": { "url": "https://drinkhouse.bg/mcp" } } }
```

**VS Code / GitHub Copilot** (`.vscode/mcp.json`)

```json
{ "servers": { "drinkhouse": { "type": "http", "url": "https://drinkhouse.bg/mcp" } } }
```

**ChatGPT** (developer mode, custom connector): server URL `https://drinkhouse.bg/mcp`, authentication "No authentication".

**Any client, by hand**

```bash
curl -s https://drinkhouse.bg/mcp -H 'content-type: application/json' -H 'accept: application/json, text/event-stream' \
  -d '{"jsonrpc":"2.0","id":1,"method":"tools/call","params":{"name":"search_drinks","arguments":{"query":"glenfiddich 12","limit":3}}}'
```

Ready-made files are in [`examples/`](examples/). `scripts/verify_mcp.sh` is a read-only smoke test of the live server.

## Tools

| Tool | Read-only | What it does | Try asking |
|---|---|---|---|
| `search_drinks` | yes | Searches the catalogue (whisky, wine, champagne, sparkling wine, vodka, tequila, rakia, rum, gin, ouzo) in Bulgarian or Latin letters. Filters: category, brand, price range. Returns product cards with live EUR price, €/100 ml, stock, 0–5 taste profile, gift box and the product URL. | "Опушено уиски до 50 евро" · "Bulgarian Mavrud under €20" |
| `get_drink_details` | yes | One product by id, slug or URL: live price, the lowest price of the last 30 days when reduced (EU Omnibus), stock, taste profile, tasting notes, how to serve, related comparisons. | "Tell me more about Lagavulin 16" |
| `estimate_delivery` | yes | Delivery options and prices in Bulgaria (Speedy, Pigeon Express; address, office, parcel locker), the free-delivery threshold, the cash-on-delivery fee and dispatch timing. | "Колко струва доставка до Пловдив за 3 бутилки?" |
| `create_checkout_link` | no (creates a draft) | Prepares a cart and returns a link `https://drinkhouse.bg/c/<code>` valid for 7 days. Reserves nothing, takes no payment, confirms no age. Prices are re-checked when the link is opened. | "Put these two bottles in a cart for me" |

## Age and safety rules

- Sales are to adults (18+) in Bulgaria only. Every answer carries `age_restriction: "18+ Bulgaria only"` and `requires_human_age_confirmation: true`.
- An assistant never confirms age and never pays. The person opens the checkout link in their own browser, confirms twice that they are 18+ (on entering the site and at checkout) and pays there.
- Prices are in EUR with VAT and excise included. Any reduced price shows the lowest price of the previous 30 days, as EU Omnibus rules require.
- Parcels cannot be opened before payment.
- Please do not use the tools to encourage excessive drinking, or drinking and driving.

## Limits

Fair-use rate limits apply per IP (about 60 calls a minute, 10 checkout links a minute). Errors come back as JSON-RPC errors.

## Contact

[drinkhouse.bg](https://drinkhouse.bg) · gm@drinkhouse.bg

## License

The files in this repository are under the [MIT License](LICENSE). The hosted server, the catalogue and the shop's content are not covered by it.
