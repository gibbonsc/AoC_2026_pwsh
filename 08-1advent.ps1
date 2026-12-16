<# AoC 2026 Day 8 part 1 #>

Function Read-Input {
    [CmdletBinding()]
    param([string[]]$Parameters)
    $Seed = ($Parameters[0] -split ": ")[1]
    $Start = [int](($Parameters[1] -split ": ")[1])
    $Length = [int](($Parameters[2] -split ": ")[1])
    return [PSCustomObject]@{
        Seed   = $Seed
        Start  = $Start
        Length = $Length
    }
}

Function Expand-PassPasswordWord {
    [CmdletBinding()]
    param([string]$Seed, [int]$Start, [int]$Length)
    $N = 1
    $Cursor = 0
    $Span = $Seed
    while ($Span.Length -lt $Start + $Length) {
        $Snip = [char[]]$Span.Substring($Cursor, $N)
        $Pins = -join $Snip[($N - 1)..0]
        $Span += $Pins
        $N++
        $Cursor++
    }
    return $Span.Substring($Start - 1, $Length)
}

# $Inp = @"
# Seed: abcde
# Password start: 60
# Password length: 8
# "@ -split "`r`n"

$Inp = Get-Content 08input.txt

$Parameters = Read-Input $Inp
Expand-PassPasswordWord $Parameters.Seed $Parameters.Start $Parameters.Length
