# Home hero: keep the eyebrow and H1 lead line for search engines / screen readers but hide them visually (sr-only).
# Everywhere: remove the standalone "We reply within 24 hours" labels.
$ErrorActionPreference = 'Stop'
$enc = New-Object System.Text.UTF8Encoding($false)
$files = @(Get-ChildItem (Join-Path $PSScriptRoot '..\KP-website-files') -Filter *.html) + @(Get-ChildItem (Join-Path $PSScriptRoot 'parts') -Filter *.html)
foreach ($f in $files) {
  $t = [IO.File]::ReadAllText($f.FullName); $o = $t
  if ($f.Name -in 'index.html', 'home-hero.html', 'home-main.generated.html') {
    $eb = '<p class="eyebrow">Brisbane {D} South East Queensland {D} Est. 2022</p></div>'.Replace('{D}', [string][char]0xB7)
    $t = $t.Replace('<div data-anim style="--y:16px">' + $eb, '<div class="sr-only">' + $eb)
    $t = $t.Replace('<span class="kp-h1-lead" data-anim style="--y:16px">Brisbane video production', '<span class="sr-only">Brisbane video production')
    $t = $t.Replace('<h1 class="h-display mt-6 text-[clamp(3.25rem,13vw,11rem)]"', '<h1 class="h-display text-[clamp(3.25rem,13vw,11rem)]"')
  }
  $t = [regex]::Replace($t, '<span class="kp-reply[^"]*">We reply within 24 hours</span>', '')
  $t = [regex]::Replace($t, '<p class="kp-pill"></p>', '')
  $t = [regex]::Replace($t, '\r?\n?<p class="kp-reply">We reply within 24 hours[^<]*</p>', '')
  $t = $t.Replace('<p class="mt-2 text-sm text-muted">We reply within 24 hours.</p>', '')
  if ($t -ne $o) { [IO.File]::WriteAllText($f.FullName, $t, $enc); "updated $($f.Name)" }
}
