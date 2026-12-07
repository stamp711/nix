# Operator SSH keys.
{ lib, ... }:
let
  nucTpmPubkeyFile = ../../hosts/nuc/ssh-tpm-agent/key.pub;
in
{
  flake.lib.sshPubKeys = [
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIG0Zuk/bYRvsX5WypXgY7aopBeoTNjma1rr6Txtp87JS ssh-apricity"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIFhDQobB5yhjhdDeiPaSSZRKDsAtPre68nuuO2tW9bJd herdr-mobile"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAINBrahLXH0kfsiZ9NtYez7DVzyg7cPmEIFhck+wtoRbH moshi"
    "ssh-ed25519 AAAAC3NzaC1lZDI1NTE5AAAAIN3byTKlHXo8dUMEvyB9zRJZjTZPbkZGClfyXF+kOOEh heeler"
    "ecdsa-sha2-nistp256 AAAAE2VjZHNhLXNoYTItbmlzdHAyNTYAAAAIbmlzdHAyNTYAAABBBGPr5N6GvuS5HZsHMbR+oeFD1bvFMrp3ZSO5Sw6YSUWhbWyWWkEokZf/MVwhxqBdqLiEz0LPTAJbVBn4QiHwhss= rex@iPhone"
  ]
  ++ lib.optional (builtins.pathExists nucTpmPubkeyFile) (lib.fileContents nucTpmPubkeyFile);
}
