<# AoC 2026 Day 7 part 2 #>

using namespace System.Numerics  # for Complex
using namespace System.Collecitons.Generic  # for HashSet
. .\ConvertTo-RowEchelonForm.ps1

$RegexPoint = "^([A-Z]+) is at (\d+),(\d+)$"
$RegexShift = "^([A-Z]+) is ([+-]?\d+),([+-]?\d+) from ([A-Z]+)$"
$RegexBetween = "^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$"

Function Get-TargetLocation {
    [CmdletBinding()]
    param([string]$Target,[string[]]$Instructions)

    # build a Hashset containing all location names
    $LocHash = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($i in $Instructions) {
        switch -Regex ($i) {
            $RegexPoint {
                [void]$LocHash.Add($Matches[1])
            }
            $RegexShift {
                [void]$LocHash.Add($Matches[1])
                [void]$LocHash.Add($Matches[4])
            }
            $RegexBetween {
                [void]$LocHash.Add($Matches[1])
                [void]$LocHash.Add($Matches[2])
                [void]$LocHash.Add($Matches[3])
            }
        }
    }
    $Locations = @($LocHash)  # enumerate the hashset into an indexable array

    # solve using linear algebra technique
    $Matrix = [Complex[,]]::new($Instructions.Count, $Locations.Count + 1)
    for ($Row = 0; $Row -lt $Instructions.Count; $Row++) {
        switch -Regex ($Instructions[$Row]) {
            $RegexPoint {
                $Matrix[$Row,$Locations.IndexOf($Matches[1])] = 1
                $Matrix[$Row,$Locations.Count] = [Complex]::new(
                    $Matches[2], $Matches[3]
                )
            }
            $RegexShift {
                $Matrix[$Row,$Locations.IndexOf($Matches[1])] = 1
                $Matrix[$Row,$Locations.Count] = [Complex]::new(
                    $Matches[2],$Matches[3]
                )
                $Matrix[$Row,$Locations.IndexOf($Matches[4])] = -1
            }
            $RegexBetween {
                $Matrix[$Row,$Locations.IndexOf($Matches[1])] = 2
                $Matrix[$Row,$Locations.IndexOf($Matches[2])] = -1
                $Matrix[$Row,$Locations.IndexOf($Matches[3])] = -1
            }
        }
    }
    $Result = ConvertTo-RowEchelonForm $Matrix RREF
    $A = $Result.Matrix
    $Pivots = $Result.PivotColumns
    $LCombCol = $Locations.Count
    $PivotRowByColumn = @{}
    for ($Row = 0; $Row -lt $Pivots.Count; $Row++) {
        $Column = $Pivots[$Row]
        if ($Column -lt $LCombCol) {
            $PivotRowByColumn[$Column] = $Row
        }
    }
    if ($PivotRowByColumn.ContainsKey($Locations.IndexOf($Target))) {
        $Goal = $A[
            $PivotRowByColumn[$Locations.IndexOf($Target)],
            $LCombCol
        ]
        return "$Target is at $($Goal.Real),$($Goal.Imaginary)"
    }
    else {
        return "$Target is a free variable"
    }
}

# $Inp = @"
# A is at 10606,13707
# B is +17,-161 from A
# C is -91,+60 from D
# E is at 10379,13888
# G is +0,-0 from H
# SHOVEL is between F and C
# F is at 9960,13817
# D is between E and B
# "@ -split "`r`n"
# $Goal = "SHOVEL"

$Inp = Get-Content .\07input.txt
# $Goal = "SHOVEL"
$Goal = "X"

Get-TargetLocation $Goal $Inp
