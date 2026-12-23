$length = 10
$lenArg = $args | ? { $_ -match "-\d+" }
$args = $args | ? { $_ -notmatch "-\d+" }
if($lenArg) { $length = [int]::Parse($lenArg.Substring(1)) }
if($length -lt 0) { $length = 0 }
cat -r "${length}:" $args
