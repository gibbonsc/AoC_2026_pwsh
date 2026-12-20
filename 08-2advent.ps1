<# AoC 2026 Day 8 part 2 #>

Function Read-Input {
    [CmdletBinding()]
    param([string[]]$Parameters)
    $Seed = ($Parameters[0] -split ": ")[1]
    $Start = [long](($Parameters[1] -split ": ")[1])
    $Length = [int](($Parameters[2] -split ": ")[1])
    return [PSCustomObject]@{
        Seed   = $Seed
        Start  = $Start
        Length = $Length
    }
}

# Function Expand-PassPasswordWord {
#     [CmdletBinding()]
#     param([string]$Seed, [int]$Start, [int]$Length)
#     $N = 1
#     $Cursor = 0
#     $Span = $Seed
#     while ($Span.Length -lt $Start + $Length) {
#         $Snip = [char[]]$Span.Substring($Cursor, $N)
#         $Pins = -join $Snip[($N - 1)..0]
#         $Span += $Pins
#         $N++
#         $Cursor++
#     }
#     return $Span.Substring($Start - 1, $Length)
# }

Function Trace-Character {
    [CmdletBinding()]
    param([string]$Seed, [long]$Index)
    [long]$Offset = $Seed.Length
    if ($Index -lt $Offset) {
        return $Seed[$Index]
    }
    else {
        [long]$Offset = $Seed.Length
        [long]$AdjIndex = $Index - $Offset + 1
        [long]$SrcL = [Math]::Ceiling(([Math]::Sqrt(1 + $AdjIndex * 8) - 1) / 2) - 1
        [long]$SrcU = $SrcL * 2
        [long]$Tri = ($SrcL * $SrcL + $SrcL) / 2
        [long]$CopySrcL = $Tri + $Offset
        [long]$CopySrcU = $Tri + $SrcL + $Offset
        [long]$DeltaIndex = $Index - $CopySrcL
        [long]$PreIndex = $SrcU - $DeltaIndex
        Write-Debug "$($SrcL), $($SrcU), $($CopySrcL), $($CopySrcU), $DeltaIndex, $($PreIndex)"
        return Trace-Character $Seed $PreIndex
    }
}

# $Inp = @"
# Seed: abcde
# Password start: 60
# Password length: 8
# "@ -split "`r`n"

$Inp = Get-Content 08input.txt

$Parameters = Read-Input $Inp
# Expand-PassPasswordWord $Parameters.Seed $Parameters.Start $Parameters.Length
$Chars = for ($i = 0; $i -lt $Parameters.Length; $i++) {
    Trace-Character $Parameters.Seed ([long]1E14 + $i + $Parameters.Start - 1) -Debug
}
(-join $Chars)
