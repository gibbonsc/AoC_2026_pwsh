<# AoC 2026 Day 5 part 2 #>

Function Read-Lights {
    [CmdletBinding()]
    param([string[]] $Lines)

    # Parse input lines
    $Parsed = @{}
    foreach ($Line in $Lines) {
        $Light, $Conns = $Line -split '-'
        $NearbyLights = $Conns -split ','
        $Parsed[$Light] = $NearbyLights
    }

    # Find the set of all light IDs
    $AllLights = [System.Collections.Generic.HashSet[string]]::new()
    foreach ($Light in $Parsed.Keys) {
        [void]$AllLights.Add($Light)
        foreach ($NearbyLight in $Parsed[$Light]) {
            [void]$AllLights.Add($NearbyLight)
        }
    }

    # Find the neighbor light IDs of every light ID
    $Connections = @{}
    foreach ($Node in $AllLights) {
        $Connections[$Node] = @()
    }
    foreach ($Node in $AllLights) {
        foreach ($Conn in $Parsed[$Node]) {
            $Connections[$Node] += , $Conn
            $Connections[$Conn] += , $Node
        }
    }
    return $Connections
}

Function Trace-Connections {
    [CmdletBinding()]
    param([hashtable]$Connections)
    $Distances = @{}

    # find corners
    $Nodes = $Connections.Keys |
    Where-Object { $Connections.$_.Count -eq 2 }
    foreach ($Node in $Nodes) {
        $Distances[$Node] = 0
    }

    # trace shortest distances from each corner to each light
    $DistanceTraveled = 0
    $NodesVisited = $Distances.Count
    while ($NodesVisited -lt $Connections.Count) {
        $Visited = @()
        foreach ($Node in $Distances.Keys) {
            $Visited += , $Node
        }
        foreach ($Node in $Visited) {
            foreach ($Neighbor in $Connections[$Node]) {
                if ($Neighbor -notin $Visited) {
                    $Distances[$Neighbor] = $DistanceTraveled + 1
                }
            }
        }
        $DistanceTraveled++
        $NodesVisited = $Distances.Count
    }
    return $Distances
}

Function Complete-Traces {
    [CmdletBinding()]
    param([hashtable]$Traces)

    # sort the light IDs by their distances from a corner
    $Ordered = @()
    foreach ($Key in $Traces.Keys) {
        $Ordered += [PSCustomObject]@{
            Id       = $Key
            Distance = $Traces[$Key]
        }
    }
    return ($Ordered | Sort-Object -Descending -Property Distance)
}

# $Inp = @"
# 7-8
# 6-9,8
# 1-4,6
# 5-7,6,2
# 9-2,4
# 3-1
# 8-3
# "@ -split "`r`n"
# $First3Coords = @{1=(11,20); 2=(10,22); 3=(12,20)}
# $DeduceCoord = 7

$Inp = Get-Content .\06input.txt
$First3Coords = @{1 = (47, 30); 2 = (29, 59); 3 = (56, 35) }
$DeduceCoord = 2026

$Conns = Read-Lights $Inp  # connections
# $Conns
$Traces = Trace-Connections $Conns  # trace distances
# Write-Host
# $Traces
$Ids = Complete-Traces $Traces  # sort traces
# $Ids | Format-Table
#$CenterId = $Ids[0].Id  # Get an ID with the longest trace
$MaxDistance = $Ids[0].Distance

<#
# To find the coordinates of the center element:
# Distance from the center to itself: 0
# Distance from elements 1, 2, and 3 to center light: measured by finding
#   difference between distance of element from corner
#   and distance of center from corner
# Formula for distance di between coordinates (r, c) and (ri, ci):
#   di = | r - ri | + | c - ci |
# Coordinates and distances of three given elements (i in 1,2,3) give a
#   system of three such "piecewise linear" equations in two variables.
# I used the following code to try to find the coordinates of the center
#   light by looking for and checking solutions in the linear equations
#   di = sri * ( r - ri ) + sci * ( c - ci )
#   where sri and sci are signs, either -1 or 1.
# For the 3-by-3 light example, it found solutions (10,20) and (11,21).
#   Only (11,21) satisfies (r - ri) <= 1, (c - ci) <= 1;
#   (10,20) can't be center because r - r3 = 2 and c - c2 = 2.
# for my assigned 41-by-41 puzzle input, it found two solutions,
#   neither one of which satisfies (r - ri) <= 20, (c - ci) <= 20
#   for each i in 1,2,3.
#>
#$SquareConstraint = ([Math]::Sqrt($Conns.Count) - 1) / 2
$First3Dists = @{}
for ($i = 1; $i -le 3; $i++) {
    $d = $Ids | Where-Object { $_.Id -eq "$i" }
    $First3Dists["$i"] = $MaxDistance - $d.Distance
}
$Signs = -1, 1
$r1, $c1 = $First3Coords[1]
$r2, $c2 = $First3Coords[2]
$r3, $c3 = $First3Coords[3]
$d1 = $First3Dists["1"]
$d2 = $First3Dists["2"]
$d3 = $First3Dists["3"]
foreach ($sr1 in $Signs) {
    foreach ($sc1 in $Signs) {
        foreach ($sr2 in $Signs) {
            foreach ($sc2 in $signs) {
                $det = $sr1 * $sc2 - $sc1 * $sr2
                if ($det -eq 0) { continue }
                foreach ($sr3 in $Signs) {
                    foreach ($sc3 in $signs) {
                        $f1 = $d1 + $sr1 * $r1 + $sc1 * $c1
                        $f2 = $d2 + $sr2 * $r2 + $sc2 * $c2
                        $f3 = $d3 + $sr3 * $r3 + $sc3 * $c3

                        # Cramer's rule
                        $r = (
                            $f1 * $sc2 - $sc1 * $f2
                        ) / $det
                        $c = (
                            $sr1 * $f2 - $f1 * $sr2
                        ) / $det

                        if ($sr3 * $r + $sc3 * $c -eq $f3) {
                            Write-Output "Trying: ($r, $c)"
                            $OrthogonalDeltas = @{
                                "r1" = [Math]::abs($r - $r1)
                                "r2" = [Math]::abs($r - $r2)
                                "r3" = [Math]::abs($r - $r3)
                                "c1" = [Math]::abs($c - $c1)
                                "c2" = [Math]::abs($c - $c2)
                                "c3" = [Math]::abs($c - $c3)
                            }
                            if (
                                $OrthogonalDeltas["r1"] + $OrthogonalDeltas["c1"] -eq $d1 -and
                                $OrthogonalDeltas["r2"] + $OrthogonalDeltas["c2"] -eq $d2 -and
                                $OrthogonalDeltas["r3"] + $OrthogonalDeltas["c3"] -eq $d3
                            ) {
                                Write-Output (" " * 7 + "($r, $c) Passed")
                                $Deltas = " " * 7 + "$($OrthogonalDeltas["r1"])" +
                                    " $($OrthogonalDeltas["r2"])" +
                                    " $($OrthogonalDeltas["r3"])" +
                                    " $($OrthogonalDeltas["c1"])" +
                                    " $($OrthogonalDeltas["c2"])" +
                                    " $($OrthogonalDeltas["c3"])"
                                Write-Output $Deltas
                            }
                        }
                    }
                }
            }
        }
    }
}

# $TargetCornerTrace = $Ids | Where-Object { $_.Id -eq "$DeduceCooord" }
# $TargetDist = $MaxDistance - $TargetCornerTrace.Distance
