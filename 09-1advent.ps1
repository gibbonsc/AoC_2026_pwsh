<# AoC 2026 Day 9 part 1 #>

$Obstruction = [char]'#'
$Damage = [char]'.'
$Vertical = [char]'|'
$Horizontal = [char]'-'
$BelowRight = [char]'F'
$BelowLeft = [char]'7'
$AboveRight = [char]'L'
$AboveLeft = [char]'J'
$AboveBlockers = $Obstruction, $Horizontal, $AboveRight, $AboveLeft
$LeftBlockers = $Obstruction, $Vertical, $BelowLeft, $AboveLeft
$BelowBlockers = $Obstruction, $Horizontal, $BelowRight, $BelowLeft
$RightBlockers = $Obstruction, $Vertical, $BelowRight, $AboveRight
$AboveConnectors = $Vertical, $BelowRight, $BelowLeft
$LeftConnectors = $Horizontal, $BelowRight, $AboveRight
$BelowConnectors = $Vertical, $AboveRight, $AboveLeft
$RightConnectors = $Horizontal, $AboveLeft, $BelowLeft

Function Trace-DamageRepairTime {
    [CmdletBinding()]
    param([string[]]$Inp)
    [char[][]] $Board = @(
        $Inp | ForEach-Object { , @([char[]]$_) }
    )

    $Rows, $Cols = $Board.Count, $Board[0].Count
    $DamageCount = (
        $Board |
        ForEach-Object { $_ } |
        Where-Object { '.' -eq $_ } |
        Measure-Object -Sum
    ).Sum
    do {
        $PriorCount = $DamageCount
        for ($r = 0; $r -lt $Rows; $r++) {
            for ($c = 0; $c -lt $Cols; $c++) {
                if ($Board[$r][$c] -ne $Damage ) { continue }
                $gAbove = (0 -lt $r) ? $Board[$r - 1][$c] : $Obstruction
                $gLeft  = (0 -lt $c) ? $Board[$r][$c - 1] : $Obstruction
                $gBelow = ($r -lt $Rows - 1) ? $Board[$r + 1][$c] : $Obstruction
                $gRight = ($c -lt $Cols - 1) ? $Board[$r][$c + 1] : $Obstruction
                [void]$null
                if (
                    (
                        $gBelow -in $BelowConnectors -and
                        $gRight -in $RightConnectors
                    ) -or
                    (
                        $gAbove -in $AboveBlockers -and
                        $gLeft -in $LeftBlockers
                    )
                ) {
                    $Board[$r][$c] = $BelowRight
                }
                elseif (
                    (
                        $gBelow -in $BelowConnectors -and
                        $gLeft -in $LeftConnectors
                    ) -or
                    (
                        $gAbove -in $AboveBlockers -and
                        $gRight -in $RightBlockers
                    )
                ) {
                    $Board[$r][$c] = $BelowLeft
                }
                elseif (
                    (
                        $gAbove -in $AboveConnectors -and
                        $gLeft -in $LeftConnectors
                    ) -or
                    (
                        $gBelow -in $BelowBlockers -and
                        $gRight -in $RightBlockers
                    )
                ) {
                    $Board[$r][$c] = $AboveLeft
                }
                elseif (
                    (
                        $gAbove -in $AboveConnectors -and
                        $gRight -in $RightConnectors
                    ) -or
                    (
                        $gBelow -in $BelowBlockers -and
                        $gLeft -in $LeftBlockers
                    )
                ) {
                    $Board[$r][$c] = $AboveRight
                }
                elseif (
                    (
                        $gLeft -in $LeftBlockers -and
                        $gRight -in $RightBlockers
                    ) -or
                    (
                        $gAbove -in $AboveConnectors -and
                        $gBelow -in $BelowConnectors
                    )
                ) {
                    $Board[$r][$c] = $Vertical
                }
                elseif (
                    (
                        $gAbove -in $AboveBlockers -and
                        $gBelow -in $BelowBlockers
                    ) -or
                    (
                        $gLeft -in $LeftConnectors -and
                        $gRight -in $RightConnectors
                    )
                ) {
                    $Board[$r][$c] = $Horizontal
                }

                if ($DebugPreference) {
                    [string[]] $Out = @(
                        $Board | ForEach-Object { -join $_ }
                    ); Write-Debug ""
                    $Out | ForEach-Object { Write-Debug $_ }
                }
            }
        }
        $DamageCount = (
            $Board |
            ForEach-Object { $_ } |
            Where-Object { '.' -eq $_ } |
            Measure-Object -Sum
        ).Sum
    } while ($DamageCount -lt $PriorCount)

    if ($DebugPreference) {
        [string[]] $Out = @(
            $Board | ForEach-Object { -join $_ }
        ); Write-Debug ""
        $Out | ForEach-Object { Write-Debug $_ }
    }

    $BaseTimes = @{
        $Vertical = 2
        $Horizontal = 3
        $BelowRight = 5
        $BelowLeft = 7
        $AboveRight = 11
        $AboveLeft = 13
    }
    $Acc = 0
    for ($r = 0; $r -lt $Rows; $r++) {
        for ($c = 0; $c -lt $Cols; $c++) {
            $t = $Board[$r][$c]
            $BaseTime = $BaseTimes[$t]
            $Multiplier = $c * 1000 + $r + 1
            $Acc += $BaseTime * $Multiplier
        }
    }
    return $Acc
}

# $Inp = @"
# ...#..
# ......
# F...F.
# L..7..
# ......
# ...#..
# "@ -split "`r`n"

# $Inp = @"
# F-7
# |#|
# L-J
# "@ -Split "`r`n"

# $Inp = @"
# ..........
# .|.F..|...
# ..|....-..
# ...L.F-..J
# L...#...-.
# .....-...|
# ..7#L..|..
# |.........
# ..||..-.-.
# ..........
# "@ -Split "`r`n"

$Inp = Get-Content .\09input.txt

Trace-DamageRepairTime $Inp
