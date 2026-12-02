# Inserts a part file (site-tools\parts) into a page, just before a unique piece of existing HTML.
#   -Page    e.g. work.html     -Part  e.g. work-details.html     -Before  exact HTML to insert in front of
# Skips if the part's first id="..." is already on the page. Same {CHECK}/{ARROW}/{ARROWG} placeholders as set-page.ps1.
param([Parameter(Mandatory)][string]$Page, [Parameter(Mandatory)][string]$Part, [Parameter(Mandatory)][string]$Before)
$ErrorActionPreference = 'Stop'
$file = Join-Path (Join-Path $PSScriptRoot '..\KP-website-files') $Page
$t = [IO.File]::ReadAllText($file)
$p = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "parts\$Part")).Trim()
$id = [regex]::Match($p, 'id="([^"]+)"').Groups[1].Value
if ($id -and $t.Contains("id=`"$id`"")) { "skip $Page ($id already there)"; return }
$p = $p.Replace('{CHECK}', '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" class="mt-0.5 h-4 w-4 shrink-0 text-accent" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5" stroke-linecap="round" stroke-linejoin="round"></path></svg>')
$p = $p.Replace('{ARROWG}', '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="h-4 w-4 transition-transform group-hover:translate-x-1" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6" stroke-linecap="round" stroke-linejoin="round"></path></svg>')
$p = $p.Replace('{ARROW}', '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="h-4 w-4" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6" stroke-linecap="round" stroke-linejoin="round"></path></svg>')
$i = $t.IndexOf($Before)
if ($i -lt 0) { throw "Anchor not found in $Page" }
if ($t.IndexOf($Before, $i + 1) -ge 0) { throw "Anchor is not unique in $Page" }
$t = $t.Substring(0, $i) + $p + $t.Substring($i)
[IO.File]::WriteAllText($file, $t, (New-Object System.Text.UTF8Encoding($false)))
"inserted $Part into $Page"
