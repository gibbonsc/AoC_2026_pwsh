<# AoC 2026 Day 3 part 1 #>

Function Find-SquareCount {
    [CmdletBinding()]
    param([Parameter(ValueFromPipeline = $true)][string[]]$Map)
    $Rows = $Map.Count
    $Cols = $Map[0].Length
    $Size = ($Rows -le $Cols) ? $Rows : $Cols
    $SquareCount = 0
    for ($Span = $Size; $Span -gt 1; $Span--) {
        for ($r = 0; $r + $Span - 1 -lt $Rows; $r++) {
            for ($c = 0; $c + $Span - 1 -lt $Cols; $c++) {
                $tl = $Map[$r].Substring($c, 1)
                $tr = $Map[$r].Substring($c + $Span - 1, 1)
                $br = $Map[$r + $Span - 1].Substring($c + $Span - 1, 1)
                $bl = $Map[$r + $Span - 1].Substring($c, 1)
                if ($tl -eq '#' -and $tr -eq '#' -and $br -eq '#' -and $bl -eq '#') {
                    ++$SquareCount
                }
            }
        }
    }
    return $SquareCount
}

$Inp = @"
#...#
.....
.....
.....
#...#
"@ -split "`r`n"
Find-SquareCount $Inp

$Inp = @"
.#..#
.....
.....
.#..#
.....
"@ -split "`r`n"
Find-SquareCount $Inp

$Inp = @"
.....
.....
.##..
.##..
.....
"@ -split "`r`n"
Find-SquareCount $Inp

$Inp = @"
#.###
.##.#
##.##
.#.#.
.##.#
"@ -split "`r`n"
Find-SquareCount $Inp

$Inp = @"
#..#
.##.
.##.
#..#
"@ -split "`r`n"
Find-SquareCount $Inp

$Inp = @"
#...#
.....
..#.#
.....
#.#.#
"@ -split "`r`n"
Find-SquareCount $Inp

$Inp = @"
#...#..
.......
..#...#
.......
#...#..
.......
..#...#
"@ -split "`r`n"
Find-SquareCount $Inp

$Inp = @"
.##..
.##.#
.....
#.##.
..##.
"@ -split "`r`n"
Find-SquareCount $Inp

$Inp = @"
#.#.#
.....
#.#.#
.....
#.#.#
"@ -split "`r`n"
Find-SquareCount $Inp

$Inp = @"
#####
#####
#####
#####
#####
"@ -split "`r`n"
Find-SquareCount $Inp

$Inp = Get-Content .\03input.txt
Find-SquareCount $Inp
