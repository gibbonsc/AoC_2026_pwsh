Function Trace-Index {
    [CmdletBinding()]
    param([string]$Offset, [long]$Index)
    if ($Index -lt $Offset) {
        return "$($Index)"
    }
    else {
        $AdjIndex = $Index - $Seed.Length + 1
        $SrcL = [Math]::Ceiling(([Math]::Sqrt(1 + $AdjIndex * 8) - 1) / 2) - 1
        $SrcU = $SrcL * 2
        $Tri = ($SrcL * $SrcL + $SrcL) / 2
        $CopySrcL = $Tri + $Offset
        $CopySrcU = $Tri + $SrcL + $Offset
        return "$($SrcL), $($SrcU), $($CopySrcL), $($CopySrcU)"
    }
}