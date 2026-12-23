function ConvertTo-RowEchelonForm {
    [CmdletBinding()]
    param(
        [Parameter(Mandatory)]
        [System.Numerics.Complex[,]] $Matrix,

        [ValidateSet('REF', 'RREF')]
        [string] $Form = 'RREF',

        [ValidateRange(0, 1)]
        [double] $Tolerance = 1e-12
    )

    # Work on a copy so the caller's matrix is left unchanged.
    $a = [System.Numerics.Complex[,]]::new($Matrix.GetLength(0), $Matrix.GetLength(1))
    [System.Array]::Copy($Matrix, $a, $Matrix.Length)
    $rowCount = $a.GetLength(0)
    $columnCount = $a.GetLength(1)
    $pivotColumns = [System.Collections.Generic.List[int]]::new()
    $pivotRow = 0

    for ($column = 0; $column -lt $columnCount -and $pivotRow -lt $rowCount; $column++) {
        # Partial pivoting chooses the largest magnitude available in this column.
        $bestRow = -1
        $bestMagnitude = $Tolerance
        for ($r = $pivotRow; $r -lt $rowCount; $r++) {
            $magnitude = $a[$r, $column].Magnitude
            if ($magnitude -gt $bestMagnitude) {
                $bestMagnitude = $magnitude
                $bestRow = $r
            }
        }
        if ($bestRow -lt 0) { continue }

        if ($bestRow -ne $pivotRow) {
            for ($c = 0; $c -lt $columnCount; $c++) {
                $temp = $a[$pivotRow, $c]
                $a[$pivotRow, $c] = $a[$bestRow, $c]
                $a[$bestRow, $c] = $temp
            }
        }

        $pivot = $a[$pivotRow, $column]
        if ($Form -eq 'RREF') {
            for ($c = $column; $c -lt $columnCount; $c++) {
                $a[$pivotRow, $c] = $a[$pivotRow, $c] / $pivot
            }
            $a[$pivotRow, $column] = [System.Numerics.Complex]::One
        }

        $startRow = if ($Form -eq 'RREF') { 0 } else { $pivotRow + 1 }
        for ($r = $startRow; $r -lt $rowCount; $r++) {
            if ($r -eq $pivotRow) { continue }
            $factor = if ($Form -eq 'RREF') { $a[$r, $column] } else { $a[$r, $column] / $pivot }
            if ($factor.Magnitude -le $Tolerance) {
                $a[$r, $column] = [System.Numerics.Complex]::Zero
                continue
            }
            for ($c = $column; $c -lt $columnCount; $c++) {
                if ($Form -eq 'RREF') {
                    $a[$r, $c] = $a[$r, $c] - ($factor * $a[$pivotRow, $c])
                } else {
                    $a[$r, $c] = $a[$r, $c] - ($factor * $a[$pivotRow, $c])
                }
            }
            $a[$r, $column] = [System.Numerics.Complex]::Zero
        }

        $pivotColumns.Add($column)
        $pivotRow++
    }

    [pscustomobject]@{
        Matrix       = $a
        Rank         = $pivotColumns.Count
        PivotColumns = [int[]]$pivotColumns.ToArray()
        Form         = $Form
    }
}

<#
Example:
Import-Module Prelude
$inputMatrix = [System.Numerics.Complex[,]]::new(8, 10)
# Fill $inputMatrix[row, column] with [Complex]::new(realPart, imaginaryPart).
$result = ConvertTo-RowEchelonForm -Matrix $inputMatrix -Form RREF
$result.Matrix
$result.Rank
#>
