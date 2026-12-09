<# AoC 2026 Day 5 part 2 #>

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
    param([string[]]$Expressions)
    $Found = [System.Collections.Generic.HashSet[uint]]::new()
    $State = 0
    $FoundCount = 0
    [void]$Found.Add(0)
    $NewFoundCount = 1
    while ($FoundCount -lt $NewFoundCount) {
        $FoundCount = $NewFoundCount
        $NewStates = @()
        foreach ($State in $Found) {
            foreach ($E in $Expressions) {
                # press that button to see what happens
                $N = $State; [void]$N
                $NewState = Invoke-Expression $E
                # button does not change state if exceeds four digits
                if ($NewState -le 9999) {
                    $NewStates += , (Invoke-Expression $E)
                }
            }
        }
        # record each new state
        foreach ($State in $NewStates) {
            [void]$Found.Add($State)
        }
        $NewFoundCount = $Found.Count
        if ($DebugPreference) {
            $p++
            $DebugOut = ""
            foreach ($State in $Found) { $DebugOut += " $State" }
            $DebugOut += " : ($NewFoundCount) numbers after $p presses."
            Write-Debug $DebugOut
        }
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

# $Total = Find-ButtonTargets -Debug (Build-ButtonExpressions $Inp)
$Total = Find-ButtonTargets (Build-ButtonExpressions $Inp)
Write-Output $Total
