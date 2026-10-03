#!/usr/bin/env bash
# Reproduces every production and competitor figure cited in the Growth wiki page.
# Usage: bash scripts/growth-probe.sh [outdir]   (needs curl and python3)
set -u
B=https://zhesen-main.vercel.app
OUT=${1:-$(mktemp -d)}
mkdir -p "$OUT"
UA='Mozilla/5.0 (Windows NT 10.0; Win64; x64) AppleWebKit/537.36 Chrome/140.0 Safari/537.36'
enc() { python3 -c 'import sys,urllib.parse;print(urllib.parse.quote(sys.argv[1]))' "$1"; }

cat > "$OUT/head.py" <<'PY'
"""Print SEO tags, h1 count, element count and internal entry links of one saved page."""
import html, re, sys
s = open(sys.argv[1], encoding='utf-8', errors='replace').read()
head = s.split('</head>')[0]
body = s.split('<body', 1)[-1]
markup = re.sub(r'<script[^>]*>.*?</script>', '', body, flags=re.S)
def first(p, src=head):
    m = re.search(p, src, re.S)
    return html.unescape(m.group(1)).strip() if m else None
print('  lang:', first(r'<html[^>]*lang="([^"]*)"', s))
print('  title:', first(r'<title>(.*?)</title>'))
print('  description:', (first(r'<meta name="description" content="([^"]*)"') or '')[:140])
print('  robots:', first(r'<meta name="robots" content="([^"]*)"'))
print('  canonical:', first(r'<link rel="canonical" href="([^"]*)"'))
og = sorted(set(re.findall(r'property="(og:[a-z_:]+)"', head)))
print('  og tags:', og)
print('  twitter:card:', first(r'name="twitter:card" content="([^"]*)"'))
print('  json-ld blocks:', s.count('application/ld+json'), '| hreflang:', head.count('hreflang'),
      '| manifest:', 'rel="manifest"' in head)
print('  h1 count:', len(re.findall(r'<h1[\s>]', s)), '| element tags in body:', len(re.findall(r'<[a-zA-Z][^>]*>', markup)))
print('  unique /dictionary/<lang>/ links:', len(set(re.findall(r'href="(/dictionary/[a-z]{2}/[^"]*)"', s))),
      '| /dictionary?q= links:', len(set(re.findall(r'href="(/dictionary\?q=[^"]*)"', s))))
PY

echo "== robots.txt"; curl -sS "$B/robots.txt"; echo
echo "== sitemap.xml"
curl -sS "$B/sitemap.xml" -o "$OUT/sitemap.xml"
echo "  urls: $(grep -c '<url>' "$OUT/sitemap.xml")  lastmod: $(grep -c '<lastmod>' "$OUT/sitemap.xml")  dictionary entries: $(grep -c '/dictionary/[a-z][a-z]/' "$OUT/sitemap.xml")"
grep -o '<loc>[^<]*</loc>' "$OUT/sitemap.xml" | sed 's/<[^>]*>//g;s/^/  /'

echo "== dictionary sitemaps listed in robots.txt"
files=0; total=0
for u in $(curl -sS "$B/robots.txt" | sed -n 's/^Sitemap: //p' | grep '/dictionary/sitemap/'); do
  n=$(curl -sS --max-time 90 "$u" | grep -o '<loc>' | wc -l); files=$((files+1)); total=$((total+n)); echo "  $u $n"
done
echo "  files: $files  urls: $total"

echo "== pages (status, bytes, compressed bytes) and head tags"
for p in / /dictionary /dictionary/en/take /dictionary/es/casa "/dictionary/zh/$(enc 学习)" "/dictionary/zh/$(enc 你好)" \
         /theory /theory/en/toeic /theory/en/vocabulary/A1 "/dictionary?q=take&lang=en" /dictionary/en/zymurgy \
         /dictionary/en/zzqxnotaword /practice /manifest.webmanifest /register; do
  f="$OUT/p$(echo "$p" | tr -c 'A-Za-z0-9' '_').html"
  r=$(curl -sS -o "$f" -w '%{http_code} %{size_download}B' "$B$p")
  c=$(curl -sS -o /dev/null -H 'Accept-Encoding: br, gzip' -w '%{size_download}B' "$B$p")
  echo "$p -> $r (compressed $c)"
  case "$r" in 200*) python3 "$OUT/head.py" "$f";; esac
done

echo "== Chinese word pages, 10 common words"
for w in 我 学 中国 吃 水 学习 你好 爱 好 人; do
  curl -sS -o /dev/null -w "  %{http_code} zh/$w\n" "$B/dictionary/zh/$(enc "$w")"
done

echo "== /dictionary repeated 5 times"
for i in 1 2 3 4 5; do curl -sS -o /dev/null -w '  %{http_code} %{time_total}s\n' "$B/dictionary"; done

echo "== Google autocomplete (hl=vi, gl=vn)"
for q in "take nghĩa" "casa tiếng" "学习" "cảm ơn tiếng" "từ vựng toeic" "tra từ" "từ điển anh việt"; do
  curl -sS -A "$UA" "https://suggestqueries.google.com/complete/search?client=firefox&hl=vi&gl=vn&q=$(enc "$q")" \
    | python3 -c 'import json,sys;d=json.load(sys.stdin);print("  ",d[0],"=>",d[1][:6])'
done

echo "== competitor word pages"
for spec in "Glosbe|https://vi.glosbe.com/en/vi/take" "ZIM|https://dictionary.zim.vn/anh-viet/take" \
            "VDict|https://vdict.com/take,1,0,0.html" "Laban new|https://dict.zlb.zapps.me/find?type=1&query=take" \
            "Hanzii|https://hanzii.net/search/word/$(enc 学习)"; do
  name=${spec%%|*}; url=${spec#*|}; f="$OUT/c_${name// /_}.html"
  r=$(curl -sSL --compressed -A "$UA" --max-time 20 -o "$f" -w '%{http_code} %{url_effective}' "$url")
  echo "$name -> $r"; python3 "$OUT/head.py" "$f" | grep -E 'title|canonical|json-ld'
  echo "  schema types: $(grep -o '"@type": *"[A-Za-z]*"' "$f" | sed 's/.*"\([A-Za-z]*\)"$/\1/' | sort -u | tr '\n' ' ')"
done
echo "Laban old domain:"; curl -sS -o /dev/null -w '  %{http_code} -> %{redirect_url}\n' "https://dict.laban.vn/find?type=1&query=take"

echo "== App Store Vietnam (iTunes Search API)"
for id in 1484058499 591049834 570060128 1468400944 546473125; do
  curl -sS "https://itunes.apple.com/lookup?id=$id&country=vn" | python3 -c 'import json,sys
r=json.load(sys.stdin)["results"][0];print("  ",r["trackId"],r["trackName"][:40],"| ratings",r.get("userRatingCount"),"| avg",round(r.get("averageUserRating",0),2))'
done

echo "== Public Suffix List entry for vercel.app"
curl -sS https://publicsuffix.org/list/public_suffix_list.dat | grep -n '^vercel.app$'
echo "outputs in $OUT"
