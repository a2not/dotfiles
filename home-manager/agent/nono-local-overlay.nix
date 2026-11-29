{config, ...}: let
  # sops placeholder: the real hostname is resolved at activation, never here.
  gheHost = config.sops.placeholder."work/git/hostname";
  overlay = {
    meta.name = "local-overlay";

    # Capture runs in the supervisor, keeping gh's config and the token outside
    # the sandbox; gh itself only ever sees a proxy phantom.
    credential_capture = {
      github_token = {
        command = ["gh" "auth" "token" "--hostname" "github.com"];
        timeout_secs = 5;
        cache_ttl_secs = 900;
        cache_path_regex = "^/(?:repos/|orgs/)?([^/]+)";
      };
      ghe_token = {
        command = ["gh" "auth" "token" "--hostname" gheHost];
        timeout_secs = 5;
        cache_ttl_secs = 900;
      };
    };

    command_policies = {
      credentials = {
        github-api = {
          type = "proxy";
          upstream = "https://api.github.com";
          credential_key = "cmd://github_token";
          env_var = "GH_TOKEN";
          inject_header = "Authorization";
          credential_format = "token {}";
        };
        ghe-api = {
          type = "proxy";
          upstream = "https://${gheHost}";
          credential_key = "cmd://ghe_token";
          env_var = "GH_ENTERPRISE_TOKEN";
          inject_header = "Authorization";
          credential_format = "token {}";
        };
      };

      commands.gh.from.session.sandbox.credentials = [
        {
          name = "github-api";
          endpoint_policy = {
            default = "deny";
            allow = [
              {
                method = "GET";
                path = "/**";
              }
              {
                method = "POST";
                path = "/graphql";
              }
            ];
          };
        }
        {
          name = "ghe-api";
          endpoint_policy = {
            default = "deny";
            allow = [
              {
                method = "GET";
                path = "/**";
              }
              {
                method = "POST";
                path = "/api/graphql";
              }
            ];
          };
        }
      ];
    };
  };
in {
  sops.secrets."work/git/hostname" = {};
  # Rendered at activation so the hostname stays out of the committed profile.
  sops.templates.nono-local-overlay = {
    path = "${config.xdg.configHome}/nono/profiles/local-overlay.json";
    mode = "0400";
    content = builtins.toJSON overlay;
  };
}
