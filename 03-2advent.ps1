<# AoC 2026 Day 3 part 2
 #  dreadfully slow O(n^4) algorithm, but it works.
 #  maybe some caching/memoization would help?
 #  maybe some bitwise masking operations?
 #  maybe there's a recursive improvement?
#>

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
                for ($a = 0; $a -lt $Span - 1; $a++) {
                    $cwFromTL = $Map[$r].Substring(
                        $c + $a, 1)
                    $cwFromTR = $Map[$r + $a].Substring(
                        $c + $Span - 1, 1)
                    $cwFromBR = $Map[$r + $Span - 1].Substring(
                        $c + $Span - 1 - $a, 1)
                    $cwFromBL = $Map[$r + $Span - 1 - $a].Substring(
                        $c, 1)
                    if ($cwFromTL -eq '#' -and $cwFromTR -eq '#' -and
                        $cwFromBR -eq '#' -and $cwFromBL -eq '#') {
                        ++$SquareCount
                    }                
                }
            }
        }
    }
    return $SquareCount
}

<#
$Inp = @"
"@ -split "`r`n"
$Inp; Find-SquareCount $Inp  # should be 0

$Inp = @"
###
#.#
###
"@ -split "`r`n"
$Inp; Find-SquareCount $Inp  # should be 2

$Inp = @"
#...#
.....
.....
.....
#...#
"@ -split "`r`n"
$Inp; Find-SquareCount $Inp  # should be 1

$Inp = @"
.#...
....#
.....
#....
...#.
"@ -split "`r`n"
$Inp; Find-SquareCount $Inp  # should be 1

$Inp = @"
..#..
.....
#...#
.....
..#..
"@ -split "`r`n"
$Inp; Find-SquareCount $Inp  # should be 1

$Inp = @"
....#..
.......
#......
.......
......#
.......
..#....
"@ -split "`r`n"
$Inp; Find-SquareCount $Inp  # should be 1

$Inp = @"
#..#..#
.......
.......
#..#..#
.......
.......
#..#..#
"@ -split "`r`n"
$Inp; Find-SquareCount $Inp  # should be 6

$Inp = @"
..#....
....#..
.#....#
...#...
#....#.
..#....
....#..
"@ -split "`r`n"
$Inp; Find-SquareCount $Inp  # should be 6

$Inp = @"
#.###
.##.#
##.##
.#.#.
.##.#
"@ -split "`r`n"
$Inp; Find-SquareCount $Inp  # should be 5

$Inp = @"
#######
#######
#######
#######
#######
#######
#######
"@ -split "`r`n"
$Inp; Find-SquareCount $Inp  # should be 196
#>

$Inp = Get-Content .\03input.txt
Find-SquareCount $Inp
