# compile an ocaml script in a fresh temp dir and run it, the rest of the arguments go to the script
set -l dir (mktemp -d); or exit
cp $argv[1] $dir/script.ml
and ocamlopt -I +str -I +unix str.cmxa unix.cmxa $dir/script.ml -o $dir/script
and exec $dir/script $argv[2..]
