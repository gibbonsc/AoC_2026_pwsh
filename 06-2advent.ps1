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

Function Find-CenterLight {
    [CmdletBinding()]
    param([string[]]$Inp)
    $Conns = Read-Lights $Inp  # connections
    $Traces = Trace-Connections $Conns  # trace distances
    $Ids = Complete-Traces $Traces  # sort traces
    return $Ids[0]
}

Function Find-GridCoordinates {
    [CmdletBinding()]
    param([string[]]$Inp, [hashtable]$First3Coords, [int]$DeduceCoord)

    $Conns = Read-Lights $Inp  # connections
    # $Conns
    # $Traces = Trace-Connections $Conns  # trace distances
    # Write-Host
    # $Traces
    # $Ids = Complete-Traces $Traces  # sort traces
    # $Ids | Format-Table
    # $CenterId = $Ids[0].Id  # Get an ID with the longest trace
    # $MaxDistance = $Ids[0].Distance

    $GridSize = [Math]::Sqrt($Conns.Count)
    $IdGrid = [string[, ]]::new($GridSize, $GridSize)
    #$GridCenterR = $GridCenterC = ($GridSize - 1) / 2
    #$DistanceToCorner = $MaxDistance
    #$DistanceToEdgeCenter = $MaxDistance / 2

    $CornerIds = $Conns.Keys | Where-Object { 2 -eq $Conns[$_].Count }
    $EdgeIds = $Conns.Keys | Where-Object { 3 -eq $Conns[$_].Count }

    # Assign center
    # $IdGrid[$GridCenterR,$GridCenterC] = $CenterId
    # Assign first corner
    $IdGrid[0, 0] = $CornerIds[0]
    $IdGrid[0, 1] = $Conns[$IdGrid[0, 0]][0]
    $RowDown = $Conns[$IdGrid[0, 0]][1]
    for ($c = 2; $c -lt $GridSize - 1; $c++) {
        $NextId = $Conns[$IdGrid[0, ($c - 1)]] | Where-Object {
            $_ -ne $IdGrid[0, ($c - 2)] -and $_ -in $EdgeIds
        }
        $IdGrid[0, $c] = $NextId
    }
    $IdGrid[0, ($GridSize - 1)] = $Conns[$IdGrid[0, ($GridSize - 2)]] |
    Where-Object { $_ -in $CornerIds }
    for ($r = 1; $r -lt $GridSize - 1; $r++) {
        $IdGrid[$r, 0] = $RowDown
        $IdGrid[$r, 1] = $Conns[$RowDown] | Where-Object {
            $_ -notin $EdgeIds -and $_ -ne $IdGrid[($r - 1), 0] -and
            $_ -in $Conns[$IdGrid[($r - 1), 1]]
        }
        $RowDown = $Conns[$IdGrid[$r, 0]] | Where-Object {
            $_ -ne $IdGrid[($r - 1), 0] -and
            $_ -in (($r -lt $GridSize - 2) ? $EdgeIds : $CornerIds)
        }
        for ($c = 2; $c -lt $GridSize - 1; $c++) {
            $NextId = $Conns[$IdGrid[$r, ($c - 1)]] | Where-Object {
                $_ -ne $IdGrid[($r - 1), ($c - 1)] -and
                $_ -in $Conns[$IdGrid[($r - 1), ($c)]]
            }
            $IdGrid[$r, $c] = $NextId
        }
        $IdGrid[$r, ($GridSize - 1)] =
        $Conns[$IdGrid[$r, ($GridSize - 2)]] |
        Where-Object { $_ -in $EdgeIds -and (
                ($r -lt $GridSize - 2) ?
                ( $_ -ne $IdGrid[($r - 1), ($GridSize - 2)] -and
                $_ -ne $IdGrid[($r - 1), ($GridSize - 1)]) :
                ( $_ -in $Conns[$IdGrid[($r - 1), ($GridSize - 1)]])
            )
        }
    }
    $Last = $GridSize - 1
    $IdGrid[$Last, 0] = $RowDown
    $IdGrid[$Last, 1] = $Conns[$RowDown] | Where-Object {
        $_ -ne $IdGrid[($GridSize - 2), 0]
    }
    for ($c = 2; $c -lt $Last; $c++) {
        $NextId = $Conns[$IdGrid[($GridSize - 2), $c]] | Where-Object {
            $_ -in $EdgeIds -and $_ -ne $IdGrid[($GridSize - 2), ($c + 1)]
        }
        $IdGrid[$Last, $c] = $NextId
    }
    $IdGrid[($GridSize - 1), ($GridSize - 1)] =
    $Conns[$IdGrid[($GridSize - 1), ($GridSize - 2)]] |
    Where-Object { $_ -in $CornerIds }

    $CenterAdjust = (1 - $GridSize)/2
    $GridCoords = @{}
    for ($r = 0; $r -lt $GridSize; $r++) {
        $RowDown = ""
        for ($c = 0; $c -lt $GridSize; $c++) {
            $NextId = $IdGrid[$r, $c]
            $RowDown += ( "{0,5}" -f $NextId )
            $GridCoords[$NextId] = @(($r + $CenterAdjust), ($c + $CenterAdjust))
        }
        Write-Debug $RowDown
    }

    $G12R = $GridCoords["1"][0] - $GridCoords["2"][0]
    $G12C = $GridCoords["1"][1] - $GridCoords["2"][1]
    $G13R = $GridCoords["1"][0] - $GridCoords["3"][0]
    $G13C = $GridCoords["1"][1] - $GridCoords["3"][1]
    $G23R = $GridCoords["2"][0] - $GridCoords["3"][0]
    $G23C = $GridCoords["2"][1] - $GridCoords["3"][1]

    $D12R = $First3Coords[1][0] - $First3Coords[2][0]
    $D12C = $First3Coords[1][1] - $First3Coords[2][1]
    $D13R = $First3Coords[1][0] - $First3Coords[3][0]
    $D13C = $First3Coords[1][1] - $First3Coords[3][1]
    $D23R = $First3Coords[2][0] - $First3Coords[3][0]
    $D23C = $First3Coords[2][1] - $First3Coords[3][1]

    Write-Debug "($G12R,$G12C) ($G13R,$G13C) ($G23R,$G23C)"
    Write-Debug "($D12R,$D12C) ($D13R,$D13C) ($D23R,$D23C)"

    $TargetR, $TargetC = $GridCoords["$DeduceCoord"]
    Write-Debug "Target before transform: ($TargetR,$TargetC)"
    Write-Debug "Center before transform: ($(($GridSize - 1)/2+$CenterAdjust),$(($GridSize - 1)/2+$CenterAdjust))"

    # Check eight symmetries
    if ($G12R -eq $D12R -and $G12C -eq $D12C -and
        $G13R -eq $D13R -and $G13C -eq $D13C -and
        $G23R -eq $D23R -and $G23C -eq $D23C) {
        Write-Debug "e (in situ)"
    }
    elseif (
        $G12R -eq $D12C -and $G12C -eq - $D12R -and
        $G13R -eq $D13C -and $G13C -eq - $D13R -and
        $G23R -eq $D23C -and $G23C -eq - $D23R) {
        Write-Debug "r (right 90 degrees)"
        $DeduceR, $DeduceC = (-$TargetC), $TargetR
        Write-Debug "Target after symmetry: ($DeduceR, $DeduceC)"
        $Id1R, $Id1C = ( - $GridCoords["1"][1]), ( $GridCoords["1"][0] )
        Write-Debug "ID 1 after symmetry: ($Id1R, $Id1C)"
        $Id2R, $Id2C = ( - $GridCoords["2"][1]), ( $GridCoords["2"][0] )
        Write-Debug "ID 2 after symmetry: ($Id2R, $Id2C)"
        $Id3R, $Id3C = ( - $GridCoords["3"][1]), ( $GridCoords["3"][0] )
        Write-Debug "ID 3 after symmetry: ($Id3R, $Id3C)"
        $DeltaR = $First3Coords[1][0] - $Id1R
        $DeltaC = $First3Coords[1][1] - $Id1C
        Write-Debug "Center shift: ($DeltaR,$DeltaC)"
        Write-Debug "ID 1 after shift: ($($Id1R + $DeltaR),$($Id1C + $DeltaC))"
        Write-Debug "ID 2 after shift: ($($Id2R + $DeltaR),$($Id2C + $DeltaC))"
        Write-Debug "ID 3 after shift: ($($Id3R + $DeltaR),$($Id3C + $DeltaC))"
        Write-Debug "Target after shift: ($($DeduceR + $DeltaR),$($DeduceC + $DeltaC))"
        "$($DeduceR + $DeltaR),$($DeduceC + $DeltaC)"
    }
    elseif (
        $G12R -eq - $D12R -and $G12C -eq - $D12C -and
        $G13R -eq - $D13R -and $G13C -eq - $D13C -and
        $G23R -eq - $D23R -and $G23C -eq - $D23C) {
        Write-Debug "a (about-face 180 degrees)"
    }
    elseif (
        $G12R -eq - $D12C -and $G12C -eq $D12R -and
        $G13R -eq - $D13C -and $G13C -eq $D13R -and
        $G23R -eq - $D23C -and $G23C -eq $D23R) {
        Write-Debug "l (left 90 degrees)"
    }
    elseif (
        $G12R -eq $D12C -and $G12C -eq $D12R -and
        $G13R -eq $D13C -and $G13C -eq $D13R -and
        $G23R -eq $D23C -and $G23C -eq $D23R) {
        Write-Debug "\ (flip backslash axis)"
    }
    elseif (
        $G12R -eq $D12R -and $G12C -eq - $D12C -and
        $G13R -eq $D13R -and $G13C -eq - $D13C -and
        $G23R -eq $D23R -and $G23C -eq - $D23C) {
        Write-Debug "| (flip vertical axis)"
    }
    elseif (
        $G12R -eq - $D12C -and $G12C -eq - $D12R -and
        $G13R -eq - $D13C -and $G13C -eq - $D13R -and
        $G23R -eq - $D23C -and $G23C -eq - $D23R) {
        Write-Debug "/ (flip slash axis)"
    }
    elseif (
        $G12R -eq - $D12R -and $G12C -eq $D12C -and
        $G13R -eq - $D13R -and $G13C -eq $D13C -and
        $G23R -eq - $D23R -and $G23C -eq $D23C) {
        Write-Debug "- (flip horizontal axis)"
    }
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
# $First3Coords = @{ 1 = (11, 20); 2 = (10, 22); 3 = (12, 20) }
# $DeduceCoord = 7

# $Inp = Get-Content 06example1.txt
# $First3Coords = @{ 1 = (13, 19); 2 = (12, 18); 3 = (12, 20) }; $DeduceCoord = 0
# $Inp = Get-Content 06example2.txt
# $First3Coords = @{ 1 = (16, 18); 2 = (14, 18); 3 = (13, 14) }; $DeduceCoord = 26
# $Inp = Get-Content 06example3.txt
# $First3Coords = @{ 1 = (16, 25); 2 = (20, 22); 3 = (20, 23) }; $DeduceCoord = 78
# $Inp = Get-Content 06example4.txt
# $First3Coords = @{ 1 = (25, 21); 2 = (22, 25); 3 = (26, 20) }; $DeduceCoord = 99
# $Inp = Get-Content 06example5.txt
# $First3Coords = @{ 1 = (19, 16); 2 = (15, 23); 3 = (13, 17) }; $DeduceCoord = 737

$Inp = Get-Content .\06input.txt
$First3Coords = @{ 1 = (47, 30); 2 = (29, 59); 3 = (56, 35) }
$DeduceCoord = 2026

Find-GridCoordinates $Inp $First3Coords $DeduceCoord -Debug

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
<#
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
#>