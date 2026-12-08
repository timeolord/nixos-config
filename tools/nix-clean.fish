# drop every old generation for root and the user, then dedupe the store
sudo nix-collect-garbage -d
nix-collect-garbage -d
sudo nix-store --optimise
