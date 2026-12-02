# One-off (Nov 2026 audit): descriptive H1 lead lines + titles on Services / About / Process,
# privacy policy section 8 (analytics), 404 page CTA.
$ErrorActionPreference = 'Stop'
$site = Join-Path $PSScriptRoot '..\KP-website-files'
$enc  = New-Object System.Text.UTF8Encoding($false)
$Q = [string][char]0x2019
function Add-Lead($file, $label, $lead) {
  $path = Join-Path $site $file; $t = [IO.File]::ReadAllText($path)
  if ($t.Contains('kp-h1-lead')) { "skip $file"; return }
  $old = '<h1 class="h-display text-[clamp(3.25rem,13vw,11rem)]" aria-label="' + $label + '">'
  if (-not $t.Contains($old)) { throw "H1 not found in $file" }
  $t = $t.Replace($old, '<h1 class="h-display text-[clamp(3.25rem,13vw,11rem)]" aria-label="' + $lead + '. ' + $label + '"><span class="kp-h1-lead" data-anim style="--y:16px">' + $lead + '</span>')
  [IO.File]::WriteAllText($path, $t, $enc); "lead added: $file"
}
Add-Lead 'services.html' 'Our services' 'Videography, short-form content, photography and ad creative for Brisbane businesses'
Add-Lead 'about.html'    'About Kiwo Productions' 'A Brisbane video and photography studio, est. 2022'
Add-Lead 'process.html'  'How we work' 'From planning meeting to finished content in 1 to 5 days'
& (Join-Path $PSScriptRoot 'set-page.ps1') -Page services.html -Title 'Services: Videography, Short-Form Content, Photography & Ads in Brisbane | Kiwo Productions' -Description 'Brisbane video production, TikTok, Reels and Shorts content, business photography and social media ad creative for local businesses. Prices published, GST included.'
& (Join-Path $PSScriptRoot 'set-page.ps1') -Page about.html -Title 'About Kiwo Productions: Brisbane Video & Photography Studio, Est. 2022' -Description 'Kiwo Productions is a Brisbane video production and photography studio, est. 2022, making videos, photos and short-form social content for local businesses and brands across South East Queensland.'
& (Join-Path $PSScriptRoot 'set-page.ps1') -Page process.html -Title 'Our Process: Plan, Shoot, Edit, Deliver in 1-5 Days | Kiwo Productions'

# Privacy policy, section 8: describe the analytics now on the site.
$path = Join-Path $site 'legal.html'; $t = [IO.File]::ReadAllText($path)
$old = '<p><span><span>If we use optional analytics or advertising technologies, we will update this policy to describe the information collected, its purpose and relevant choices available to website visitors.</span></span></p>'
$new = '<p><span><span>We use Vercel Web Analytics to understand how visitors use our website, such as which pages are viewed, the referring website, general location (country or region), browser and device type, and whether an enquiry is sent. It does not use cookies and does not identify individual visitors.</span></span></p>' +
       '<p><span><span>If we enable Google Analytics, it uses cookies to collect similar information about website use, which Google processes on our behalf, including outside Australia. You can opt out with Google' + $Q + 's browser add-on (tools.google.com/dlpage/gaoptout) or by blocking cookies in your browser.</span></span></p>' +
       '<p><span><span>We use this information only in aggregate, to improve our website and understand which channels lead to enquiries. We do not use it for advertising.</span></span></p>'
if ($t.Contains($old)) { $t = $t.Replace($old, $new); [IO.File]::WriteAllText($path, $t, $enc); 'privacy section 8 updated' } else { 'privacy section 8: already updated or not found' }

# 404 page: same header CTA as the rest of the site.
$path = Join-Path $site '404.html'; $t = [IO.File]::ReadAllText($path)
$t = $t.Replace('<a class="btn-primary btn-sm hidden md:inline-flex" href="/contact.html">Get in touch</a>', '<a class="btn-primary btn-sm hidden md:inline-flex" href="/contact.html#enquiry-form" data-track="cta_header">Get a quote</a>')
[IO.File]::WriteAllText($path, $t, $enc); '404 done'
