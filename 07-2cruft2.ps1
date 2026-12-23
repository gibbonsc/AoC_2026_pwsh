<# AoC 2026 Day 7 part 2 #>

$RegexPoint = "^([A-Z]+) is at (\d+),(\d+)$"
$RegexShift = "^([A-Z]+) is ([+-]?\d+),([+-]?\d+) from ([A-Z]+)$"
$RegexBetween = "^([A-Z]+) is between ([A-Z]+) and ([A-Z]+)$"

Function Read-Instructions {
    [CmdletBinding()]
    param([string[]]$Instructions)
    $LocationInstructions = @{}
    $Arcs = @{}
    # to start, hash each given instruction
    foreach ($i in $Instructions) {
        $tokens = $i -split ' is '
        $LocationInstructions[$tokens[0]] = , $i
    }
    # append shift/between instructions to their arguments
    # and build a relationship arc hash
    foreach ($i in $Instructions) {
        switch -Regex ($i) {
            $RegexPoint {
                $Arcs[$Matches[1]] += , "$($Matches[2]),$($Matches[3])"
            }
            $RegexShift {
                $LocationInstructions[$Matches[4]] += , $i
                $Arcs[$Matches[1]] += , $Matches[4]
                $Arcs[$Matches[4]] += , $Matches[1]
                break
            }
            $RegexBetween {
                $LocationInstructions[$Matches[2]] += , $i
                $LocationInstructions[$Matches[3]] += , $i
                $Arcs[$Matches[1]] += , $Matches[2], $Matches[3]
                $Arcs[$Matches[2]] += , $Matches[1], $Matches[3]
                $Arcs[$Matches[3]] += , $Matches[1], $Matches[3]
            }
        }
    }
    # look for collinear locations among "between" instructions
    $CollinearFoursomes = @()
    for ($i = 0; $i -lt $Instructions.Count - 1; $i++) {
        if ($Instructions[$i] -match $RegexBetween) {
            $iMid, $iFlankA, $iFlankB = $Matches[1..3]
            for ($j = $i + 1; $j -lt $Instructions.Count; $j++) {
                if ($Instructions[$j] -match $RegexBetween) {
                    $jMid, $JFlankA, $JFlankB = $Matches[1..3]
                    if ($iMid -eq $jMid -and $iFlankA -eq $jFlankA) {
                        # coincident locations
                        $CollinearFoursomes += , @($iFlankB, $jFlankB)
                    }
                    elseif ($iMid -eq $jMid -and $iFlankB -eq $jFlankB) {
                        # coincident locations
                        $CollinearFoursomes += , @($iFlankA, $jFlankA)
                    }
                    elseif ($iFlankA -eq $JFlankA -and $iFlankB -eq $JFlankB) {
                        $CollinearFoursomes += , @($iMid, $jMid)
                    }
                    elseIf ($iMid -eq $jFlankA -and $jMid -eq $iFlankB) {
                        $CollinearFoursomes += , @($iFlankA, $iMid, $jMid, $jFlankB)
                    }
                    elseif ($iMid -eq $jFlankB -and $jMid -eq $iFlankA) {
                        $CollinearFoursomes += , @($jFlankA, $jMid, $iMid, $iFlankB)
                    }
                    elseif ($jMid -eq $iFlankB -and $iFlankA -eq $jFlankA) {
                        $CollinearFoursomes += , @($iFlankA, $iMid, $jMid, "", $jFlankB)
                    }
                }

            }
        }
    }
    return [PSCustomObject]@{
        "LocationInstructions" = $LocationInstructions
        "Arcs"                 = $Arcs
        "CollinearFoursomes"   = $CollinearFoursomes
    }
}

Function Get-GoalLocation {
    [CmdletBinding()]
    param(
        [string]$Goal,
        [string[]]$Instructions
    )
    Function Recurse($Goal) {

    }
    $R = Read-Instructions $Instructions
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
# Measure-TargetLocation $Goal $Ops -Debug
