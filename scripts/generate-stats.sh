#!/usr/bin/env bash
set -euo pipefail

STATS_DIR="stats"
mkdir -p "$STATS_DIR"

USER="cuscusdc"
TOKEN="${GITHUB_TOKEN:-}"

# Paleta liquid glass / apple-like
ORANGE="#fabd2f"
BG_GLASS="rgba(26,26,26,0.85)"
BG="#1a1a1a"
TEXT="#ffffff"
SUBTEXT="#a89984"
BORDER="rgba(250,189,47,0.25)"

# --- GitHub Stats SVG ---
total_repos=0
total_stars=0
total_forks=0

if [ -n "$TOKEN" ]; then
  repos_json=$(curl -s -H "Authorization: Bearer $TOKEN" \
    "https://api.github.com/users/$USER/repos?per_page=100&type=public" 2>/dev/null || echo "[]")
  total_repos=$(echo "$repos_json" | jq 'length' 2>/dev/null || echo 0)
  total_stars=$(echo "$repos_json" | jq '[.[].stargazers_count] | add // 0' 2>/dev/null || echo 0)
  total_forks=$(echo "$repos_json" | jq '[.[].forks_count] | add // 0' 2>/dev/null || echo 0)
fi

cat > "$STATS_DIR/github-stats.svg" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" width="480" height="150" viewBox="0 0 480 150">
  <defs>
    <linearGradient id="glass" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#1a1a1a" stop-opacity="0.9"/>
      <stop offset="100%" stop-color="#232323" stop-opacity="0.9"/>
    </linearGradient>
  </defs>
  <rect width="480" height="150" rx="16" fill="url(#glass)" stroke="$BORDER" stroke-width="1"/>
  <text x="24" y="46" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="16" font-weight="600" fill="$TEXT">Estatísticas</text>
  <text x="24" y="78" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="13" fill="$SUBTEXT">Repositórios públicos</text>
  <text x="24" y="108" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="28" font-weight="700" fill="$ORANGE">$total_repos</text>
  <text x="176" y="78" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="13" fill="$SUBTEXT">Estrelas</text>
  <text x="176" y="108" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="28" font-weight="700" fill="$ORANGE">$total_stars</text>
  <text x="328" y="78" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="13" fill="$SUBTEXT">Forks</text>
  <text x="328" y="108" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="28" font-weight="700" fill="$ORANGE">$total_forks</text>
</svg>
EOF

# --- Contribuições SVG ---
contribs_total=0
if [ -n "$TOKEN" ]; then
  contribs_json=$(curl -s -X POST -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{"query":"query { user(login: \"'$USER'\") { contributionsCollection { totalCommitContributions } } }"}' \
    "https://api.github.com/graphql" 2>/dev/null || echo '[]')
  contribs_total=$(echo "$contribs_json" | jq '.data.user.contributionsCollection.totalCommitContributions // 0' 2>/dev/null || echo 0)
fi

cat > "$STATS_DIR/contributions.svg" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" width="480" height="150" viewBox="0 0 480 150">
  <defs>
    <linearGradient id="glass2" x1="0%" y1="0%" x2="0%" y2="100%">
      <stop offset="0%" stop-color="#1a1a1a" stop-opacity="0.9"/>
      <stop offset="100%" stop-color="#232323" stop-opacity="0.9"/>
    </linearGradient>
  </defs>
  <rect width="480" height="150" rx="16" fill="url(#glass2)" stroke="$BORDER" stroke-width="1"/>
  <text x="24" y="46" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="16" font-weight="600" fill="$TEXT">Contribuições</text>
  <text x="24" y="78" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="13" fill="$SUBTEXT">Total de commits (ano)</text>
  <text x="24" y="108" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="28" font-weight="700" fill="$ORANGE">$contribs_total</text>
</svg>
EOF

echo "Stats geradas em $STATS_DIR/"
