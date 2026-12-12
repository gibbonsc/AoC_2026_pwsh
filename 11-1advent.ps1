<# AoC 2026 Day 11 part 1 #>

$RegexPlus = "^acc = acc \+ (-?\d+)( if acc ([><]) (-?\d+))?"
$RegexLess = "^acc = (-?\d+) - acc( if acc ([><]) (-?\d+))?"

Function Invoke-Logistics {
    [CmdletBinding()]
    param([string[]]$Instructions, [long]$Item)
    [long]$Acc = $Item
    foreach ($i in $Instructions) {
        switch -Regex ($i) {
            $RegexPlus {
                if (2 -in $Matches.Keys) {
                    if (($Matches[3] -eq '<' -and $Acc -lt $Matches[4]) -or
                        ($Matches[3] -eq '>' -and $Acc -gt $Matches[4])) {
                        $Acc += $Matches[1]
                    }
                }
                else {
                    $Acc += $Matches[1]
                }
                break
            }
            $RegexLess {
                if (2 -in $Matches.Keys) {
                    if (($Matches[3] -eq '<' -and $Acc -lt $Matches[4]) -or
                        ($Matches[3] -eq '>' -and $Acc -gt $Matches[4])) {
                        $Acc = $Matches[1] - $Acc
                    }
                }
                else {
                    $Acc = $Matches[1] - $Acc
                }
            }
        }
    }
    return $Acc
}

# $Inp = @"
# acc = acc + 48 if acc < 460
# acc = 1538 - acc
# acc = 2109 - acc if acc > 1055
# acc = acc + 513
# acc = acc + -8 if acc > 1554
# acc = 3937 - acc
# acc = 4773 - acc if acc > 2385
# acc = acc + 1 if acc > 2380
# acc = 4765 - acc if acc < 2382
# acc = acc + -1 if acc < 2384
# acc = 4769 - acc if acc < 2385
# acc = acc + -359
# "@ -split "`r`n"

$Inp = Get-Content 11input.txt

Invoke-Logistics $Inp 2026
