{
  pkgs,
  lib,
  config,
  ...
}:

{
  options.wsl.wslConf =
    let
      settingsFormat = pkgs.formats.ini { };
    in
    lib.mkOption {
      description = ''
        Configuration values for /etc/wsl.conf.
        See <https://learn.microsoft.com/en-us/windows/wsl/wsl-config#configuration-settings-for-wslconf> for all options supported by WSL.
      '';

      default = { };

      type = lib.types.submodule {
        freeformType = settingsFormat.type;

        options = {
          automount = {
            enabled = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Automatically mount windows drives under ${config.wsl.wslConf.automount.root}";
            };
            ldconfig = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = ''
                Wether to modify `/etc/ld.so.conf.d/ld.wsl.conf` to load OpenGL drivers provided by the Windows host in `/usr/lib/wsl/lib` with `/sbin/ldconfig`.
                This way of providing OpenGL drivers does not work with NixOS and `wsl.useWindowsDriver` should be used instead.
              '';
            };
            mountFsTab = lib.mkOption {
              type = lib.types.bool;
              default = false;
              description = "Mount entries from /etc/fstab through WSL.";
            };
            root = lib.mkOption {
              type = lib.types.strMatching "^/(.*[^/])?$";
              default = "/mnt";
              description = "The directory under which to mount windows drives.";
            };
            options = lib.mkOption {
              type = lib.types.commas; # comma-separated strings
              default = "metadata,uid=1000,gid=100";
              description = "Comma-separated list of mount options that should be used for mounting windows drives.";
            };
          };
          boot = {
            command = lib.mkOption {
              type = lib.types.str;
              default = "";
              description = "A command to run when the distro is started.";
            };
          };
          interop = {
            enabled = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Support running Windows binaries from the linux shell.";
            };
            appendWindowsPath = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Include the Windows PATH in the PATH variable";
            };
          };
          network = {
            generateHosts = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Generate /etc/hosts through WSL";
            };
            generateResolvConf = lib.mkOption {
              type = lib.types.bool;
              default = true;
              description = "Generate /etc/resolv.conf through WSL";
            };
            hostname = lib.mkOption {
              type = lib.types.str;
              default = config.networking.hostName;
              defaultText = "config.networking.hostName";
              description = "The hostname of the WSL instance";
            };
          };
          user = {
            default = lib.mkOption {
              type = lib.types.str;
              default = "root";
              description = "Which user to start commands in this WSL distro as";
            };
          };
        };
      };
    };

  config = lib.mkIf config.wsl.enable {

    environment.etc."wsl.conf".text = lib.generators.toINI { } (
      lib.filterAttrsRecursive (_: v: v != null && v != "") config.wsl.wslConf
    );

    warnings = lib.optional (
      config.wsl.wslConf.network.generateHosts && config.networking.extraHosts != ""
    ) "networking.extraHosts has no effect if wsl.wslConf.network.generateHosts is true.";

  };

}
