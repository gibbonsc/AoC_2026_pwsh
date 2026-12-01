<# Day 1 part 1
 #  find the three most common items; return their product
#>

#$ItemIds = Get-Content .\01example.txt
$ItemIds = Get-Content .\01input.txt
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
