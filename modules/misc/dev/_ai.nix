{ pkgs, ... }:
{
  programs.pi-coding-agent = {
    enable = true;
    mutableSettings = true;
    extraPackages = [ pkgs.nodejs ];
    settings.packages = [ "npm:pi-web-access@0.49.0" ];
    appendSystem = ''
      Read the relevant code first and follow existing project conventions.
      Keep changes focused, avoid unnecessary abstractions, and preserve unrelated work.
      Run relevant checks and report any failures or checks you couldn't run.
      Only commit or push when explicitly requested.

      Prefer gh for GitHub searches, issues, pull requests, and API queries.
      When available, use web_search to find current information and fetch_content
      to verify details against primary sources. Keep private project data out of queries.
    '';
  };
}
