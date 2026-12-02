# Adds BreadcrumbList + Service structured data (JSON-LD) to the four service pages.
# Safe to re-run: replaces the block it added before (marked with data-kp="service-schema").
$ErrorActionPreference = 'Stop'
$site = Join-Path $PSScriptRoot '..\KP-website-files'
$base = 'https://kiwoproductions.vercel.app'
$enc  = New-Object System.Text.UTF8Encoding($false)
function Offer($name, $price, $desc) {
  $o = [ordered]@{ '@type' = 'Offer'; name = $name; price = $price; priceCurrency = 'AUD'
    priceSpecification = [ordered]@{ '@type' = 'PriceSpecification'; price = $price; priceCurrency = 'AUD'; valueAddedTaxIncluded = $true }
    url = "$base/pricing.html" }
  if ($desc) { $o.description = $desc }
  $o
}
function FromOffer($name, $min, $desc) {
  [ordered]@{ '@type' = 'Offer'; name = $name; priceCurrency = 'AUD'; description = $desc
    priceSpecification = [ordered]@{ '@type' = 'PriceSpecification'; minPrice = $min; priceCurrency = 'AUD'; valueAddedTaxIncluded = $true }
    url = "$base/pricing.html" }
}
$starter = Offer 'Starter Pack' '199.99' '1 short-form video and 10 edited photos, delivered in 1 day'
$drop    = Offer 'Content Drop' '399.99' '3 short-form videos and 5 edited photos, delivered in 1-2 days'
$creator = Offer 'Creator Pack' '599.99' '5 short-form videos and 10 edited photos, delivered in 3 days'
$brand   = Offer 'Brand Day Package' '849.99' '5 short-form videos, 3 hero videos and 12 edited photos from a full production day'
$pages = @(
  @{ file = 'videography.html'; name = 'Videography'; type = 'Videography'
     desc = 'Brisbane videography for businesses: brand films, YouTube long-form, events and recaps, interviews, music videos and behind-the-scenes. Planned, filmed, edited, colour graded and captioned, with one revision session.'
     offers = @((FromOffer 'Long-Form Video' '499.99' 'YouTube-ready long-form video, quoted individually from a $499.99 base rate'), $brand) },
  @{ file = 'short-form-content.html'; name = 'Short-Form Content'; type = 'Short-form video production'
     desc = 'Short-form video for TikTok, Instagram Reels and YouTube Shorts, made in Brisbane. Up to 60 seconds each, filmed, edited, colour graded and captioned, delivered in 1 to 5 days.'
     offers = @((Offer 'Short-Form Video' '149.99' 'One short-form video up to 60 seconds'), $starter, $drop, $creator, $brand) },
  @{ file = 'photography.html'; name = 'Photography'; type = 'Commercial photography'
     desc = 'Brisbane business photography: portraits and headshots, products, food and venues, lifestyle, events and campaign stills. Every photo edited and post-ready.'
     offers = @((Offer '10 Edited Stills' '99.99' 'Ten photos, shot and edited to a post-ready standard'), $starter, $creator, $brand) },
  @{ file = 'advertisement.html'; name = 'Advertisement'; type = 'Social media advertising creative'
     desc = 'Social media ad creative for Brisbane businesses: paid social video, UGC-style ads, product launches, promos, hook variations, captions and copy. Quoted per campaign; does not include running ad campaigns.'
     offers = @($drop, $creator, $brand) }
)
foreach ($p in $pages) {
  $url = "$base/$($p.file)"
  $graph = @(
    [ordered]@{ '@type' = 'BreadcrumbList'; '@id' = "$url#breadcrumb"; itemListElement = @(
      [ordered]@{ '@type' = 'ListItem'; position = 1; name = 'Home'; item = "$base/" },
      [ordered]@{ '@type' = 'ListItem'; position = 2; name = 'Services'; item = "$base/services.html" },
      [ordered]@{ '@type' = 'ListItem'; position = 3; name = $p.name; item = $url }) },
    [ordered]@{ '@type' = 'Service'; '@id' = "$url#service"; name = "$($p.name) in Brisbane"; serviceType = $p.type; description = $p.desc; url = $url
      provider = [ordered]@{ '@type' = 'ProfessionalService'; '@id' = "$base/#business"; name = 'Kiwo Productions'; url = "$base/" }
      areaServed = @([ordered]@{ '@type' = 'City'; name = 'Brisbane' }, [ordered]@{ '@type' = 'AdministrativeArea'; name = 'South East Queensland' })
      offers = $p.offers }
  )
  $json = ([ordered]@{ '@context' = 'https://schema.org'; '@graph' = $graph } | ConvertTo-Json -Depth 10 -Compress).Replace('<', '<')
  $block = '<script type="application/ld+json" data-kp="service-schema">' + $json + '</script>'
  $file = Join-Path $site $p.file
  $t = [IO.File]::ReadAllText($file)
  $t = [regex]::Replace($t, '<script type="application/ld\+json" data-kp="service-schema">[\s\S]*?</script>', '')
  $t = $t.Replace('</main>', $block + '</main>')
  [IO.File]::WriteAllText($file, $t, $enc)
  "added to $($p.file)"
}
