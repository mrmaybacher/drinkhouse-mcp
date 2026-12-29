#!/usr/bin/env bash
# Read-only smoke test of the public Drinkhouse.bg MCP server. Creates nothing (no checkout link).
# Usage: scripts/verify_mcp.sh [base-url]   (default https://drinkhouse.bg)
set -euo pipefail
BASE="${1:-https://drinkhouse.bg}"
H=(-H 'content-type: application/json' -H 'accept: application/json, text/event-stream')
rpc() { curl -fsS -m 20 -X POST "$BASE/mcp" "${H[@]}" -d "$1"; }
code=$(curl -s -o /dev/null -w '%{http_code}' -m 20 "$BASE/.well-known/mcp.json"); [ "$code" = 200 ] || { echo "FAIL discovery $code"; exit 1; }; echo "ok  /.well-known/mcp.json 200"
rpc '{"jsonrpc":"2.0","id":1,"method":"initialize","params":{"protocolVersion":"2025-06-18","capabilities":{},"clientInfo":{"name":"verify","version":"1"}}}' | grep -q '"serverInfo"' && echo "ok  initialize"
n=$(rpc '{"jsonrpc":"2.0","id":2,"method":"tools/list","params":{}}' | grep -o '"name":"\(search_drinks\|get_drink_details\|estimate_delivery\|create_checkout_link\)"' | sort -u | wc -l)
[ "$n" -eq 4 ] || { echo "FAIL tools/list: $n of 4 tools"; exit 1; }; echo "ok  tools/list: 4 tools"
out=$(rpc '{"jsonrpc":"2.0","id":3,"method":"tools/call","params":{"name":"search_drinks","arguments":{"query":"jameson","limit":2}}}')
echo "$out" | grep -q 'price_eur' && echo "$out" | grep -q 'age_restriction' || { echo "FAIL search_drinks"; exit 1; }; echo "ok  search_drinks: EUR prices + age_restriction"
echo "all checks passed for $BASE"
