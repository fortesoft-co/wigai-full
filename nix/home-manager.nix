self:
{
  config,
  lib,
  pkgs,
  ...
}:
let
  cfg = config.programs.wigai;
in
{
  options.programs.wigai = {
    enable = lib.mkEnableOption "WigAI, the MCP server extension for Bitwig Studio";

    package = lib.mkOption {
      type = lib.types.package;
      default = self.packages.${pkgs.stdenv.hostPlatform.system}.default;
      defaultText = lib.literalExpression "wigai-full.packages.\${system}.default";
      description = "The WigAI package to install.";
    };

    extensionsDir = lib.mkOption {
      type = lib.types.str;
      default = if pkgs.stdenv.hostPlatform.isDarwin then "Documents/Bitwig Studio/Extensions" else "Bitwig Studio/Extensions";
      defaultText = lib.literalMD "`Bitwig Studio/Extensions` (under `Documents` on macOS)";
      description = "Bitwig's extensions folder, relative to the home directory.";
    };
  };

  config = lib.mkIf cfg.enable {
    home.file."${cfg.extensionsDir}/WigAI.bwextension".source =
      "${cfg.package}/share/bitwig-extensions/WigAI.bwextension";
  };
}
