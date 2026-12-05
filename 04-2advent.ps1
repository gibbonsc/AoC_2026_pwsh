<# AoC 2026 Day 4 part 2 #>

Function Test-Template([int]$Len, [string]$b) {
    # initialize a template of length $Len with wildcards
    [char[]]$Template = [char[]]('?' * $Len)
    $LastViewLen = $b.Length % $Len

    # slide a window of length $Len along the barcode $b
    for ($i = 0; $i -lt $b.Length; $i += $Len) {
        $ViewLen = $Len

        # accomodate a potentially shorter final window
        if ($LastViewLen -ne 0 -and $b.Length - $i -lt $Len) {
            $ViewLen = $LastViewLen
        }

        # look at that window's subset of the barcode
        $View = $b.Substring($i, $ViewLen)

        for ($j = 0; $j -lt $ViewLen; $j++) {
            # a wildcard remains a wildcard in the template
            if ($View[$j] -eq '?') { continue }

            # a color in the barcode removes a wildcard,
            # but does the template already have a color here?
            if ($Template[$j] -ne '?') {
                # a different color invalidates the template
                if ($Template[$j] -ne $View[$j]) {
                    return $null
                }
            }
            else {
                # replace the template's wildcard with the specified color
                $Template[$j] = $View[$j]
            }
        }
    }
    # valid template survives every iteration
    return (-join $Template)
}

<#
$Inp = @"
rro??
?g
?g???
??r?????
??g?
??
yy?v?o
???v
b?g??
?y??v?or
????r?o
??
?????
?r??v?r
"@ -split "`r`n"
#>

$Inp = Get-Content .\04input.txt

$LongBarcode = -join $Inp
for ($s = 1; $s -le $LongBarcode.Length; $s++) {
    $Instructions = Test-Template $s $LongBarCode
    if ($null -ne $Instructions) {
        Write-Output $Instructions
        Write-Output $s
        break
    }
}
