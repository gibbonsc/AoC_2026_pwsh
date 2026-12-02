<# Day 2 part 1
 #  distance traveled by waypoints
#>
Function Get-TravelDistance {
    [CmdletBinding()]
    param([string]$Program)
    $Waypoints = "roygbv"
    $Position = 0
    foreach ($i in [char[]]$Program) {
        $ColorAtPosition = $Waypoints[0]
        $Delta = 6
        if ($i -ne $ColorAtPosition) {
            $Delta = $Waypoints.IndexOf($i)
            $Waypoints =
                $Waypoints.Substring($Delta) + $Waypoints.Substring(0, $Delta)
        }
        $Position += $Delta
    }
    return $Position
}

# $Directions = Get-Content .\02example.txt
# Get-TravelDistance $Directions
# Get-TravelDistance "roygbv"
# Get-TravelDistance "vbgyor"
# Get-TravelDistance "vvvvvv"
$Directions = Get-Content .\02input.txt
Get-TravelDistance $Directions
