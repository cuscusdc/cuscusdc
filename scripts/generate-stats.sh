#!/usr/bin/env bash
set -euo pipefail

STATS_DIR="stats"
mkdir -p "$STATS_DIR"

USER="cuscusdc"
TOKEN="${GITHUB_TOKEN:-}"

# Cor Gruvbox laranja
ORANGE="#fabd2f"
BG_DARK="#282828"
TEXT="#ebdbb2"
SUBTEXT="#a89984"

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
<svg xmlns="http://www.w3.org/2000/svg" width="480" height="140" viewBox="0 0 480 140">
  <rect width="480" height="140" fill="$BG_DARK" rx="8"/>
  <text x="20" y="40" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="16" font-weight="600" fill="$TEXT">Estatísticas</text>
  <text x="20" y="70" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="14" fill="$SUBTEXT">Repositórios públicos</text>
  <text x="20" y="95" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="24" font-weight="700" fill="$ORANGE">$total_repos</text>
  <text x="160" y="70" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="14" fill="$SUBTEXT">Estrelas</text>
  <text x="160" y="95" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="24" font-weight="700" fill="$ORANGE">$total_stars</text>
  <text x="300" y="70" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="14" fill="$SUBTEXT">Forks</text>
  <text x="300" y="95" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="24" font-weight="700" fill="$ORANGE">$total_forks</text>
</svg>
EOF

# --- Contribuições SVG (últimos 12 meses) ---
contribs_json="[]"
contribs_total=0
if [ -n "$TOKEN" ]; then
  contribs_json=$(curl -s -X POST -H "Authorization: Bearer $TOKEN" \
    -H "Content-Type: application/json" \
    -d '{"query":"query { user(login: \"'$USER'\") { contributionsCollection { contributionYears totalCommitContributions } } }"}' \
    "https://api.github.com/graphql" 2>/dev/null || echo '[]')
  contribs_total=$(echo "$contribs_json" | jq '.data.user.contributionsCollection.totalCommitContributions // 0' 2>/dev/null || echo 0)
fi

cat > "$STATS_DIR/contributions.svg" <<EOF
<svg xmlns="http://www.w3.org/2000/svg" width="480" height="140" viewBox="0 0 480 140">
  <rect width="480" height="140" fill="$BG_DARK" rx="8"/>
  <text x="20" y="40" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="16" font-weight="600" fill="$TEXT">Contribuições</text>
  <text x="20" y="75" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="14" fill="$SUBTEXT">Total de commits (ano)</text>
  <text x="20" y="100" font-family="SF Pro Text, -apple-system, system-ui, sans-serif" font-size="24" font-weight="700" fill="$ORANGE">$contribs_total</text>
</svg>
EOF

echo "Stats geradas em $STATS_DIR/"
