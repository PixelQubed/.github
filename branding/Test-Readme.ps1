#Requires -Version 7
<#
.SYNOPSIS
Checks a plugin README, and the Markdown it links to, against branding/README-GUIDE.md.

.DESCRIPTION
Offline and read-only. Links to the plugin's own repository (relative, or github.com/<repo>/blob/main and
raw.githubusercontent.com/<repo>/main) are checked against the local checkout, so they can be tested before a push.
Other web addresses are listed but not requested. Exits 1 on any failure.

.EXAMPLE
pwsh -NoProfile -File branding/Test-Readme.ps1 -Repository P:\Git\tools\opencode-wide-mode -Product opencode-wide-mode
#>
[CmdletBinding()]
param(
    [Parameter(Mandatory)][string]$Repository,
    [Parameter(Mandatory)][string]$Product
)

$ErrorActionPreference = 'Stop'
$manifest = Get-Content (Join-Path $PSScriptRoot 'products.json') -Raw -Encoding utf8 | ConvertFrom-Json
$entry = $manifest.products | Where-Object slug -eq $Product
if (-not $entry) { throw "'$Product' is not in products.json." }
$root = (Resolve-Path $Repository).Path
$readme = Join-Path $root 'README.md'
$name = $entry.repository -replace '^https://github\.com/', ''
$failures = [System.Collections.Generic.List[string]]::new()
$external = [System.Collections.Generic.SortedSet[string]]::new()

function Get-Prose([string]$Path) {
    # Markdown without fenced code, inline code or comments, so examples are not mistaken for links.
    $text = [IO.File]::ReadAllText($Path).Replace("`r`n", "`n")
    $text = [regex]::Replace($text, '(?ms)^[ \t]*(```|~~~).*?^[ \t]*\1[ \t]*$', '')
    $text = [regex]::Replace($text, '<!--[\s\S]*?-->', '')
    [regex]::Replace($text, '`[^`\n]*`', 'code')
}

function Get-Anchors([string]$Path) {
    $text = [regex]::Replace([IO.File]::ReadAllText($Path).Replace("`r`n", "`n"), '(?ms)^[ \t]*(```|~~~).*?^[ \t]*\1[ \t]*$', '')
    $seen = @{}
    foreach ($heading in [regex]::Matches($text, '(?m)^#{1,6}[ \t]+(.+?)[ \t#]*$')) {
        $slug = ($heading.Groups[1].Value -replace '\[([^\]]*)\]\([^)]*\)', '$1').ToLowerInvariant() -replace '[^\p{L}\p{N}\- _]', '' -replace ' ', '-'
        if ($seen.ContainsKey($slug)) { $seen[$slug]++; "$slug-$($seen[$slug])" } else { $seen[$slug] = 0; $slug }
    }
}

function Test-Target([string]$Target, [string]$From) {
    $shown = $From.Substring($root.Length + 1)
    $address, $anchor = $Target.Split('#', 2)
    if ($address.StartsWith($manifest.assetBase + '/')) {
        $file = Join-Path $PSScriptRoot 'assets' ($address.Substring($manifest.assetBase.Length + 1))
    }
    elseif ($address -match "^https://(?:github\.com/$name/(?:blob|raw)/main|raw\.githubusercontent\.com/$name/main)/(.+)$") {
        $file = Join-Path $root $Matches[1]
    }
    elseif ($address -match '^[a-z][a-z0-9+.-]*:') { [void]$external.Add($Target); return }
    elseif (-not $address) { $file = $From }
    else { $file = Join-Path (Split-Path $From) $address }
    if (-not (Test-Path $file)) { $failures.Add("$shown : missing target $Target"); return }
    if ($anchor -and $file -like '*.md' -and $anchor -notin @(Get-Anchors $file)) { $failures.Add("$shown : no heading for #$anchor in $Target") }
}

$documents = @($readme) + @(Get-ChildItem $root -File -Filter *.md | Where-Object Name -ne 'README.md' | ForEach-Object FullName)
$docs = Join-Path $root 'docs'
if (Test-Path $docs) { $documents += @(Get-ChildItem $docs -Recurse -File -Filter *.md | ForEach-Object FullName) }

foreach ($document in $documents) {
    $prose = Get-Prose $document
    foreach ($link in [regex]::Matches($prose, '\]\(\s*<?([^)\s>]+)>?(?:\s+"[^"]*")?\)')) { Test-Target $link.Groups[1].Value $document }
}

$prose = Get-Prose $readme
$raw = [IO.File]::ReadAllText($readme).Replace("`r`n", "`n")

foreach ($image in [regex]::Matches($prose, '!\[([^\]]*)\]\(([^)\s]+)')) {
    if (-not $image.Groups[1].Value -and $image.Groups[2].Value -notlike '*divider.svg') { $failures.Add("README.md : image without alt text $($image.Groups[2].Value)") }
}
foreach ($link in [regex]::Matches($prose, '\]\(\s*([^)\s]+)\)')) {
    if ($link.Groups[1].Value -notmatch '^(https:|#)') { $failures.Add("README.md : use a full https address, not $($link.Groups[1].Value)") }
}
if ($prose -match '<\/?[a-z][^>]*>') { $failures.Add("README.md : raw HTML ($($Matches[0])) shows as text in Extension Manager") }

$first = ($raw -split "`n")[0]
if ($first -notlike "![[]*]($($manifest.assetBase)/$Product/banner.svg)") { $failures.Add("README.md : the first line must be the $Product banner") }
elseif ($first -notmatch "^!\[[^\]]*$([regex]::Escape($entry.name))[^\]]*:") { $failures.Add("README.md : the banner's alt text must name $($entry.name) and say what it does") }
if ($raw -match 'opencode plugin add @pixelqubed/[a-z-]+@') { $failures.Add('README.md : the install command must not pin a version') }
if ($raw -match '[A-Za-z]:\\Users\\(?!Public\\|<)|/home/(?!<)') { $failures.Add("README.md : personal filesystem path $($Matches[0])") }

$snippet = [IO.File]::ReadAllText((Join-Path $PSScriptRoot "snippets/$Product.md")).Replace("`r`n", "`n").Trim()
if (-not $raw.Contains($snippet)) { $failures.Add("README.md : the More from PixelQubed block differs from branding/snippets/$Product.md") }

foreach ($required in 'https://ko-fi.com/pixelqubed', "$($entry.repository)/blob/main/LICENSE") {
    if (-not $raw.Contains($required)) { $failures.Add("README.md : missing $required") }
}
if ((Test-Path (Join-Path $root 'SECURITY.md')) -and -not $raw.Contains('/SECURITY.md')) { $failures.Add('README.md : SECURITY.md is not linked') }
if ((Test-Path (Join-Path $root 'THIRD_PARTY_NOTICES.md')) -and -not $raw.Contains('/THIRD_PARTY_NOTICES.md')) { $failures.Add('README.md : THIRD_PARTY_NOTICES.md is not linked') }

$words = ($prose -replace '!?\[([^\]]*)\]\([^)]*\)', '$1' -split '\s+' | Where-Object { $_ -match '\w' }).Count
"README.md: $(($raw.TrimEnd() -split "`n").Count) lines, $words words of prose; $($documents.Count) Markdown files checked"
"External addresses not requested: $($external.Count)"
if ($failures.Count) {
    $failures | ForEach-Object { "FAIL  $_" }
    exit 1
}
'PASS'
