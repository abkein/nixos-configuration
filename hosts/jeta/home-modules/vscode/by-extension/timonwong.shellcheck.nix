{ pkgs, ... }: {
  shellcheck = {
    enable = true;
    disableVersionCheck = true;
    executablePath = "${pkgs.shellcheck}/bin/shellcheck";
    customArgs = [
      "--extended-analysis=true"
      "--enable=all"
      "--external-sources"
    ];
    run = "onSave";
    enableQuickFix = true;
    # markdownDiagnostics = true;
    runtime = "native";
    # useWorkspaceRootAsCwd = true;
    # maxConcurrentRuns = 5;
    # logLevel="info";
  };
}
