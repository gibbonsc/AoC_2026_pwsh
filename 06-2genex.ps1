Function Invoke-ShuffleInPlace {
    param([object[]]$Array)
    $Prng = [Random]::new()
    for($i = $Array.Length - 1; $i -gt 0; $i--) {
        $j = $Prng.Next($i + 1)
        $Array[$i], $Array[$j] = $Array[$j], $Array[$i]
    }
}

Function Out-LightLinks {
    [CmdletBinding()]
    param([int]$N, [int]$Target)
    $Size = $N * 2 + 1
    if (1 -le $Target -and $Target -le ($Size - 1)) {
        throw "Target must not be between 1 and $($Size - 1)"
    }

    $First3 = @{1=$null;2=$null;3=$null}
    # Make a (2*N + 1) by (2*N + 1) grid
    $Nodes = 1..($Size * $Size - 1) + , $Target; Invoke-ShuffleInPlace $Nodes
    for ($r = 0; $r -lt $Size; $r++) {
        $Line = ""
        for ($c = 0; $c -lt $Size; $c++) {
            $Id = $Nodes[$r * $Size + $c]
            $Line += ("{0,5}" -f $Id)
            if ($Id -in (1..3)) {
                $First3[$Id] = @($r, $c)
            }
        }
        Write-Debug $Line
    }

    $Edges = @()
    # Enumerate all horizontal links...
    for ($r = 0; $r -lt $Size; $r++) {
        for ($c = 1; $c -lt $Size; $c++) {
            $RightIndex = $r * $Size + $c
            $LeftIndex = $RightIndex - 1
            $Edges += , @($Nodes[$LeftIndex], $Nodes[$RightIndex])
        }
    }
    #  ...and verticals
    for ($r = 1; $r -lt $Size; $r++) {
        for ($c = 0; $c -lt $Size; $c++) {
            $BelowIndex = $r * $Size + $c
            $AboveIndex = $BelowIndex - $Size
            $Edges += , @($Nodes[$AboveIndex], $Nodes[$BelowIndex])
        }
    }
    Invoke-ShuffleInPlace $Edges
    $AnchoredEdges = @{}
    $Lines = @()
    foreach ($Edge in $Edges) {
        if ($Edge[1] -ne $Target -and $true, $false | Get-Random) {
            $Edge[0], $Edge[1] = $Edge[1], $Edge[0]
        }
        $AnchoredEdges[$Edge[0]] += , $Edge[1]
    }
    foreach ($k in $AnchoredEdges.Keys) {
        $Lines += , "$k-$($AnchoredEdges[$k] -join ',')"
    }
    Invoke-ShuffleInPlace $Lines
    Write-Output $Lines
    $Transform = @(
        (Get-Random -Minimum 10 -Maximum 21),
        (Get-Random -Minimum 10 -Maximum 21)
    )
    $First3[1][0] += $Transform[0]
    $First3[1][1] += $Transform[1]
    $First3[2][0] += $Transform[0]
    $First3[2][1] += $Transform[1]
    $First3[3][0] += $Transform[0]
    $First3[3][1] += $Transform[1]
    foreach ($Id in ($First3.Keys | Sort-Object)) {
        Write-Debug "$Id : ($($First3[$Id] -join ','))"
    }
}
# For a 3-by-3 grid:
# Out-LightLinks 1 0 -Debug
# For a 5-by-5 grid:
# Out-LightLinks 2 26 -Debug
# For a 7-by-7 grid:
# Out-LightLinks 3 78 -Debug
