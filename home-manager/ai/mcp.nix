{ ... }:

{
  programs.mcp = {
    enable = true;

    servers = {
      cloudflare = {
        type = "http";
        url = "https://mcp.cloudflare.com/mcp";
      };

      linear = {
        type = "http";
        url = "https://mcp.linear.app/mcp";
      };

      context7 = {
        command = "bunx";
        args = [
          "@upstash/context7-mcp@4.9.15"
        ];
      };

      xcodebuild = {
        command = "bunx";
        args = [
          "mobilebuildmcp@2.7.1"
          "mcp"
        ];
      };

      nixos = {
        command = "uvx";
        args = [
          "mcp-nixos@3.2.0"
        ];
      };

      opentofu = {
        command = "bunx";
        args = [
          "@opentofu/opentofu-mcp-server@0.1.5"
        ];
      };
    };
  };
}
