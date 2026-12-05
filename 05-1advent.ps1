<# AoC 2026 Day 5 part 1 #>

Function Build-Expression {
    [CmdletBinding()]
    param([string]$Button)
    switch -Regex ($Button) {
        '^\d$' { $A = [int]$Button; $Expr = "`$N * 10 + $A" }
        '^\*\d$' { $A = $Button.TrimStart('*'); $Expr = "`$N * $A" }
        '^/\d$' { $A = $Button.TrimStart('/'); $Expr = "[uint][Math]::Floor(`$N / $A)" }
        '^\d->\d$' { $A, $B = $Button -split '->'; $Expr = "[uint]([string]`$N -replace '$A', '$B')" }
        '^oct$' { $Expr = "[uint][Convert]::ToString(`$N, 8)" }
        '^bksp$' { $Expr = "[uint][Math]::Floor(`$N / 10)" }
        default { throw "Unable to parse: $Button" }
    }
    return $Expr
}

Function Build-ButtonExpressions {
    [CmdletBinding()]
    param([string]$Buttons)
    $ButtList = -split $Buttons
    $ButtList = $ButtList | ForEach-Object { $_.Trim('[', ']') }
    $Exprs = $ButtList | ForEach-Object { Build-Expression $_ }
    return $Exprs
}

Function Find-ButtonTargets {
    [CmdletBinding()]
    param([int]$MaxPressed, [string[]]$Expressions)
    $Found = [System.Collections.Generic.HashSet[uint]]::new()
    $State = 0  # initial state
    [void]$Found.Add(0)  # no buttons pressed
    for ($p = 1; $p -le $MaxPressed; $p++) {
        $NewStates = @()
        foreach ($State in $Found) {
            foreach ($E in $Expressions) {
                # press that button to see what happens
                $N = $State
                $NewStates += , (Invoke-Expression $E)
            }
        }
        # record each new state
        foreach ($State in $NewStates) {
            [void]$Found.Add($State)
        }
        # if ($DebugPreference) {
        #     Write-Debug "After $p presses:"
        #     foreach ($State in $Found) { Write-Debug $State }
        # }
    }
    # add together all the found number states
    $FoundSum = 0
    foreach ($State in $Found) {
        $FoundSum += $State
    }
    return $FoundSum
}

#$Inp = "[9] [*9] [/2] [1->9] [oct] [bksp]"
$Inp = Get-Content .\05input.txt

$Total = Find-ButtonTargets 3 (Build-ButtonExpressions $Inp)
Write-Output $Total
