# One-off (Nov 2026 audit): service pages get a descriptive H1 lead line (service + Brisbane),
# an "at a glance" fact panel, a 24-hour reply note, GST wording and search-friendly titles.
$ErrorActionPreference = 'Stop'
$site = Join-Path $PSScriptRoot '..\KP-website-files'
$enc  = New-Object System.Text.UTF8Encoding($false)
$pages = @(
  @{ file='videography.html'; name='Videography'
     lead='Brisbane videography for brands, events, interviews and YouTube'
     title='Videography Brisbane: Brand Films, Events & YouTube Video | Kiwo Productions'
     desc='Brisbane videography for businesses: brand films, events, interviews, music videos and YouTube. Planned, filmed and edited end to end. Long-form video from $499.99 inc. GST.'
     facts=@(
       @('Price','Long-form video from $499.99, confirmed in a written quote. Need social content too? The Brand Day Package ($849.99) adds 3 hero videos and 5 short-form videos.'),
       @('What we film','Brand films, YouTube long-form, events and recaps, interviews, music videos and behind-the-scenes.'),
       @('Every project includes','A planning meeting, the shoot, editing, colour grading, captions and one revision session.'),
       @('Where','Based in Brisbane, shooting across South East Queensland. We travel when the project calls for it.')) },
  @{ file='short-form-content.html'; name='Short-Form Content'
     lead='TikTok, Instagram Reels and YouTube Shorts content, made in Brisbane'
     title='Short-Form Video Content Brisbane: TikTok, Reels & Shorts | Kiwo Productions'
     desc='Brisbane short-form video for TikTok, Instagram Reels and YouTube Shorts. Filmed, edited and captioned, up to 60 seconds. From $149.99 per video, packages from $199.99, inc. GST.'
     facts=@(
       @('Price','$149.99 per video. Packages with photos from $199.99. Monthly retainers from $299.99 a month.'),
       @('Length','Up to 60 seconds each, made for TikTok, Instagram Reels and YouTube Shorts.'),
       @('Turnaround','1 to 5 days from the shoot, depending on the package.'),
       @('Every video includes','Hook and storyline planning, the shoot, editing, colour grading, captions and one revision session.')) },
  @{ file='photography.html'; name='Photography'
     lead='Brisbane product, food, venue, portrait and event photography'
     title='Photography Brisbane: Product, Food, Portrait & Event Photos | Kiwo Productions'
     desc='Brisbane business photography: products, food and venues, portraits and headshots, lifestyle and events. Every photo edited and post-ready. 10 edited photos $99.99 inc. GST.'
     facts=@(
       @('Price','10 edited photos for $99.99. Every content package also includes edited photos alongside your videos.'),
       @('What we shoot','Portraits and headshots, products, food and venues, lifestyle, events and campaign stills.'),
       @('What you receive','Finished, edited, post-ready photos. We don{Q}t hand over raw files.'),
       @('Where','Based in Brisbane, shooting across South East Queensland.')) },
  @{ file='advertisement.html'; name='Advertisement'
     lead='Social media ad creative for Brisbane businesses'
     title='Social Media Ad Creative Brisbane: Video Ads for Local Businesses | Kiwo Productions'
     desc='Brisbane ad creative for paid social: video ads, UGC-style ads, promos and hook variations for cafes, trades, gyms, salons, retail and real estate. Quoted per campaign; ad-ready bundles from $399.99 inc. GST.'
     facts=@(
       @('Price','Quoted per campaign. Need a steady stream of ad-ready content? Bundles start at $399.99.'),
       @('What we make','Paid social video, UGC-style ads, product launches, promos and offers, hook variations, captions and copy.'),
       @('Who it{Q}s for','Cafes, trades, gyms, salons, startups, retail, real estate and more.'),
       @('What{Q}s not included','Running your campaigns (ad accounts, targeting, budgets, bidding). We make the creative; you or your ads specialist run it.')) }
)
$Q = [string][char]0x2019
foreach ($p in $pages) {
  $file = Join-Path $site $p.file
  $t = [IO.File]::ReadAllText($file)
  if ($t.Contains('kp-h1-lead')) { "skip $($p.file) (already done)"; continue }
  $name = $p.name; $lead = $p.lead.Replace('{Q}', $Q)
  $oldH1 = '<h1 class="h-display text-[clamp(3.25rem,13vw,11rem)]" aria-label="' + $name + '">'
  if (-not $t.Contains($oldH1)) { throw "H1 not found in $($p.file)" }
  $t = $t.Replace($oldH1, '<h1 class="h-display text-[clamp(3.25rem,13vw,11rem)]" aria-label="' + $lead + '. ' + $name + '"><span class="kp-h1-lead" data-anim style="--y:16px">' + $lead + '</span>')
  # 24-hour reply note beside the hero buttons (first CTA row on the page)
  $row = '<div class="mt-10 flex flex-col gap-3 sm:flex-row" data-anim style="--y:16px">'
  $i = $t.IndexOf($row); $j = $t.IndexOf('</div></div></section>', $i)
  $t = $t.Substring(0, $j) + '<span class="kp-reply sm:ml-3 sm:self-center">We reply within 24 hours</span>' + $t.Substring($j)
  # Fact panel straight after the hero
  $dl = ($p.facts | ForEach-Object { '<div><dt>' + $_[0].Replace('{Q}', $Q) + '</dt><dd>' + $_[1].Replace('{Q}', $Q) + '</dd></div>' }) -join ''
  $facts = '<section class="container-x pb-20 md:pb-28" aria-label="' + $name + ' at a glance"><div data-anim style="--y:28px"><p class="eyebrow">At a glance</p><dl class="kp-facts mt-6 kp-facts-4">' + $dl + '</dl></div></section>'
  $k = $t.IndexOf('</section>', $i) + '</section>'.Length
  $t = $t.Substring(0, $k) + $facts + $t.Substring($k)
  $t = $t.Replace('All prices in Australian dollars (AUD). <a', 'All prices in Australian dollars (AUD), including GST. <a')
  [IO.File]::WriteAllText($file, $t, $enc)
  & (Join-Path $PSScriptRoot 'set-page.ps1') -Page $p.file -Title $p.title -Description $p.desc
}
