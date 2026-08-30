{ ... }:

{
  virtualisation.virtualbox.host.enable = true;

  users.users.smoo.extraGroups = [ "vboxusers" ];
}
