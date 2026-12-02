# One-off site-wide update (Nov 2026): canonical tags, GST footer, 24-hour reply, clearer CTAs.
# Safe to re-run: every replacement only applies if the old text is still there.
# "{Q}" stands for the curly apostrophe, which PowerShell would otherwise read as a quote mark.
$dir  = Join-Path $PSScriptRoot '..\KP-website-files'
$enc  = New-Object System.Text.UTF8Encoding($false)
$base = 'https://kiwoproductions.vercel.app'
$Q    = [string][char]0x2019
$arrow = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="h-4 w-4" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6" stroke-linecap="round" stroke-linejoin="round"></path></svg>'
$pairs = @(
  ,@('All prices in Australian dollars (AUD).</p></div></footer>', 'All prices in Australian dollars (AUD) and include GST.</p></div></footer>')
  ,@('We{Q}ll get back to you within one business day.', 'We reply within 24 hours with a recommendation and a clear price.')
  ,@('<a class="btn-primary btn-sm hidden md:inline-flex" href="contact.html">Get in touch</a>', '<a class="btn-primary btn-sm hidden md:inline-flex" href="contact.html#enquiry-form" data-track="cta_header">Get a quote</a>')
  ,@('<a href="contact.html" class="btn-primary w-full py-4 text-base">Get in touch</a>', '<a href="contact.html#enquiry-form" class="btn-primary w-full py-4 text-base" data-track="cta_mobile_menu">Get a quote</a>')
  ,@(('<a class="btn-primary px-8 py-4 text-base" href="contact.html">Get in touch ' + $arrow + '</a><a href="mailto:'), ('<a class="btn-primary px-8 py-4 text-base" href="contact.html#enquiry-form" data-track="cta_band">Get a quote ' + $arrow + '</a><a href="mailto:'))
  ,@('<p class="mt-2 text-sm text-muted">Brisbane, QLD</p></div></div>', '<p class="mt-2 text-sm text-muted">Brisbane, QLD · Servicing South East Queensland</p><p class="mt-2 text-sm text-muted">We reply within 24 hours.</p></div></div>')
  ,@('A Brisbane creative studio bringing people{Q}s ideas, visions and dreams to life through cinematics. Est. 2022.</p>', 'Brisbane video production, photography and short-form social content for local businesses and brands. Servicing South East Queensland since 2022.</p>')
)
Get-ChildItem $dir -Filter *.html | ForEach-Object {
  $t = [IO.File]::ReadAllText($_.FullName); $o = $t; $hits = @()
  for ($i = 0; $i -lt $pairs.Count; $i++) {
    $old = $pairs[$i][0].Replace('{Q}', $Q); $new = $pairs[$i][1].Replace('{Q}', $Q)
    if ($t.Contains($old)) { $t = $t.Replace($old, $new); $hits += $i }
  }
  $path = if ($_.Name -eq 'index.html') { '/' } else { '/' + $_.Name }
  $anchor = '<meta name="color-scheme" content="dark"/>'
  if ($_.Name -in '404.html', 'thanks.html') {
    if (-not $t.Contains('name="robots"')) { $t = $t.Replace($anchor, $anchor + '<meta name="robots" content="noindex"/>'); $hits += 'noindex' }
  } elseif (-not $t.Contains('rel="canonical"')) {
    $t = $t.Replace($anchor, $anchor + '<link rel="canonical" href="' + $base + $path + '"/><meta property="og:url" content="' + $base + $path + '"/>'); $hits += 'canonical'
  }
  if ($t -ne $o) { [IO.File]::WriteAllText($_.FullName, $t, $enc) }
  '{0,-24} {1}' -f $_.Name, ($hits -join ',')
}
