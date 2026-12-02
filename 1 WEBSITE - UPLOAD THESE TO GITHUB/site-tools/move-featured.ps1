# Moves the "Featured work with" brand strip from "At a glance" to under the home page's "Work we've made" heading.
$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding($false)
$stripRx = '\s*<div data-anim style="--y:28px">\s*<p class="eyebrow">Featured work with</p>\s*(<ul class="kp-logos"[\s\S]*?</ul>)\s*</div>\s*<div class="mt-16" data-anim style="--y:28px">'
$anchor = 'Open any project for the brief and what we delivered.</p>'
$files = @((Join-Path $PSScriptRoot '..\KP-website-files\index.html'), (Join-Path $PSScriptRoot 'parts\home-trust.html'), (Join-Path $PSScriptRoot 'parts\home-main.generated.html'))
foreach ($f in $files) {
  $t = [IO.File]::ReadAllText($f)
  $m = [regex]::Match($t, $stripRx)
  if (-not $m.Success) { "skip $(Split-Path $f -Leaf) (strip not in At a glance)"; continue }
  $t = $t.Remove($m.Index, $m.Length).Insert($m.Index, "`n  <div data-anim style=`"--y:28px`">")
  if ($t.Contains($anchor)) {
    $t = $t.Replace($anchor, $anchor + '<div class="mt-8"><p class="eyebrow">Featured work with</p>' + $m.Groups[1].Value + '</div>')
  }
  [IO.File]::WriteAllText($f, $t, $enc); "updated $(Split-Path $f -Leaf)"
}
