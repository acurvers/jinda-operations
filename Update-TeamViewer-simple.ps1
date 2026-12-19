# Auteur: Codex (AI)
# Datum aanmaak: 2026-12-08
# Laatste wijziging: 2026-12-08
# Doel: Stille WinGet-upgrade van de volledige TeamViewer-client.
# AI-chatnaam: TeamViewer-update op Heesch-pc
# AI-chatlink: codex://threads/01a25512-4b69-73b2-8f0d-311463258069
# Wijzigingshistorie:
# 2026-12-08 - Korte WinGet-variant - TeamViewer-update op Heesch-pc - codex://threads/01a25512-4b69-73b2-8f0d-311463258069
# 2026-12-08 - Daglog en foutmail via Windows curl - TeamViewer-update op Heesch-pc - codex://threads/01a25512-4b69-73b2-8f0d-311463258069
# 2026-12-08 - Eigen logging en foutmail verwijderd - TeamViewer-update op Heesch-pc - codex://threads/01a25512-4b69-73b2-8f0d-311463258069
# 2026-12-08 - MSI-installaties kunnen WiX kiezen - TeamViewer-update op Heesch-pc - codex://threads/01a25512-4b69-73b2-8f0d-311463258069

param([ValidateSet('nullsoft', 'wix')][string]$InstallerType = 'nullsoft')

winget upgrade --id TeamViewer.TeamViewer --exact --source winget --installer-type $InstallerType --silent --disable-interactivity --accept-source-agreements --accept-package-agreements
exit $LASTEXITCODE
