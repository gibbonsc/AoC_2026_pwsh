<# AoC 2026 Day 7 part 1 #>

class Instr {
    [string] $Location
    [string] $Descr
    Instr([string] $s) { $this.Location = $s }
    [int[]] Resolve() {
        throw "Tried to resolve unparsed instruction $($this.Location)"
    }
}

class Point : Instr {
    [int[]] $Coords
    Point([string]$s, [int]$c1, [int]$c2) : base($s) {
        $this.Coords = $c1, $c2
    }
    [int[]] Resolve() {
        return $this.Coords
    }
}

class Shift : Instr {
    [int[]] $Offsets
    [Instr] $Reference
    Shift([string]$s, [int]$o1, [int]$o2, [Instr]$r): base($s) {
        $this.Offsets = $o1, $o2
        $this.Reference = $r
    }
    [int[]] Resolve() {
        [int[]] $r = $this.Reference.Resolve()
        $r[0] += $this.Offsets[0]
        $r[1] += $this.Offsets[1]
        return $r
    }
}

class Between: Instr {
    [Instr[]] $References
    Between([string]$s, [Instr]$r1, [Instr]$r2) : base($s) {
        $this.References = $r1, $r2
    }
    [int[]] Resolve() {
        [int[]] $r1 = $this.References[0].Resolve()
        [int[]] $r2 = $this.References[1].Resolve()
        [int[]] $r =
            (($r1[0] + $r2[0]) / 2),
            (($r1[1] + $r2[1]) / 2)
        return $r
    }
}

Function Read-Instructions {
    [CmdletBinding()]
    param([string[]]$Instructions)
    $Locations = @{}
    foreach ($i in $Instructions) {
        $tokens = $i -split ' is '
        $InstrObj = [Instr]::new($tokens[0])
        $InstrObj.Descr = $tokens[1]
        $Locations[$tokens[0]] = $InstrObj
    }
    return $Locations
}

Function Convert-Instructions {
    [CmdletBinding()]
    param([hashtable]$Locations)
    $ProcessedLocations = @{}
    $UnprocessedLocations = @{}
    foreach ($k in $Locations.Keys) {
        $UnprocessedLocations[$k] = $Locations[$k]
    }
    # process "at" instructions into [Point] objects
    foreach ($k in $Locations.Keys) {
        $InstrObj = $UnprocessedLocations[$k]
        if ($InstrObj.Descr -match "^at (\d+),(\d+)$") {
            [int[]]$coordinates = $matches[1..2]
            $PointObj = [Point]::new(
                $k,
                $coordinates[0],
                $coordinates[1]
            )
            $PointObj.Descr = $InstrObj.Descr
            $ProcessedLocations[$k] = $PointObj
            $UnprocessedLocations.Remove($k)
        }
    }
    # process as many as can be found of "from" and "between"
    #   instructions into [Shift] and [Between] objects
    do {
        $RemainingLocations = @{}
        foreach ($k in $UnprocessedLocations.Keys) {
            $RemainingLocations[$k] = $UnprocessedLocations[$k]
        }
        foreach ($k in $RemainingLocations.Keys) {
            $InstrObj = $UnprocessedLocations[$k]
            switch -Regex ($InstrObj.Descr) {
                "^([+-]\d+),([+-]\d+) from ([A-Z]+)$" {
                    $r = $Matches[3]
                    if ($r -notin $Locations.Keys) {
                        $UnprocessedLocations.Remove($k); continue
                    }
                    if ($r -notin $ProcessedLocations.Keys) {
                        continue
                    }
                    $RefObj = $ProcessedLocations[$r]
                    [int[]]$offsets = $Matches[1..2]
                    $ShiftObj = [Shift]::new(
                        $k, $offsets[0], $offsets[1], $RefObj
                        )
                    $ShiftObj.Descr = $InstrObj.Descr
                    $ProcessedLocations[$k] = $ShiftObj
                    $UnprocessedLocations.Remove($k)
                    break
                }
                "^between ([A-Z]+) and ([A-Z]+)" {
                    $ref1, $ref2 = $matches[1..2]
                    if ($ref1 -notin $Locations.Keys -or
                        $ref2 -notin $Locations.Keys) {
                        $UnprocessedLocations.Remove($k); continue
                    }
                    if ($ref1 -notin $ProcessedLocations.Keys -or
                        $ref2 -notin $ProcessedLocations.Keys) {
                        continue
                    }
                    $RefObj0 = $ProcessedLocations[$ref1]
                    $RefObj1 = $ProcessedLocations[$ref2]
                    $BetweenObj = [Between]::new(
                        $k, $RefObj0, $RefObj1)
                    $BetweenObj.Descr = $InstrObj.Descr
                    $ProcessedLocations[$k] = $BetweenObj
                    $UnprocessedLocations.Remove($k)
                    break
                }
            }
        }
    } while ($UnprocessedLocations.Count -lt $RemainingLocations.Count)
    return $ProcessedLocations
}

# $Inp = @"
# A is at 10606,13707
# B is +17,-161 from A
# C is -91,+60 from D
# E is at 10379,13888
# G is +0,-0 from H
# SHOVEL is between F and C
# F is at 9960,13817
# D is between E and B
# "@ -split "`r`n"

$Inp = Get-Content .\07input.txt

$s = Convert-Instructions (Read-Instructions $Inp)
$s["SHOVEL"].Resolve() -join ','
