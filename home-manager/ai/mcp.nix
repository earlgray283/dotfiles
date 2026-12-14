{ ... }:

{
  programs.mcp = {
    enable = true;

    servers = {
      github = {
        type = "http";
        url = "https://api.githubcopilot.com/mcp";
        headers = {
          Authorization = "Bearer {env:API_KEY_GITHUB}";
        };
      };
    };
  };
}
