# One-off (Nov 2026 audit): GST + retainers in the pricing answer, and three new FAQs (visible list + FAQPage data).
$ErrorActionPreference = 'Stop'
$file = Join-Path $PSScriptRoot '..\KP-website-files\faq.html'
$t = [IO.File]::ReadAllText($file)
if ($t.Contains('Do your prices include GST?')) { 'skip faq.html (already done)'; return }
$Q = [string][char]0x2019; $LQ = [string][char]0x201C; $RQ = [string][char]0x201D
$old = 'Bundles: $199.99 to $849.99 (Starter Pack, Content Drop, Creator Pack, Brand Day Package). All prices are in Australian dollars (AUD) and include editing.'
$new = 'Bundles: $199.99 to $849.99 (Starter Pack, Content Drop, Creator Pack, Brand Day Package). Monthly retainers: $299.99, $500 or $999.99 a month on a 3, 6 or 12-month contract. All prices are in Australian dollars (AUD) and include editing and GST.'
if (([regex]::Matches($t, [regex]::Escape($old))).Count -ne 2) { throw 'Pricing answer not found twice' }
$t = $t.Replace($old, $new)
$faqs = @(
  @('Do your prices include GST?', 'Yes. Every price on our website is in Australian dollars and includes GST, so the price you see is the price you pay.', 'pricing.html', 'See pricing'),
  @('How do monthly retainers work?', "Choose Kiwo Essentials (`$299.99), Growth Partner (`$500) or Brand Authority (`$999.99) a month, on a 3, 6 or 12-month contract at the same monthly price. Each month we plan with you, shoot within your plan{Q}s shoot time and deliver edited content within 5 business days of the shoot. Rescheduling, cancellation and unused shoot time are set out in a short written agreement you see before you sign.", 'pricing.html#retainers', 'Compare retainers'),
  @("What do {LQ}Content SEO{RQ} and {LQ}Discoverability Optimisation{RQ} include?", "Content SEO (Brand Authority and the Brand Day Package) is keyword research plus search-friendly titles, captions, descriptions and metadata for the content we make. Social Media Content & Discoverability Optimisation (Growth Partner and Brand Authority) is platform-specific hooks, captions, hashtags, formatting and posting recommendations. Neither covers website SEO or running paid ad campaigns, and nobody can guarantee views, followers or rankings.", 'pricing.html#whats-included', 'What{Q}s included, and what isn{Q}t')
)
$fix = { param($s) $s.Replace('{Q}', $Q).Replace('{LQ}', $LQ).Replace('{RQ}', $RQ) }
$html = ''; $ld = ''
$arrow = '<svg viewBox="0 0 24 24" fill="none" stroke="currentColor" stroke-width="2" class="h-4 w-4 transition-transform group-hover/link:translate-x-1" aria-hidden="true"><path d="M5 12h14M13 6l6 6-6 6" stroke-linecap="round" stroke-linejoin="round"></path></svg>'
foreach ($f in $faqs) {
  $q = & $fix $f[0]; $a = & $fix $f[1]; $lt = & $fix $f[3]
  $aHtml = $a.Replace('&', '&amp;')
  $html += '<details class="group border-t border-white/[0.06] first:border-t-0"><summary class="flex cursor-pointer list-none items-center justify-between gap-6 px-5 py-5 transition hover:bg-white/[0.02] md:px-7 md:py-6 [&amp;::-webkit-details-marker]:hidden"><span class="font-display text-lg font-bold md:text-xl">' + $q + '</span><span aria-hidden="true" class="relative flex h-8 w-8 shrink-0 items-center justify-center rounded-full border border-white/[0.1] text-accent transition group-open:rotate-45 group-open:border-accent/50"><span class="absolute h-px w-3 bg-current"></span><span class="absolute h-3 w-px bg-current"></span></span></summary><div class="px-5 pb-6 md:px-7 md:pb-7"><p class="max-w-3xl leading-relaxed text-muted">' + $aHtml + '</p><a class="group/link mt-4 inline-flex items-center gap-2 text-sm font-semibold text-accent" href="' + $f[2] + '">' + $lt + ' ' + $arrow + '</a></div></details>'
  $ld += ',{"@type":"Question","name":' + (ConvertTo-Json $q) + ',"acceptedAnswer":{"@type":"Answer","text":' + (ConvertTo-Json $a) + '}}'
}
# visible list: after the "How much does it cost?" item
$i = $t.IndexOf('>How much does it cost?</span>'); $j = $t.IndexOf('</details>', $i) + '</details>'.Length
$t = $t.Substring(0, $j) + $html + $t.Substring($j)
# structured data: after the "How much does it cost?" question object
$k = $t.IndexOf('"name":"How much does it cost?"'); $k = $t.IndexOf('}},', $k) + 2
$t = $t.Substring(0, $k) + $ld + $t.Substring($k)
[IO.File]::WriteAllText($file, $t, (New-Object System.Text.UTF8Encoding($false)))
& (Join-Path $PSScriptRoot 'set-page.ps1') -Page faq.html -Title 'FAQ: Pricing, GST, Retainers, Turnaround & Revisions | Kiwo Productions' -Description 'Answers about Kiwo Productions in Brisbane: prices in AUD including GST, monthly retainers, what Content SEO includes, delivery times, revisions and where we shoot.'
