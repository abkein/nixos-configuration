pkgs: {
  global = [
    # "arrterian.nix-env-selector"  # weird flakes support
    "jnoortheen.nix-ide"
    "mechatroner.rainbow-csv"
    "ms-vscode.atom-keybindings"
    # "thmsrynr.vscode-namegen" # possibly delete
    "michaelcurrin.auto-commit-msg"
    "gruntfuggly.todo-tree"
    "mkhl.direnv"
    # "openai.chatgpt"
    # "openai.codex-audio"
    # "anthropic.claude-code"
    "yzhang.markdown-all-in-one"
    "trond-snekvik.simple-rst"
    "editorConfig.editorConfig"
    # "esbenp.prettier-vscode"
    # "github.copilot"  # so annoying
    # "github.copilot-chat"
    # "Koda.koda"
    # "Continue.continue"
    # "davidanson.vscode-markdownlint"
    # "mpmischitelli.gtk-css" # waybar
    "timonwong.shellcheck"
    # "mkhl.shfmt"
    "tombi-toml.tombi"
    "redhat.vscode-yaml"
    "rvben.rumdl"
    "repreng.csv"
    "ms-vscode.hexeditor"
    "github.vscode-pull-request-github"
    "github.vscode-github-actions"
    "github.remotehub"
    "redhat.vscode-xml"
    # "mads-hartmann.bash-ide-vscode"
    # "tamasfe.even-better-toml"
  ];

  LaTeX = [
    "funkyremi.vscode-google-translate"
    "james-yu.latex-workshop"
    "ms-ceintl.vscode-language-pack-ru"
    # "valentjn.vscode-ltex"
    "ltex-plus.vscode-ltex-plus"
    "mammothb.gnuplot"
  ];

  python = [
    "ms-python.python"
    "ms-python.vscode-pylance"
    "charliermarsh.ruff"
    "ms-python.mypy-type-checker"
    "ms-toolsai.jupyter"
    "ms-toolsai.jupyter-keymap"
    "ms-toolsai.jupyter-renderers"
    "ms-toolsai.vscode-jupyter-cell-tags"
    "ms-toolsai.vscode-jupyter-slideshow"
    "ms-toolsai.vscode-jupyter-powertoys"
    "njpwerner.autodocstring"
    # "detachhead.basedpyright"
    "sonarsource.sonarlint-vscode" # requires jre
  ];

  flutter = [
    "alexisvt.flutter-snippets"
    "dart-code.dart-code"
    "dart-code.flutter"
  ];

  cpp = [
    "ms-vscode.makefile-tools"
    "ms-vscode.cmake-tools"
    "ms-vscode.cpptools"
    "ms-vscode.cpptools-extension-pack"
    "hars.cppsnippets"
    "jeff-hykin.better-cpp-syntax"
    "ms-vscode.cpptools-themes"
    "jbenden.c-cpp-flylint"
    "llvm-vs-code-extensions.vscode-clangd"
    # "mine.cpplint"
    "crugthew.c-cpp-linter"
    "cppchecksolutionsab.cppcheck-official"
    pkgs.vscode-extensions.vscode-clang-tidy
    # "cs128.cs128-clang-tidy"
    "sonarsource.sonarlint-vscode" # requires jre
  ];

  # dev = [
  #   "thfriedrich.lammps"
  # ];

  misc = [
    "coolbear.systemd-unit-file"
    "ombratteng.nftables"
    "william-voyek.vscode-nginx"
  ];

  remote = [
    "ms-vscode-remote.remote-containers"
    "ms-vscode-remote.remote-ssh"
    "ms-vscode-remote.remote-ssh-edit"
    # "ms-vscode-remote.vscode-remote-extensionpack"
    "ms-vscode.remote-explorer"
    "ms-vscode.remote-repositories"
    "ms-vscode.remote-server"
  ];

  ts = [ "dbaeumer.vscode-eslint" ];

  # "seunlanlege.action-buttons"
  # "trunk.io"
  # "googlecloudtools.cloudcode"

  # "ms-python.vscode-python-envs"

  # "redhat.java"
  # "vscjava.vscode-gradle"

  # "ms-vscode.js-debug"
  # "ms-vscode.js-debug-companion"
  # "ms-vscode.vscode-js-profile-table"
  # "ms-vscode.vscode-typescript-next"

  # "zhikui.vscode-openfoam"
}
