<# Day 1 part 1
 #  find the three most common items; return their product
#>

#$ItemIds = Get-Content .\01example.txt
$ItemIds = Get-Content .\01input.txt

# My original solution:
<#
$ItemCounts = @{}
foreach ($Id in $ItemIds) {
    $ItemCounts[$Id]++
}
# Write-Output $ItemCounts
$CountTable = @()
foreach ($k in $ItemCounts.Keys) {
    $CountTable += [PSCustomObject]@{Id=[int]$k; Value=[int]$ItemCounts[$k]}
}
$SortedTable = $CountTable | Sort-Object -Property Value
# Write-Output ($SortedTable | Format-Table)
Write-Output ($SortedTable[-1].Id * $SortedTable[-2].Id * $SortedTable[-3].Id)
#>

# then some reddit folks led me to a one-liner to extract the top 3!

$Top3 = [int[]](($ItemIds | Group-Object | Sort-Object -Property Count)[-3..-1]).Name
Write-Output ($Top3[0] * $Top3[1] * $Top3[2])
