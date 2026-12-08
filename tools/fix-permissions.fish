# activation already does this, kept for when the acls get clobbered between rebuilds
sudo setfacl -R -m u:$USER:rwx /etc/nixos
