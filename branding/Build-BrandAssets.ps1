#Requires -Version 7
<#
.SYNOPSIS
Builds the README art and the "More from PixelQubed" snippets from products.json.

.DESCRIPTION
Windows only. Text is converted to outlines (Segoe UI and Cascadia Code, through WPF), so the art looks the same
wherever it is viewed. The same manifest, script and fonts give the same bytes.

Writes assets/<slug>/{banner,card,icon,divider}.svg and snippets/<slug>.md. Commit both with the change.

.PARAMETER Check
Writes nothing. Fails if the committed output differs from what the manifest would build.
#>
[CmdletBinding()]
param([switch]$Check)

$ErrorActionPreference = 'Stop'
Add-Type -AssemblyName PresentationCore, WindowsBase

$manifest = Get-Content (Join-Path $PSScriptRoot 'products.json') -Raw -Encoding utf8 | ConvertFrom-Json
$colours = $manifest.colours
$culture = [cultureinfo]::InvariantCulture
$generated = [System.Collections.Generic.List[string]]::new()
$differences = [System.Collections.Generic.List[string]]::new()

$installed = [Windows.Media.Fonts]::SystemFontFamilies.Source
foreach ($family in 'Segoe UI', 'Cascadia Code') {
    if ($family -notin $installed) { throw "The font '$family' is not installed. WPF would substitute another and change the art." }
}

foreach ($product in $manifest.products) {
    foreach ($field in 'slug', 'name', 'package', 'repository', 'status', 'accent', 'tagline', 'summary', 'glyph', 'glyphOffset') {
        if (-not $product.$field) { throw "$($product.slug): '$field' is missing from products.json." }
    }
    if ($product.status -notin 'released', 'unreleased') { throw "$($product.slug): status must be 'released' or 'unreleased'." }
    if ($product.accent -notmatch '^#[0-9A-Fa-f]{6}$') { throw "$($product.slug): accent must be a #RRGGBB colour." }
}

function Write-BrandFile([string]$Relative, [string]$Text) {
    $path = Join-Path $PSScriptRoot $Relative
    $content = $Text.Replace("`r`n", "`n").TrimEnd() + "`n"
    $generated.Add([IO.Path]::GetFullPath($path))
    if ($Check) {
        $current = if (Test-Path $path) { [IO.File]::ReadAllText($path).Replace("`r`n", "`n") }
        if ($current -cne $content) { $differences.Add($Relative) }
        return
    }
    New-Item -ItemType Directory -Force (Split-Path $path) | Out-Null
    [IO.File]::WriteAllText($path, $content)
}

# One line of text as SVG path data, its baseline at $Baseline. Fails rather than letting text overrun its space.
function Get-TextPath([string]$Text, [string]$Family, [string]$Weight, [double]$Size, [double]$X, [double]$Baseline, [double]$MaxWidth, [double]$Tracking = 0) {
    $typeface = [Windows.Media.Typeface]::new([Windows.Media.FontFamily]::new($Family), [Windows.FontStyles]::Normal, [Windows.FontWeights]::$Weight, [Windows.FontStretches]::Normal)
    $runs = if ($Tracking) { $Text.ToCharArray() | ForEach-Object { [string]$_ } } else { , $Text }
    $cursor = $X
    $data = foreach ($run in $runs) {
        $formatted = [Windows.Media.FormattedText]::new($run, $culture, [Windows.FlowDirection]::LeftToRight, $typeface, $Size, [Windows.Media.Brushes]::Black, 1.0)
        $geometry = $formatted.BuildGeometry([Windows.Point]::new($cursor, $Baseline - $formatted.Baseline))
        if (-not $geometry.IsEmpty()) {
            $path = [Windows.Media.PathGeometry]::CreateFromGeometry($geometry).ToString($culture) -replace '^F[01]', ''
            [regex]::Replace($path, '-?\d+\.\d{2,}', { param($m) [Math]::Round([double]::Parse($m.Value, $culture), 1).ToString($culture) })
        }
        $cursor += $formatted.WidthIncludingTrailingWhitespace + $Tracking
    }
    if ($cursor - $X -gt $MaxWidth) { throw "'$Text' is $([int]($cursor - $X))px wide; the limit is $MaxWidth px. Shorten it." }
    $data -join ''
}

function Get-Gradients($Product) {
    $accent = $Product.accent
    @"
<linearGradient id="surface" x1="0" y1="0" x2="0" y2="1"><stop offset="0" stop-color="$($colours.surfaceTop)"/><stop offset="1" stop-color="$($colours.surfaceBottom)"/></linearGradient>
<radialGradient id="tile" cx="0.5" cy="0" r="0.9"><stop offset="0" stop-color="$accent" stop-opacity="0.26"/><stop offset="1" stop-color="$accent" stop-opacity="0"/></radialGradient>
"@
}

# The icon tile and glyph shared by every asset: a 24-unit glyph centred at 60 % of the tile.
function Get-Icon($Product, [double]$X, [double]$Y, [double]$Side) {
    $radius = [Math]::Round($Side * 0.24, 1)
    $scale = [Math]::Round($Side * 0.6 / 24, 3)
    $inset = [Math]::Round($Side * 0.2, 2)
    $dx = $Product.glyphOffset[0]; $dy = $Product.glyphOffset[1]
    @"
<rect x="$X" y="$Y" width="$Side" height="$Side" rx="$radius" fill="$($colours.tile)"/>
<rect x="$X" y="$Y" width="$Side" height="$Side" rx="$radius" fill="url(#tile)"/>
<rect x="$($X + 0.5)" y="$($Y + 0.5)" width="$($Side - 1)" height="$($Side - 1)" rx="$($radius - 0.5)" fill="none" stroke="$($Product.accent)" stroke-opacity="0.32"/>
<g transform="translate($($X + $inset) $($Y + $inset)) scale($scale) translate($dx $dy)" fill="none" stroke="$($Product.accent)" stroke-width="1.7" stroke-linecap="round" stroke-linejoin="round"><path d="$($Product.glyph)"/></g>
"@
}

# The PixelQubed mark from pixelqubed.github.io: four tilted pixels, the last one lit.
function Get-PixelMark($Product, [double]$X, [double]$Y, [double]$Scale) {
    "<g transform=`"translate($X $Y) scale($Scale) rotate(-12 5 5)`" fill=`"$($colours.text)`"><path d=`"M0 0h4v4H0zM5.6 0h4v4h-4zM0 5.6h4v4H0z`"/><path fill=`"$($Product.accent)`" d=`"M6.8 6.8h4v4h-4z`"/></g>"
}

# A quiet field of pixels at the banner's right edge: the same pattern on every product, in its accent.
function Get-PixelField($Product) {
    $pattern = '....1.3', '...1.24', '.1..2.2', '...1.31', '....1.2'
    $opacity = @{ '1' = '0.1'; '2' = '0.18'; '3' = '0.32'; '4' = '0.6' }
    $squares = for ($row = 0; $row -lt $pattern.Count; $row++) {
        for ($column = 0; $column -lt $pattern[$row].Length; $column++) {
            $level = [string]$pattern[$row][$column]
            if ($level -ne '.') { "<rect x=`"$(738 + 12 * $column)`" y=`"$(28 + 12 * $row)`" width=`"8`" height=`"8`" rx=`"2`" opacity=`"$($opacity[$level])`"/>" }
        }
    }
    "<g fill=`"$($Product.accent)`">$($squares -join '')</g>"
}

function ConvertTo-Attribute([string]$Text) { [System.Security.SecurityElement]::Escape($Text) }

foreach ($product in $manifest.products) {
    $slug = $product.slug
    $accent = $product.accent
    $label = ConvertTo-Attribute "$($product.name) for OpenCode, by PixelQubed. $($product.tagline)"

    # Banner: 840 x 112. Below 600 px wide the description is dropped and the name enlarged.
    Write-BrandFile "assets/$slug/banner.svg" @"
<svg xmlns="http://www.w3.org/2000/svg" width="840" height="112" viewBox="0 0 840 112" role="img" aria-label="$label">
<style>.narrow{display:none}@media (max-width:600px){.wide{display:none}.narrow{display:inline}}</style>
<defs>
$(Get-Gradients $product)
<radialGradient id="glow" cx="0.08" cy="0" r="0.6"><stop offset="0" stop-color="$accent" stop-opacity="0.26"/><stop offset="1" stop-color="$accent" stop-opacity="0"/></radialGradient>
<linearGradient id="rule"><stop offset="0" stop-color="$accent" stop-opacity="0"/><stop offset="0.3" stop-color="$accent" stop-opacity="0.85"/><stop offset="1" stop-color="$accent" stop-opacity="0"/></linearGradient>
</defs>
<rect width="840" height="112" rx="14" fill="url(#surface)"/>
<rect width="840" height="112" rx="14" fill="url(#glow)"/>
<rect x="24" width="792" height="1.5" fill="url(#rule)"/>
<rect x="0.5" y="0.5" width="839" height="111" rx="13.5" fill="none" stroke="$accent" stroke-opacity="0.24"/>
$(Get-PixelField $product)
$(Get-Icon $product 24 24 64)
<g class="wide">
$(Get-PixelMark $product 108 26 0.9)
<path fill="$($colours.muted)" d="$(Get-TextPath $manifest.eyebrow 'Cascadia Code' 'Normal' 11 126 34 600 1.1)"/>
<path fill="$($colours.text)" d="$(Get-TextPath $product.name 'Segoe UI' 'SemiBold' 30 107 66 610)"/>
<path fill="$($colours.muted)" d="$(Get-TextPath $product.tagline 'Segoe UI' 'Normal' 15 108 89 610)"/>
</g>
<g class="narrow">
$(Get-PixelMark $product 108 24 1.8)
<path fill="$($colours.muted)" d="$(Get-TextPath 'PIXELQUBED' 'Cascadia Code' 'Normal' 22 143 41 560 2)"/>
<path fill="$($colours.text)" d="$(Get-TextPath $product.name 'Segoe UI' 'SemiBold' 46 106 88 610)"/>
</g>
</svg>
"@

    # Card: 264 x 64, a 260 x 60 surface with a 2 px clear margin so cards set side by side do not touch.
    Write-BrandFile "assets/$slug/card.svg" @"
<svg xmlns="http://www.w3.org/2000/svg" width="264" height="64" viewBox="0 0 264 64" role="img" aria-label="$(ConvertTo-Attribute "$($product.name): $($product.summary)")">
<defs>
$(Get-Gradients $product)
<radialGradient id="glow" cx="0" cy="0" r="0.85"><stop offset="0" stop-color="$accent" stop-opacity="0.2"/><stop offset="1" stop-color="$accent" stop-opacity="0"/></radialGradient>
</defs>
<rect x="2" y="2" width="260" height="60" rx="12" fill="url(#surface)"/>
<rect x="2" y="2" width="260" height="60" rx="12" fill="url(#glow)"/>
<rect x="2.5" y="2.5" width="259" height="59" rx="11.5" fill="none" stroke="$accent" stroke-opacity="0.38"/>
$(Get-Icon $product 12 12 40)
<path fill="$($colours.text)" d="$(Get-TextPath $product.name 'Segoe UI' 'SemiBold' 15 62 29 174)"/>
<path fill="$($colours.muted)" d="$(Get-TextPath $product.summary 'Segoe UI' 'Normal' 12.5 62 48 174)"/>
<path d="M245 27.5l4.5 4.5-4.5 4.5" fill="none" stroke="$accent" stroke-width="1.6" stroke-linecap="round" stroke-linejoin="round"/>
</svg>
"@

    Write-BrandFile "assets/$slug/icon.svg" @"
<svg xmlns="http://www.w3.org/2000/svg" width="44" height="44" viewBox="0 0 44 44" role="img" aria-label="$(ConvertTo-Attribute $product.name)">
<defs>
$(Get-Gradients $product)
</defs>
$(Get-Icon $product 0 0 44)
</svg>
"@

    Write-BrandFile "assets/$slug/divider.svg" @"
<svg xmlns="http://www.w3.org/2000/svg" width="840" height="2" viewBox="0 0 840 2" preserveAspectRatio="none">
<defs><linearGradient id="rule"><stop offset="0" stop-color="$accent" stop-opacity="0"/><stop offset="0.5" stop-color="$accent" stop-opacity="0.7"/><stop offset="1" stop-color="$accent" stop-opacity="0"/></linearGradient></defs>
<rect width="840" height="2" fill="url(#rule)"/>
</svg>
"@

    # The README footer for this product: every other released product, as linked cards.
    $cards = $manifest.products | Where-Object { $_.slug -ne $slug -and $_.status -eq 'released' } | ForEach-Object {
        $purpose = $_.summary.Substring(0, 1).ToLowerInvariant() + $_.summary.Substring(1)
        "[![$($_.name) for OpenCode: $purpose]($($manifest.assetBase)/$($_.slug)/card.svg)]($($_.repository))"
    }
    Write-BrandFile "snippets/$slug.md" @"
<!-- pixelqubed:more (generated from PixelQubed/.github branding/products.json; do not edit by hand) -->
![]($($manifest.assetBase)/$slug/divider.svg)

## More from PixelQubed

$($cards -join "`n")
<!-- /pixelqubed:more -->
"@
}

# Output left behind by a product that was removed or renamed.
$stale = Get-ChildItem (Join-Path $PSScriptRoot 'assets'), (Join-Path $PSScriptRoot 'snippets') -Recurse -File -ErrorAction SilentlyContinue |
    Where-Object { $_.FullName -notin $generated }
foreach ($file in $stale) { $differences.Add("not produced by the manifest: $($file.FullName)") }

if ($differences.Count) {
    if ($Check) { throw "Brand output is out of date:`n  $($differences -join "`n  ")" }
    Write-Warning ($differences -join "`n")
}
"$(if ($Check) { 'checked' } else { 'built' }) $($generated.Count) files for $($manifest.products.Count) products"
