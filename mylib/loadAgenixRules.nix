{ lib, ... }:
let
  _transform =
    dir:
    lib.concatMapAttrs (
      file: value:
      let
        handle =
          if value ? label then
            value.label
          else if value ? name then
            value.name
          else if (lib.hasSuffix ".age" file) then
            (lib.removeSuffix ".age" file)
          else
            file;
        name =
          if value ? name then
            value.name
          else if (lib.hasSuffix ".age" file) then
            (lib.removeSuffix ".age" file)
          else
            null;
      in
      {
        ${handle} = {
          file = "${dir}/${file}";
        }
        // (lib.filterAttrs (
          n: v:
          lib.elem n [
            "enable"
            "mode"
            "owner"
            "group"
            "symlink"
          ]
        ) value)
        // (lib.optionalAttrs (name != null) { inherit name; });
      }
    );
in
{
  loadAgenixRules = rules: _transform (lib.dirOf rules) (import rules);
}
