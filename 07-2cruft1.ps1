<# AoC 2026 Day 7 part 2 #>

$RegexPoint = "^([A-Z]+) is at (\d+),(\d+)$"
$RegexShift = "^([A-Z]+) is ([+-]?\d+),([+-]?\d+) from ([A-Z]+)$"
$RegexBetween = "^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$"
$RegexDistanceAgain = "^([A-Z]+) is distance to ([A-Z]+) again to ([A-Z]+)$"

Function ConvertFrom-ShiftInstruction {
    # Convert parsed "shift" to its inverse
    [CmdletBinding()]
    param([string]$Instruction)
    [void]($Instruction -match $RegexShift)
    return @("$($Matches[4])",
    "$($Matches[4]) is $(-[int]$Matches[2]),$(-[int]$Matches[3]) from $($Matches[1])")
}

Function ConvertFrom-BetweenInstruction {
    # Convert parsed "between" to two "distance...again" instructions
    [CmdletBinding()]
    param([string]$Instruction)
    [void]($Instruction -match $RegexBetween)
    return @(
        @("$($Matches[2])",
        "$($Matches[2]) is distance to $($Matches[1]) again to $($Matches[3])"),
        @("$($Matches[3])",
        "$($Matches[3]) is distance to $($Matches[1]) again to $($Matches[2])")
    )
}

Function Read-Instructions {
    [CmdletBinding()]
    param([string[]]$Instructions)
    $LocationInstructions = @{}
    # first, just hash the given instructions so they wll be encountered first
    foreach ($i in $Instructions) {
        $tokens = $i -split ' is '
        $LocationInstructions[$tokens[0]] = , $i
    }
    # start again, but this time append derived instructions
    foreach ($i in $Instructions) {
        $tokens = $i -split ' is '
        switch -Regex ($i) {
            $RegexShift {
                $Inverse = ConvertFrom-ShiftInstruction $i
                $LocationInstructions[$Inverse[0]] += , $Inverse[1]
                break
            }
            $RegexBetween {
                $Collinears = ConvertFrom-BetweenInstruction $i
                $LocationInstructions[$Collinears[0][0]] += , $Collinears[0][1]
                $LocationInstructions[$Collinears[1][0]] += , $Collinears[1][1]
                break
            }
        }
    }

    return $LocationInstructions
}

# Function Search-CollinearInstructions {
#     [CmdletBinding()]
#     param([hashtable]$LocationInstructions)
# }

Function Measure-TargetLocation {
    [CmdletBinding()]
    param([string]$Target, [hashtable]$LocationInstructions)
    $ProcessedLocations = @{}
    $UnprocessedLocations = @{}
    # first, process known points' coordinates
    foreach ($k in $LocationInstructions.Keys) {
        if ($LocationInstructions[$k][0] -match $RegexPoint) {
            [int[]]$coordinates = $matches[2..3]
            $ProcessedLocations[$k] = $coordinates
        }
        else {
            $UnprocessedLocations[$k] = $LocationInstructions[$k]
        }
    }
    # keep deriving additional known points
    do {
        $RemainingLocations = @{}
        foreach ($k in $UnprocessedLocations.Keys) {
            $RemainingLocations[$k] = $UnprocessedLocations[$k]
        }
        foreach ($k in $RemainingLocations.Keys) {
            foreach ($i in $RemainingLocations[$k]) {
                switch -Regex ($i) {
                    $RegexShift {
                        $r = $Matches[4]
                        if ($r -notin $ProcessedLocations.Keys) {
                            continue
                        }
                        $RefCoord = $ProcessedLocations[$r]
                        [int[]]$Offsets = $Matches[2..3]
                        $Coordinates =
                            ($RefCoord[0] + $Offsets[0]),
                            ($RefCoord[1] + $Offsets[1])
                        $ProcessedLocations[$k] = $Coordinates
                        Write-Debug ("{0,8} $($Coordinates[0]),$($Coordinates[1])" -f $k)
                        $UnprocessedLocations.Remove($k)
                        break
                    }
                    $RegexBetween {
                        $ref1, $ref2 = $matches[2..3]
                        if ($ref1 -notin $ProcessedLocations.Keys -or
                            $ref2 -notin $ProcessedLocations.Keys) {
                            continue
                        }
                        $RefCoord0 = $ProcessedLocations[$ref1]
                        $RefCoord1 = $ProcessedLocations[$ref2]
                        $Coordinates =
                            (($RefCoord0[0] + $RefCoord1[0]) / 2),
                            (($RefCoord0[1] + $RefCoord1[1]) / 2)
                        $ProcessedLocations[$k] = $Coordinates
                        Write-Debug ("{0,8} $($Coordinates[0]),$($Coordinates[1])" -f $k)
                        $UnprocessedLocations.Remove($k)
                        break
                    }
                    $RegexDistanceAgain {
                        $ref1, $ref2 = $matches[2..3]
                        if ($ref1 -notin $ProcessedLocations.Keys -or
                            $ref2 -notin $ProcessedLocations.Keys) {
                            continue
                        }
                        $RefCoord0 = $ProcessedLocations[$ref1]
                        $RefCoord1 = $ProcessedLocations[$ref2]
                        $Coordinates =
                        ($RefCoord1[0] - 2 * $RefCoord0[0]),
                        ($RefCoord1[1] - 2 * $RefCoord0[1])
                        $ProcessedLocations[$k] = $Coordinates
                        Write-Debug ("{0,8} $($Coordinates[0]),$($Coordinates[1])" -f $k)
                        $UnprocessedLocations.Remove($k)
                        break
                    }
                    default {
                        throw "unable to process instruction: $i"
                    }
                }
            }
        }
        if ($DebugPreference) {
            Write-Debug ("$($ProcessedLocations.Count) processed locations,")
            Write-Debug ("$($UnprocessedLocations.Count) unprocessed.")
        }
    } while ($Target -notin $ProcessedLocations.Keys -and
        $UnprocessedLocations.Count -lt $RemainingLocations.Count)
    if ($Target -in $ProcessedLocations.Keys) {
        return $ProcessedLocations[$Target]
    }
    else {
        throw "Unable to find $Target"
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
$Goal = "X"

$Ops = Read-Instructions $Inp
Measure-TargetLocation $Goal $Ops -Debug
