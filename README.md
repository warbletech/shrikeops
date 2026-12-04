# Thornward

<p align="center">
  <img src="brand/thornward-icon.svg" alt="Thornward logo: a thorned stem on a shield" width="120" />
</p>

> A thorn-hedge ward for your cluster: catch misconfigurations before they reach production.

**Thornward** is a self-hostable, open-source Kubernetes manifest & Helm chart analyser built by [Warble Cloud](https://warblecloud.com) / the [Warble Army](https://github.com/warbletech/warble-army) flock. Like a thorn hedge set around a garden, Thornward stands between your manifests and your cluster: it catches misconfigurations and vulnerabilities and pins them to a scored report before they reach production.

> **Formerly ShrikeOps.** The project was renamed to Thornward on 4 December 2026 to avoid a conflict with an existing company called Shrike Ops. The repository moved from `warbletech/shrikeops` to `warbletech/thornward` (GitHub redirects the old URLs). The binary, Go module, container image, Homebrew formula, Rego package and environment variable changed; see [Renamed from ShrikeOps](#renamed-from-shrikeops).

Community home: **[warbleoss.org](https://warbleoss.org)** · Pairs with **[Fenward](https://github.com/warbletech/fenward)** (read-first Kubernetes MCP server, formerly Heron Ops) and **Starling Lite**.

[![Release](https://img.shields.io/github/v/release/warbletech/thornward)](https://github.com/warbletech/thornward/releases)
[![Go Report Card](https://goreportcard.com/badge/github.com/warbletech/thornward)](https://goreportcard.com/report/github.com/warbletech/thornward)
[![License](https://img.shields.io/badge/license-Apache--2.0-blue)](LICENSE)

Part of **Warble OSS** ([warbleoss.org](https://warbleoss.org)) and the Warble Cloud product family · [warblecloud.com](https://warblecloud.com)

---

## What it scans

| Tool | Checks | License |
|---|---|---|
| **YAML Lint** | Syntax, indentation, structure | built-in |
| **Fairwinds Pluto** | Deprecated & removed K8s APIs | Apache-2.0 |
| **Fairwinds Polaris** | 30+ security best practices | Apache-2.0 |
| **kube-score** | Reliability & security scoring | MIT |
| **OPA Rego Policies** | Custom org security policies | Apache-2.0 |
| **OSV.dev VulnDB** | CVEs for container dependencies | Apache-2.0 |

---

## Thornward Score

```
Overall Score = Security (40%) + API Stability (20%) + Reliability (25%) + Lint (15%)
```

Grades: **A** ≥90 · **B** ≥75 · **C** ≥60 · **D** ≥45 · **F** <45

| Category | Source | Severity mapping |
|---|---|---|
| Security | Polaris checks in the `Security` category | `danger` → high, `warning` → low |
| API Stability | Pluto | removed API → high, deprecated API → medium |
| Reliability | kube-score | `CRITICAL` → medium, `WARNING` → low; **skipped checks are ignored** |
| Lint | built-in YAML parser | parse error → high |

Penalty per finding: critical 25 · high 15 · medium 7 · low 3 · info 0 (each category is clamped to 0–100).

### Incomplete scans

Thornward never scores a check that did not run. If `pluto`, `polaris` or `kube-score` is missing from `PATH`
(or fails / returns unparseable output):

- the category it feeds is **not scored** (`n/a` in the CLI, `0` in JSON) and the overall score is re-weighted over the checks that did run;
- `score.complete` is `false`, `score.grade` is `"N/A"` and `score.skipped_checks` lists each tool, the reason and how to install it;
- the CLI prints a warning to stderr and **exits 3**, so a CI gate cannot silently pass. Use `--allow-incomplete` to exit 0 anyway (the report is still marked incomplete).

```json
"score": {
  "security": 0, "api_stability": 100, "reliability": 51, "lint_clean": 100,
  "overall": 79.6, "grade": "N/A", "complete": false,
  "skipped_checks": [{"tool": "polaris", "category": "security_policy", "reason": "not found on PATH", "install": "https://github.com/FairwindsOps/polaris/releases ..."}]
}
```

---

## Project Structure

```
thornward/
├── scanner/        # Go — scan engine (Pluto, Polaris, kube-score, YAML lint)
│   ├── cmd/        # main entrypoint + HTTP server (Gin)
│   └── internal/
│       ├── engine/ # scan orchestration + HTTP handler
│       ├── vulndb/ # OSV.dev client
│       └── report/ # shared types
├── api/            # (future) auth gateway, result storage, webhooks
├── frontend/       # Next.js dashboard + scan UI
├── policies/       # OPA Rego policy bundles
└── .github/        # CI workflows
```

---

## Requirements

The `thornward` binary orchestrates three external scanners. **All three must be on `PATH`** for a complete (graded) scan:

| Tool | Tested version | Install |
|---|---|---|
| [pluto](https://github.com/FairwindsOps/pluto) | 5.24.4 | `brew install FairwindsOps/tap/pluto` or [releases](https://github.com/FairwindsOps/pluto/releases) |
| [polaris](https://github.com/FairwindsOps/polaris) | 10.2.5 | `brew install FairwindsOps/tap/polaris` or [releases](https://github.com/FairwindsOps/polaris/releases) |
| [kube-score](https://github.com/zegl/kube-score) | 1.20.0 | `brew install kube-score` or [releases](https://github.com/zegl/kube-score/releases) |

Linux (amd64; use `arm64` on ARM):

```bash
curl -fsSL https://github.com/FairwindsOps/pluto/releases/download/v5.24.4/pluto_5.24.4_linux_amd64.tar.gz | sudo tar -xz -C /usr/local/bin pluto
curl -fsSL https://github.com/FairwindsOps/polaris/releases/download/v10.2.5/polaris_10.2.5_linux_amd64.tar.gz | sudo tar -xz -C /usr/local/bin polaris
curl -fsSL https://github.com/zegl/kube-score/releases/download/v1.20.0/kube-score_1.20.0_linux_amd64.tar.gz | sudo tar -xz -C /usr/local/bin kube-score
```

The Docker image (`ghcr.io/warbletech/thornward`) already contains all three, plus the `thornward` CLI.
Without them, scans are reported as **incomplete** (see [Incomplete scans](#incomplete-scans)).

## Installation

### macOS & Linux (Homebrew)

```bash
# Add WarbleTech tap
brew tap warble-tech/tap

# Install Thornward
brew install thornward

# Upgrade to latest version
brew upgrade thornward
```

### GitHub Releases (All Platforms)

Download pre-built binaries from [GitHub Releases](https://github.com/warbletech/thornward/releases):

| Platform | Binary |
|----------|--------|
| macOS (Intel) | `thornward-darwin-amd64` |
| macOS (Apple Silicon) | `thornward-darwin-arm64` |
| Linux (x86_64) | `thornward-linux-amd64` |
| Linux (ARM64) | `thornward-linux-arm64` |
| Windows (x86_64) | `thornward-windows-amd64.exe` |

```bash
# Example: macOS Intel
curl -L https://github.com/warbletech/thornward/releases/latest/download/thornward-darwin-amd64 -o thornward
chmod +x thornward
sudo mv thornward /usr/local/bin/
```

### Docker / GitHub Container Registry

```bash
docker pull ghcr.io/warbletech/thornward:latest
```

---

## Quick Start

### CLI Usage

```bash
# Scan a Kubernetes manifest file (multi-document YAML is fine)
thornward scan ./manifests/deployment.yaml

# Scan a Helm chart: render it first, then scan from stdin
helm template ./charts/my-app | thornward scan -

# JSON output (stdout is pure JSON; the banner only goes to an interactive stderr)
thornward scan ./manifests/deployment.yaml --json | jq .score

# Run without the external tools (report is marked incomplete, exit 0)
thornward scan ./manifests/deployment.yaml --allow-incomplete
```

Exit codes: `0` ok · `1` usage/I/O error · `2` critical or high findings · `3` scan incomplete (missing/failed tool).

### Run the Scanner Server Locally

```bash
# Install dependencies (if not using pre-built binary)
# Install pluto, polaris and kube-score first (see Requirements)

cd scanner
go run ./cmd/main.go        # HTTP API on :8090 (POST /scan)
go test ./...             # unit tests (no external tools needed)
```

### API Server Usage

```bash
# Start server
curl -X POST http://localhost:8090/scan \
  -H "Content-Type: application/json" \
  -d '{"source": "my-app.yaml", "manifest": "<paste YAML here>"}'
```

### Docker

```bash
# HTTP scanner API on :8090
docker run -p 8090:8090 ghcr.io/warbletech/thornward:latest
# CLI
docker run -i --rm --entrypoint thornward ghcr.io/warbletech/thornward:latest scan - < deployment.yaml
```

---

## Roadmap

- [x] CLI tool: `thornward scan ./chart` ✓ Released v0.1.0
- [x] Homebrew tap installation ✓ Available via `brew tap warble-tech/tap`
- [x] GitHub Container Registry publishing ✓ `ghcr.io/warbletech/thornward`
- [ ] GitHub App — scan PRs automatically
- [ ] Helm chart upload via UI
- [ ] Git webhook integration
- [ ] Multi-cluster score history dashboard
- [ ] Slack / PagerDuty alerts on score drop
- [ ] SARIF output format for GitHub Advanced Security
- [ ] Policy-as-code marketplace

---

## Contributing

We welcome contributions! Please see [CONTRIBUTING.md](CONTRIBUTING.md) for guidelines.

## Renamed from ShrikeOps

| What | Before | After |
|---|---|---|
| Repository | `warbletech/shrikeops` | `warbletech/thornward` (old URLs redirect) |
| Demo repository | `warbletech/shrikeops-demo` | `warbletech/thornward-demo` |
| Go module | `github.com/warbletech/shrikeops/scanner` | `github.com/warbletech/thornward/scanner` |
| CLI / server binaries | `shrikeops`, `shrikeops-scanner` | `thornward`, `thornward-scanner` |
| Release assets | `shrikeops-<os>-<arch>` | `thornward-<os>-<arch>` (from the first release after the rename; v0.1.0 assets keep the old names) |
| Container image | `ghcr.io/warbletech/shrikeops` | `ghcr.io/warbletech/thornward` (published from the next tag) |
| Homebrew formula | `shrikeops` | `thornward` |
| Rego package | `shrikeops.security` | `thornward.security` (update custom policies that import it) |
| Environment variable | `SHRIKEOPS_NO_BANNER` | `THORNWARD_NO_BANNER` |
| Frontend npm package (private) | `ShrikeOps-frontend` | `thornward-frontend` |

The score formula, JSON report fields and exit codes are unchanged.

## Foundation

A CNCF Sandbox application was first submitted on 4 December 2026 under the old names Heron Ops and ShrikeOps (https://github.com/cncf/sandbox/issues/561). After the rename it was refiled as **Fenward and Thornward**: https://github.com/cncf/sandbox/issues/564. Fenward and Thornward are not CNCF projects, and nothing has been donated or accepted.

This is **not** a CNCF project. The TOC has not voted to accept it, and no Contribution Agreement has been signed. Do not describe it as donated, contributed, or hosted by the CNCF.

## License

Apache-2.0 © Warblecloud, LLC

## Imported: `shrikeops-demo` (now `thornward-demo`)

The history of the public repo [`warbletech/thornward-demo`](https://github.com/warbletech/thornward-demo) (formerly `shrikeops-demo`) is imported under [`imports/shrikeops-demo/`](imports/shrikeops-demo/) via `git subtree add` (history preserved, no squash). The directory name and the imported files keep the pre-rename ShrikeOps wording as a historical snapshot; the maintained demo is `thornward-demo`. It is the public demo (k8s, demo scripts, docs, reports) of this Helm safety gate. Extra source branches were not imported: `docs/local-binary-scan`, `docs/warbletech-remaining`, `docs/warbletech-rename`, `feat/evaluator-broken-workloads`, `feat/evaluator-broken-workloads-more`. This PR does not archive the source.
