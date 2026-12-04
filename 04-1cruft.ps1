<# AoC 2026 Day 4 part 1 #>
<# dead-ends / abandoned experiments #>

# Function Test-Candidate([string]$s, [string]$b ) {
#     $Wildcard = "?"
#     $sLen = $s.Length
#     for ($i = 0; $i -lt $b.Length; $i++) {
#         if ($b.Substring($i, 1) -notin @(
#                 $Wildcard, $s.Substring($i % $sLen, 1))
#         ) {
#             return $false
#         }
#     }
#     return $true
# }

# Function Get-OptimizedCodeCost {
#     [CmdletBinding()]
#     param([string]$Barcode)

#     $BarChars = [char[]]$Barcode
#     $Keyspace = [char[]]"roygbv"
#     $Wild = [char]'?'
#     [char[]]$c = $BarChars[0] -ne $Wild ? @($BarChars[0]) : @([char[]]"r")
#     while (! (Test-Candidate (-join $c) $Barcode)) {
#         for ($i = 0; $i -lt $c.Count; $i++) {
#             if ($BarChars[$i] -eq $c[$i]) {
#                 continue
#             }
#             elsef ($BarChars[$i] -eq $Wild) {
#                 $d = $Keyspace.IndexOf($c[$i]) + 1
#                 if ($d -lt 6) {
#                     $c[$i] = $Keyspace[$d]
#                     continue
#                 }
#             }
#         }
#         [char[]]$c = $BarChars[0] -ne $Wild ? @($BarChars[0]) : @([char[]]"r")
#     }
# }
