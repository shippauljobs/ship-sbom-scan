<div align="center">

<img src="https://raw.githubusercontent.com/shippauljobs/.github/main/profile/assets/shippauljobs-crest.png" width="72" alt="ShipPaulJobs" />

# ShipPaulJobs — Ship Vulnerability Analyzer

**Diagnose known vulnerabilities in your ship / OT software. Drop in a [Ship Asset Scanner](https://shippauljobs.github.io/ship-asset-scanner/) report, a CycloneDX SBOM or a plain CSV, and every component is checked against the public OSV database — in the browser or on the command line. It does not reimplement scanning; it leans on the open-source tools the industry already trusts (OSV, Trivy, Syft).**

[![Live app](https://img.shields.io/badge/▶_Live_app-1a9e82?style=flat-square)](https://shippauljobs.github.io/ship-vulnerability-analyzer/web/)
[![Maritime Tools](https://img.shields.io/badge/ShipPaulJobs-Maritime%20Tools-154f7a?style=flat-square)](https://www.shippauljobs.com/p/maritime-tools.html)
[![Version](https://img.shields.io/badge/version-0.2-0a2342?style=flat-square)](https://www.shippauljobs.com/p/maritime-tools.html#mit-rel)
[![Status](https://img.shields.io/badge/status-early%20scaffold-e67e22?style=flat-square)](#status)

</div>

---

> ⚙️ **Early scaffold, published to be developed.** Both paths below run today, but they are deliberately small starting points — extend them.

## Where it fits

Supply-chain defense for UR&nbsp;E26/E27 is two steps:

1. **Identify — what do I have?** → [**Ship Asset Scanner**](https://shippauljobs.github.io/ship-asset-scanner/) lists your assets, software and network neighbours and saves a report.
2. **Analyse — what is it made of, and is it vulnerable?** → **Ship Vulnerability Analyzer** (this repo) reads that report and checks it against OSV.

Background: the blog brief [*SBOMs reach the ship*](https://www.shippauljobs.com/2026/12/sboms-reach-ship-five-security-repos.html).

## Two ways to run

### 🌐 Web page — **[▶ Live app](https://shippauljobs.github.io/ship-vulnerability-analyzer/web/)** &nbsp;·&nbsp; source [`web/index.html`](web/index.html)
A single static page (served live via GitHub Pages). **Drop in** a **Ship Asset Scanner report** (easiest — its software list is read automatically), a CycloneDX SBOM (`.json`), or a CSV (`ecosystem,name,version`); it queries the **public [OSV](https://osv.dev) API straight from the browser** and shows a results table you can **download as JSON or CSV**. Sources OSV can't cover (desktop apps, Homebrew, snap…) are listed as **Not checked**, never a false "Clear". No backend, no install.

> Your file is not uploaded to any ShipPaulJobs server; only package name + version go to `api.osv.dev` for the lookup.

### 💻 Command line — [`ship-vuln-analyzer.sh`](ship-vuln-analyzer.sh)
For deeper, local analysis. Runs whichever scanners you have installed over a target you own and gathers their output:

```bash
bash ship-vuln-analyzer.sh --target /path/to/software
```

| Tool | Role | Install |
|---|---|---|
| [`syft`](https://github.com/anchore/syft) | SBOM (CycloneDX) | `brew install syft` |
| [`trivy`](https://github.com/aquasecurity/trivy) | Vulnerabilities · misconfig · secrets | `brew install trivy` |
| [`osv-scanner`](https://github.com/google/osv-scanner) | Dependency vulnerabilities (OSV) | `brew install osv-scanner` |
| [`trufflehog`](https://github.com/trufflesecurity/trufflehog) | Verified secrets (optional) | `brew install trufflehog` |

Options: `--target DIR` (default `.`), `--out DIR` (default `~/Desktop/ship-vuln-analyzer`), `--no-open`. Output is a timestamped folder with the tools' JSON + an `index.html` index.

## What it does — and what it never does

- **Does:** take an SBOM / software list and report **known advisories** for it (web: OSV; CLI: the installed scanners).
- **Never:** reimplement scanning, scan other hosts or networks, or upload your code. *(The scanners and OSV fetch advisory data over the network — that is data coming in, not your code going out.)*

> ⚠️ Only check software you own or are authorised to assess. A match is a known advisory, not a confirmed exploit — review each in context.

## Status

`0.2` — working scaffolds. Natural next steps (this is yours to develop):

- [x] Accept **Ship Asset Scanner** output directly (map its installed-software list → ecosystems → OSV; honest **Not checked** for sources OSV can't cover)
- [x] Deploy the web page (GitHub Pages) and link it from the blog's Maritime Tools
- [x] Web page redesigned in the ShipPaulJobs blog style (plain-language, numbered sections)
- [x] Web: severity sort (worst first) + plain-language status
- [ ] Web: SPDX SBOM support, de-dup, a shareable result view
- [ ] Analyzer: rpm distro mapping (RHEL/Alma/Rocky), transitive-dependency resolution
- [ ] CLI: Windows port (`ship-vuln-analyzer.ps1`), a pass/fail **policy gate** for CI
- [ ] Package + SHA-256 release, logged on the [Tool Release Board](https://www.shippauljobs.com/p/maritime-tools.html#mit-rel)

---

<div align="center">
<sub>Part of <a href="https://github.com/shippauljobs">ShipPaulJobs · Maritime Tools</a> ·
© ShipPaulJobs · <a href="https://www.shippauljobs.com/">shippauljobs.com</a></sub>
</div>
