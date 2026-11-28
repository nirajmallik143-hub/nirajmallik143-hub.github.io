#!/data/data/com.termux/files/usr/bin/bash
set -e

SITE_URL="https://nirajmallik143-hub.github.io/"
TODAY=$(date -u +%Y-%m-%d)

# 1. Generate sitemap.xml
cat << XML > sitemap.xml
<?xml version="1.0" encoding="UTF-8"?>
<urlset xmlns="http://www.sitemaps.org/schemas/sitemap/0.9">
  <url>
    <loc>${SITE_URL}</loc>
    <lastmod>${TODAY}</lastmod>
    <priority>1.0</priority>
  </url>
</urlset>
XML

# 2. Generate robots.txt
cat << TXT > robots.txt
User-agent: *
Allow: /

Sitemap: ${SITE_URL}sitemap.xml
TXT

# 3. Safely inject SEO tags into index.html if not already added
python3 - << 'PY'
path = "index.html"
with open(path, "r", encoding="utf-8") as f:
    html = f.read()

marker = "<!-- SEO_META_START -->"
seo_block = """<!-- SEO_META_START -->
<title>Niraj Mallik — Mallik Group &amp; Open-Source AI</title>
<meta name="description" content="Official portfolio and 3D archive of Niraj Mallik (Mallik Group), featuring Sikshya Global AI, Humanity Nepal 7G AI, EcoThread, and Everest Origin." />
<link rel="canonical" href="https://nirajmallik143-hub.github.io/" />
<meta property="og:type" content="website" />
<meta property="og:title" content="Niraj Mallik — Mallik Group &amp; Open-Source AI" />
<meta property="og:description" content="Official portfolio and 3D archive of Niraj Mallik (Mallik Group)." />
<meta property="og:url" content="https://nirajmallik143-hub.github.io/" />
<!-- SEO_META_END -->"""

if marker in html:
    print("SEO block already exists in index.html — skipping.")
elif "<head>" in html:
    html = html.replace("<head>", "<head>\n" + seo_block, 1)
    with open(path, "w", encoding="utf-8") as f:
        f.write(html)
    print("Added SEO block to index.html.")
else:
    print("Warning: <head> tag not found in index.html.")
PY

# 4. Stage, commit, and push
git add index.html sitemap.xml robots.txt setup_seo.sh
git commit -m "Add SEO metadata, sitemap.xml, and robots.txt"
git push origin main

echo "Done! Pushed SEO files to ${SITE_URL}"
