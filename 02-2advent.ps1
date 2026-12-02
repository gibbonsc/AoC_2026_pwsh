<# Day 2 part 2
 #  maximum distance traveled by rearranging waypoints
#>
Function Get-TravelDistance {
    [CmdletBinding()]
    param([Parameter(ValueFromPipeline = $true)][string]$Program)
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
Function Get-GreedyTravelProgram {
    [CmdletBinding()]
    param([Parameter(ValueFromPipeline = $true)][string]$Program)
    $Result = ""
    $g = [char[]]$Program | Group-Object
    foreach ($c in [char[]]"rvbgyo") {
        $Result += ([string]$c * ($g | Where-Object {$_.Name -eq $c}).Count)
    }
    return $Result
}

# "rybryb" | Get-GreedyTravelProgram | Get-TravelDistance
# "vrvbvg" | Get-GreedyTravelProgram | Get-TravelDistance
# "groovyyoyo" | Get-GreedyTravelProgram | Get-TravelDistance
# "roygbvroygbvroygbv" | Get-GreedyTravelProgram | Get-TravelDistance
$Directions = Get-Content .\02input.txt
$Directions | Get-GreedyTravelProgram | Get-TravelDistance
