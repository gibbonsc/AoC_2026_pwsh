<# AoC 2026 Day 5 part 1 #>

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
            Id = $Key
            Distance = $Traces[$Key]
        }
    }
    return ($Ordered | Sort-Object -Descending -Property Distance)
}

$Inp = @"
7-8
6-9,8
1-4,6
5-7,6,2
9-2,4
3-1
8-3
"@ -split "`r`n"
# $Inp = Get-Content .\06input.txt

$Conns = Read-Lights $Inp  # connections
# $Conns
$Traces = Trace-Connections $Conns  # trace distances
# Write-Host
# $Traces
$Ids = Complete-Traces $Traces  # sort traces
# $Ids | Format-Table
$Ids[0].Id  # Get an ID with the longest trace
