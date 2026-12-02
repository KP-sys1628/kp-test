# One-off: rebuilds the home page order (Nov 2026 audit). Run once; it reads the current index.html sections.
# New order: hero > at a glance + featured brands > services > work > monthly retainers > one-off packages
#            > how we work > our story > our mission > call to action, plus LocalBusiness structured data.
$ErrorActionPreference = 'Stop'
$site  = Join-Path $PSScriptRoot '..\KP-website-files'
$parts = Join-Path $PSScriptRoot 'parts'
$t = [IO.File]::ReadAllText("$site\index.html")
$open = '<main id="main" class="min-h-[70vh] pt-16 md:pt-20">'
$s = $t.IndexOf($open) + $open.Length
$m = $t.Substring($s, $t.IndexOf('</main>') - $s)
if ($m.Contains('id="at-a-glance"')) { throw 'Home page already rebuilt.' }
$secs = @([regex]::Matches($m, '<section[\s\S]*?</section>') | ForEach-Object Value)
if ($secs.Count -ne 8) { throw "Expected 8 sections, found $($secs.Count)" }
$Q = [string][char]0x2019
$story, $mission, $services, $work, $how, $packages, $cta = $secs[1], $secs[2], $secs[3], $secs[4], $secs[5], $secs[6], $secs[7]

$services = $services.Replace('<h2 class="h-display mt-4 text-5xl md:text-7xl">What we do</h2><p class="mt-5 text-lg text-muted">Every service has its own page with what' + $Q + 's included, pricing and common questions.</p>',
  '<h2 class="h-display mt-4 text-5xl md:text-7xl">What we make</h2><p class="mt-5 text-lg text-muted">Video, photo and ad content for Brisbane businesses. Each service has its own page with what' + $Q + 's included, prices and common questions.</p>')
$packages = $packages.Replace('<p class="eyebrow">Pricing</p><h2 class="h-display mt-4 text-5xl md:text-7xl">Packages</h2><p class="mt-5 text-lg text-muted">Filmed and edited in a single session. All prices in Australian dollars (AUD).</p>',
  '<p class="eyebrow">One-off packages</p><h2 class="h-display mt-4 text-5xl md:text-7xl">Just need one shoot?</h2><p class="mt-5 text-lg text-muted">Filmed and edited from a single session, no ongoing commitment. All prices in AUD, including GST.</p>')
$packages = $packages.Replace('>Full price chart ', '>Compare everything ')
$work = $work.Replace('<p class="mt-5 text-lg text-muted">Events, partnerships, private shoots and sport, filmed and photographed by us.</p>',
  '<p class="mt-5 text-lg text-muted">Automotive, events, brand partnerships and sport, filmed and photographed by us in Brisbane and South East Queensland. Open any project for the brief and what we delivered.</p>')

$ld = '<script type="application/ld+json">' + (@'
{"@context":"https://schema.org","@type":"ProfessionalService","@id":"https://kiwoproductions.vercel.app/#business","name":"Kiwo Productions","alternateName":"KiwoProductions","url":"https://kiwoproductions.vercel.app/","logo":"https://kiwoproductions.vercel.app/kiwo-logo.png","image":"https://kiwoproductions.vercel.app/og-image.png","description":"Brisbane video production, photography and short-form social media content studio for local businesses and brands. Videography, TikTok, Instagram Reels and YouTube Shorts content, photography and ad creative. Est. 2022.","foundingDate":"2022","email":"kiwoproductions@gmail.com","priceRange":"A$99.99 to A$999.99 per month","currenciesAccepted":"AUD","address":{"@type":"PostalAddress","addressLocality":"Brisbane","addressRegion":"QLD","addressCountry":"AU"},"areaServed":[{"@type":"City","name":"Brisbane"},{"@type":"AdministrativeArea","name":"South East Queensland"}],"sameAs":["https://www.tiktok.com/@kiwoprod","https://www.instagram.com/kiwoprod"],"knowsAbout":["Videography","Short-form video content","TikTok content","Instagram Reels","YouTube Shorts","Photography","Social media advertising creative","Content SEO"],"hasOfferCatalog":{"@type":"OfferCatalog","name":"Services","url":"https://kiwoproductions.vercel.app/pricing.html","itemListElement":[{"@type":"Offer","itemOffered":{"@type":"Service","name":"Videography","url":"https://kiwoproductions.vercel.app/videography.html"}},{"@type":"Offer","itemOffered":{"@type":"Service","name":"Short-form content","url":"https://kiwoproductions.vercel.app/short-form-content.html"}},{"@type":"Offer","itemOffered":{"@type":"Service","name":"Photography","url":"https://kiwoproductions.vercel.app/photography.html"}},{"@type":"Offer","itemOffered":{"@type":"Service","name":"Advertising creative","url":"https://kiwoproductions.vercel.app/advertisement.html"}}]}}
'@).Trim() + '</script>'

$r = { param($n) [IO.File]::ReadAllText((Join-Path $parts $n)) }
$new = '<div>' + (& $r 'home-hero.html') + (& $r 'home-trust.html') + $services + $work + (& $r 'home-retainers.html') + $packages + $how + $story + $mission + $cta + $ld + '</div>'
[IO.File]::WriteAllText((Join-Path $parts 'home-main.generated.html'), $new, (New-Object System.Text.UTF8Encoding($false)))
& (Join-Path $PSScriptRoot 'set-page.ps1') -Page index.html -Main home-main.generated.html `
  -Title 'Brisbane Video Production, Photography & Social Media Content | Kiwo Productions' `
  -Description 'Brisbane videography, photography and TikTok, Reels and Shorts content for local businesses. One-off shoots from $199.99, monthly content from $299.99. Prices published, GST included. We reply within 24 hours.'
