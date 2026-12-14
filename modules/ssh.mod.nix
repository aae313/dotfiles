_: {
  flake.nixosModules.ssh = {
    programs.ssh = {
      startAgent = true;
      extraConfig = "AddKeysToAgent yes";
    };

    services.gnome.gcr-ssh-agent.enable = false;

    services.openssh.enable = false;
  };
}
