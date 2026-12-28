{
  lib,
  shell-tools,
  root-overlaidPythonPackages ? [ ],
}:
# TODO: Errorprone: Implement scoped ctx (attrs), not the heap it is
rec {
  emptyShell = shell-tools.makeShell { };
  # root,
  # repoName,
  baseShell = shell-tools.makeShell (
    finalContext:
    with finalContext;
    let
      workspaceFile = shellPkgs.writers.writeJSON "${repoName}.code-workspace" {
        folders = [
          {
            name = repoName;
            path = root;
          }
        ]
        ++ workspaceFolders;
        settings = vscodeSettings;
      };
    in
    {
      vscodeDir = "${root}/.vscode";
      workspaceFileLoc = "${vscodeDir}/${repoName}.code-workspace";
      workspaceFolders = [ ];

      lineLength = 120;

      shellArgs.env.BETTER_CODE_VSCODE_WORKSPACE_FILE = workspaceFileLoc;

      shellHook = [
        "mkdir -p '${vscodeDir}'"
        "cd '${root}'"
        "cat '${workspaceFile}' > '${workspaceFileLoc}'"
      ];
    }
  );

  # root,
  # repoName,
  # cmakeSourceDirectory ? root,
  # cppcheckSuppressions ? "",
  mkCppShell = baseShell.extend (
    finalContext:
    with finalContext;
    let
      cppcheckSupprPlain = shellPkgs.writeText "${repoName}-cppcheck_suppressions" (
        lib.concatStringsSep "\n" cppcheckSuppressions
      );
      llvm = shellPkgs.llvmPackages_22;
    in
    {
      inherit llvm;
      stdenv = llvm.stdenv;
      cpp-standard = "c++23";

      clang-tidy-bin = "${llvm.clang-tools}/bin/clang-tidy";
      cppcheckBuildDir = vscodeDir + "/.cppcheck";
      cppcheckSupprPlainLoc = vscodeDir + "/cppcheck_suppressions";

      cppcheckSuppressions = [ ];
      cmakeSourceDirectory = root;
      buildPath = root + "/build";

      shellArgs = {
        packages =
          [ ]
          ++ (with shellPkgs; [
            # Prefer the tools that supply Nix's standard-library include paths.
            llvm.clang-tools
            cmake
            ninja
            pkg-config

            # flawfinder
            cppcheck
            cpplint
          ]);
      };

      vscodeSettings = {
        "cmake.sourceDirectory" = cmakeSourceDirectory;
        "cmake.buildDirectory" = "${buildPath}";

        "C_Cpp.default.cppStandard" = cpp-standard;
        "C_Cpp.codeAnalysis.clangTidy.path" = clang-tidy-bin;
        # Preserve compiler flags such as -fopenmp when running clang-tidy.
        "C_Cpp.default.compileCommands" = [ "${buildPath}/compile_commands.json" ];
        "C_Cpp.codeAnalysis.clangTidy.useBuildPath" = true;
        "C_Cpp.default.cStandard" = "c23";
        "C_Cpp.default.intelliSenseMode" = "linux-clang-x64";
        "C_Cpp.clang_format_path" = "${llvm.clang-tools}/bin/clang-format";

        "cpplint.cpplintPath" = "${shellPkgs.cpplint}/bin/cpplint";
        "cpplint.lineLength" = lineLength;
        "cpplint.verbose" = 0;

        "clangd.enable" = true;
        "clangd.path" = "${llvm.clang-tools}/bin/clangd";

        "c-cpp-flylint.standard" = [ cpp-standard ];
        "c-cpp-flylint.clang.executable" = "${llvm.clang}/bin/clang++";
        "c-cpp-flylint.cppcheck.extraArgs" = [
          "--check-level=exhaustive"
          "--cppcheck-build-dir=${cppcheckBuildDir}"
          "--suppressions-list=${cppcheckSupprPlainLoc}"
          "--enable=all"
        ];
        "c-cpp-flylint.flawfinder.enable" = false;

        "c-cpp-linter.clangTidy.path" = clang-tidy-bin;
        "c-cpp-linter.compiler.path" = "${llvm.clang}/bin/clang++";
        "c-cpp-linter.cppCheck.path" = "${shellPkgs.cppcheck}/bin/cppcheck";
        "c-cpp-linter.cppCheck.additionalFlags" = [
          "--std=${cpp-standard}"
          "--platform=unix64"
          "--force"
          "--check-level=exhaustive"
          "--cppcheck-build-dir=${cppcheckBuildDir}"
          "--inline-suppr"
          "--suppressions-list=${cppcheckSupprPlainLoc}"
          "--enable=all"
          "--verbose"
        ];

        "clang-tidy.buildPath" = buildPath;
        "clang-tidy.executable" = clang-tidy-bin;

        "cppcheck-official.path" = "${shellPkgs.cppcheck}/bin/cppcheck";
        "cppcheck-official.arguments" =
          "--safety --platform=unix64 --force --check-level=exhaustive --cppcheck-build-dir=${cppcheckBuildDir} --suppressions-list=${cppcheckSupprPlainLoc} --verbose --project=${buildPath}/compile_commands.cppcheck.json";
      };

      shellHook = [
        "mkdir -p '${cppcheckBuildDir}'"
        "cat '${cppcheckSupprPlain}' > '${cppcheckSupprPlainLoc}'"
      ];
    }
  );

  pythonPackageSets = {
    basic = (
      ps: with ps; [
        numpy
        pandas
        pandas-stubs
        scipy
        scipy-stubs
        requests
        types-requests
        pysocks
        matplotlib
      ]
    );
    interactive = (
      ps: with ps; [
        isort
        bash-kernel
        ipython
        ipykernel
        jupyter
        jupyterlab
        notebook
      ]
    );
    typeCheckers = (
      ps: with ps; [
        ast-serialize
        mypy
        ruff
      ]
    );
    matplotlibBackends = {
      cairo = (
        ps: with ps; [
          cairocffi
          pycairo
        ]
      );
      gtk4cairo = (ps: with ps; [ pygobject3 ]);
      qt5cairo = (
        ps: with ps; [
          pyqt5
          pyside2
        ]
      );
      wxcairo = (ps: with ps; [ wxpython ]);
      notebook = (
        ps: with ps; [
          ipympl
          ipywidgets
        ]
      );
    };
  };

  modules = {
    pythonBase = (
      finalContext:
      with finalContext;
      # let
      #   pythonVersion = shellPkgs.python3.version;
      #   pythonVerisionMajorMinor = lib.substring 0 4 pythonVersion;
      #   shortPyVersion = "py" + (lib.replaceString "." "" pythonVerisionMajorMinor);
      # in
      {
        overlaidPythonPackages = root-overlaidPythonPackages;
        nixpkgs.overlays = [ (shell-tools.mkPythonOverlay overlaidPythonPackages) ];

        pythonPackages = [
          pythonPackageSets.basic
          pythonPackageSets.typeCheckers
        ];
        pythonClosure = shell-tools.mkPythonClosure shellPkgs pythonPackages;
        interpreterPath = "${pythonClosure}/bin/python";

        ignorePatterns = [ ];

        notifyWherePython = true;

        vscodeSettings = {
          # "python.languageServer" = "Pylance";
          "python.pythonPath" = interpreterPath;
          "python.defaultInterpreterPath" = interpreterPath;
          "[python]" = {
            "editor.defaultFormatter" = "charliermarsh.ruff";
          };

          # "python.analysis.diagnosticsSource" = "Pyright";
          # "python.analysis.indexing" =  false;
          # "python.analysis.typeCheckingMode" = "strict";
          # "python.analysis.exclude" = ignorePatterns;

          "mypy-type-checker.interpreter" = [ interpreterPath ];
          "mypy-type-checker.path" = [ "${pythonClosure}/bin/mypy" ]; # disables mypy daemon
          "mypy-type-checker.reportingScope" = "workspace";
          "mypy-type-checker.importStrategy" = "fromEnvironment";
          "mypy-type-checker.ignorePatterns" = ignorePatterns;
          # "mypy-type-checker.args" = [
          #   "--cache-dir=${mypyCacheDir}" # maybe should be removed, since we have it in the env
          #   "--strict"
          # ];
          # "mypy-type-checker.preferDaemon" = false;
          # "mypy-type-checker.daemonStatusFile" = dmypyStatusFileLoc;

          # "basedpyright.importStrategy" = "fromEnvironment";
          # "basedpyright.analysis.inlayHints.callArgumentNamesMatching" = true;
          # "basedpyright.analysis.diagnosticMode" = "workspace";

          "ruff.importStrategy" = "fromEnvironment";
          "ruff.interpreter" = [ interpreterPath ];
          "ruff.lineLength" = lineLength;
          "ruff.path" = [ "${pythonClosure}/bin/ruff" ];
          # "ruff.configuration" = ruffConfigFileLoc;
          "ruff.configurationPreference" = "filesystemFirst";
        };

        shellArgs = {
          buildInputs = [
            pythonClosure
            shellPkgs.pyright
            # shellPkgs.basedpyright
          ];
          env = {
            PYTHONPYCACHEPREFIX = "\${PYTHONPYCACHEPREFIX:-$XDG_CACHE_HOME/python}/${repoName}";
            PYTHON_HISTORY = "\${PYTHON_HISTORY:-$XDG_STATE_HOME/python_history}";
            # MYPYPATH
            MYPY_CACHE_DIR = "\${MYPY_CACHE_DIR:-$XDG_CACHE_HOME/mypy}/${repoName}";
            MYPY_NUM_WORKERS = "\${MYPY_NUM_WORKERS:-auto}"; # same as `num_workers`, but takes precedence
            RUFF_CACHE_DIR = "\${RUFF_CACHE_DIR:-$XDG_CACHE_HOME/ruff}/${repoName}";
            # RUFF_OUTPUT_FORMAT = "json";
          };
        };

        shellHook = [
          ''
            echo '-----------------------'
            echo 'Python is available at:'
            echo '${pythonClosure}'
            echo '-----------------------'
          ''
        ]
        ++ (lib.optionals notifyWherePython [
          "${shellPkgs.libnotify}/bin/notify-send --app-name='${repoName}' 'Python is here:' '${pythonClosure}'"
        ]);
      }
    );
    pythonInteractive = (
      finalContext: {
        pythonPackages = [ pythonPackageSets.interactive ];

        shellArgs.env = {
          IPYTHONDIR = "\${IPYTHONDIR:-$XDG_CONFIG_HOME/ipython}";
          JUPYTER_CONFIG_DIR = "\${JUPYTER_CONFIG_DIR:-$XDG_CONFIG_HOME/jupyter}";
          JUPYTER_RUNTIME_DIR = "\${JUPYTER_RUNTIME_DIR:-$XDG_RUNTIME_DIR/jupyter}";
        };
      }
    );
  };

  mkPyShell = baseShell.extend modules.pythonBase;
  mkPyShellInteractive = mkPyShell.extend modules.pythonInteractive;
}
