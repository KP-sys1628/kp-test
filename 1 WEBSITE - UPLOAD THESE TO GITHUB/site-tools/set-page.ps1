# Updates one page in KP-website-files.
#   -Page         file name, e.g. pricing.html
#   -Main         (optional) a file in site-tools\parts whose HTML replaces everything inside <main>
#   -Title        (optional) new <title>; also used for the social-share title
#   -Description  (optional) new meta description; also used for the social-share description
# Placeholders in part files: {CHECK} tick icon, {ARROW} arrow icon, {ARROWG} arrow that nudges on hover.
param([Parameter(Mandatory)][string]$Page, [string]$Main, [string]$Title, [string]$Description)
$ErrorActionPreference = 'Stop'
$site = Join-Path $PSScriptRoot '..\KP-website-files'
$file = Join-Path $site $Page
$enc  = New-Object System.Text.UTF8Encoding($false)
$t = [IO.File]::ReadAllText($file)
function Esc([string]$s) { $s.Replace('&', '&amp;').Replace('"', '&quot;').Replace('<', '&lt;') }

if ($Main) {
  $part = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "parts\$Main"))
  $part = $part.Replace('{CHECK}', '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2.4" class="mt-0.5 h-4 w-4 shrink-0 text-accent" aria-hidden="true"><path d="m5 12.5 4.5 4.5L19 7.5" stroke-linecap="round" stroke-linejoin="round"></path></svg>')
  $part = $part.Replace('{ARROWG}', '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="h-4 w-4 transition-transform group-hover:translate-x-1" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6" stroke-linecap="round" stroke-linejoin="round"></path></svg>')
  $part = $part.Replace('{ARROW}', '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="h-4 w-4" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6" stroke-linecap="round" stroke-linejoin="round"></path></svg>')
  $open = '<main id="main" class="min-h-[70vh] pt-16 md:pt-20">'
  $s = $t.IndexOf($open); $e = $t.IndexOf('</main>')
  if ($s -lt 0 -or $e -lt 0) { throw "No <main> found in $Page" }
  $t = $t.Substring(0, $s + $open.Length) + $part.Trim() + $t.Substring($e)
}
if ($Title) {
  $v = Esc $Title
  $t = [regex]::Replace($t, '<title>[^<]*</title>', "<title>$v</title>")
  $t = [regex]::Replace($t, '(<meta property="og:title" content=")[^"]*', "`${1}$v")
  $t = [regex]::Replace($t, '(<meta name="twitter:title" content=")[^"]*', "`${1}$v")
}
if ($Description) {
  $v = Esc $Description
  $t = [regex]::Replace($t, '(<meta name="description" content=")[^"]*', "`${1}$v")
  $t = [regex]::Replace($t, '(<meta property="og:description" content=")[^"]*', "`${1}$v")
  $t = [regex]::Replace($t, '(<meta name="twitter:description" content=")[^"]*', "`${1}$v")
}
[IO.File]::WriteAllText($file, $t, $enc)
"updated $Page"
