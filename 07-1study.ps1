. .\ConvertTo-RowEchelonForm.ps1

$m = [System.Numerics.Complex[,]]::new(8,10)
$c1 = [System.Numerics.Complex]::new(1,0)  # coefficient of 1
$cn1 = [System.Numerics.Complex]::new(-1,0)
$c2 = [System.Numerics.Complex]::new(2,0)

# column vectors order: A,B,C,D,E,F,G,H,SHOVEL,linear-combination
# A is at 10606,13707
$m[0,0] = $c1
$m[0,9] = [System.Numerics.Complex]::new(10606,13707)
# B is +17,-161 from A
$m[1,1] = $c1
$m[1,9] = [System.Numerics.Complex]::new(17,-161)
$m[1,0] = $cn1
# C is -91,60 from D
$m[2,2] = $c1
$m[2,3] = $cn1
$m[2,9] = [System.Numerics.Complex]::new(-91,60)
# E is at 10379,13888
$m[3,4] = $c1
$m[3,9] = [System.Numerics.Complex]::new(10379,13888)
# G is +0,-0 from H
$m[4,6] = $c1
$m[4,7] = $cn1
# SHOVEL is between F and C
$m[5,8] = $c2
$m[5,5] = $cn1
$m[5,2] = $cn1
# F is at 9960, 13817
$m[6,5] = $c1
$m[6,9] = [System.Numerics.Complex]::new(9960,13817)
# D is between E and B
$m[7,3] = $c2
$m[7,4] = $cn1
$m[7,1] = $cn1

$r = ConvertTo-RowEchelonForm $m RREF